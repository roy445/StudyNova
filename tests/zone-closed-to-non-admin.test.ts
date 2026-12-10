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

  it("dashboard's 公民 card is student-visible through the sprint hub (no admin-only API, no /auth/me role check)", () => {
    // Mint rebuild (plan §2.1): the dashboard no longer renders IELTS/TOEIC
    // zone cards and no longer reads /auth/me at all. Its 公民 subject card
    // links to the sprint hub (/exam-hubs/<id>, migration 0163) when
    // /exam-hubs/available — an auth: "user" endpoint — returns the 公民
    // hub with questionCount > 0. The old admin-only reading API is gone,
    // so a non-admin no longer gets a 403 that closes the card. The server
    // gate on /toeic itself (ZoneNotReady) remains the backstop for the zones.
    expect(dashboard).not.toContain("/auth/me");
    expect(dashboard).not.toContain("isAdminRole");
    expect(dashboard).not.toContain('"/reading/passages?zone=toeic&category=civics"');
    expect(dashboard).not.toContain('href="/toeic"');
    expect(dashboard).toContain('hub.formalScope?.subject === "公民"');
    expect(dashboard).toContain("const civicsOpen = Boolean(civicsHub) && civicsCount > 0;");
    expect(dashboard).toContain("`/exam-hubs/${civicsHub.id}`");
    expect(dashboard).toContain("return subject.open && subject.href ? (");
  });

  it("closed subject cards are non-links labelled 題目準備中 (mint style: faded, no grayscale)", () => {
    // Campus redesign: the rotating hero carousel (and its zone slides) was
    // removed; the zone entries now live only in the dashboard feature grid.
    expect(dashboard).not.toContain("heroSlides");
    // No IELTS entry point on the dashboard at all.
    expect(dashboard).not.toContain('href="/ielts"');
    expect(dashboard).not.toContain("grayscale");
    // The closed branch is a plain div, not a Link: aria-disabled + faded.
    expect(dashboard).toContain('<div key={subject.name} aria-disabled="true"');
    expect(dashboard).toContain("opacity-75");
    expect(dashboard).toContain('"題目準備中"');
    // The "今日推薦練習" sprint-hub card only renders when the student-
    // visible /exam-hubs/available returns the 公民 hub with questions;
    // otherwise the honest empty state shows.
    expect(dashboard).toContain("if (!civicsHub || civicsCount <= 0) {");
    expect(dashboard).toContain("目前還沒有可以練習的題目");
  });

  it("geography and history cards are always closed; there are no IELTS/TOEIC zone cards", () => {
    expect(dashboard).toContain('open: false, status: "題目準備中"');
    expect(dashboard).not.toContain("IELTS 專區{!isAdmin &&");
    expect(dashboard).not.toContain("TOEIC 專區{!isAdmin &&");
  });

  it("DB announcements stay visible as static links under the hero (no carousel)", () => {
    expect(dashboard).toContain("topAnnouncements");
    expect(dashboard).toContain('href={`/announcements/${announcement.id}`}');
    expect(dashboard).not.toContain("setInterval");
  });
});

describe("zone closure: 功能總覽 (features page)", () => {
  const features = read("src/app/(app)/features/page.tsx");

  it("features page reads the role from /auth/me and fails closed while loading", () => {
    expect(features).toContain('useApi<{ user: { role: string } | null }>("/auth/me")');
    expect(features).toContain("isAdminRole(me.data?.user?.role)");
  });

  it("zone entries are greyed, labelled 尚未完成 and unclickable for non-admins", () => {
    expect(features).toContain('feature.href === "/ielts" || feature.href === "/toeic"');
    expect(features).toContain("const disabled = closed && !isAdmin");
    expect(features).toContain("aria-disabled={disabled}");
    expect(features).toContain("event.preventDefault()");
    // Mint rebuild: same three classes, different order (bg token added).
    expect(features).toContain("pointer-events-none border-dashed bg-[#F8FAFC] opacity-75");
    expect(features).not.toContain("grayscale");
    expect(features).toContain("尚未完成");
  });

  it("non-zone entries are unaffected (no disabled logic on other hrefs)", () => {
    expect(features).not.toContain('feature.href === "/ai"');
    expect(features).toContain('href: "/ai"');
  });
});

describe("zone closure: every /ielts and /toeic entry point is covered", () => {
  it("the only in-app links to the zones are the gated dashboard + features ones", () => {
    const gated = [
      read("src/app/(app)/dashboard/page.tsx"),
      read("src/app/(app)/features/page.tsx"),
    ];
    // Dashboard links literally; the features page renders its FEATURES
    // array through one shared Link (href={feature.href}).
    // Mint rebuild: the dashboard has no /ielts link at all and no /toeic
    // link either — its 公民 card links to the sprint hub
    // (/exam-hubs/<id>) instead; the features page keeps the role-gated
    // zone entries.
    expect(gated[0]).not.toContain('href="/ielts"');
    expect(gated[0]).not.toContain('href="/toeic"');
    expect(gated[0]).not.toContain('"/reading/passages?zone=toeic&category=civics"');
    expect(gated[1]).toContain('href: "/ielts"');
    expect(gated[1]).toContain('href: "/toeic"');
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
