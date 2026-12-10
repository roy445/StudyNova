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

  it("ZoneNotReady keeps the zone shell look (cyan IELTS, violet TOEIC, logo)", () => {
    const component = read("src/components/ZoneNotReady.tsx");
    expect(component).toContain("/ielts-zone-logo.webp");
    expect(component).toContain("/toeic-zone-logo.webp");
    expect(component).toContain("cyan");
    expect(component).toContain("violet");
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

  it("dashboard reads the role from the existing /auth/me endpoint", () => {
    expect(dashboard).toContain('useApi<{ user: { role: string } | null }>("/auth/me")');
    expect(dashboard).toContain("isAdminRole(me.data?.user?.role)");
  });

  it("zone entries are greyed, labelled 尚未完成 and unclickable for non-admins (campus style: faded + dashed, no grayscale)", () => {
    // Campus redesign: the rotating hero carousel (and its zone slides) was
    // removed; the zone entries now live only in the dashboard feature grid.
    expect(dashboard).not.toContain("heroSlides");
    for (const zone of ["ielts", "toeic"]) {
      const at = dashboard.indexOf(`href="/${zone}"`);
      expect(at).toBeGreaterThan(-1);
      const card = dashboard.slice(at, dashboard.indexOf("</Link>", at));
      expect(card).toContain("aria-disabled={!isAdmin}");
      expect(card).toContain("event.preventDefault()");
      expect(card).toContain("pointer-events-none opacity-75 border-dashed");
      expect(card).not.toContain("grayscale");
      expect(card).toContain("尚未完成");
    }
  });

  it("the dashboard feature-grid zone cards get the same treatment", () => {
    expect(dashboard).toContain("IELTS 專區{!isAdmin &&");
    expect(dashboard).toContain("TOEIC 專區{!isAdmin &&");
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
    expect(features).toContain("pointer-events-none opacity-75 border-dashed");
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
    expect(gated[0]).toContain('href="/ielts"');
    expect(gated[0]).toContain('href="/toeic"');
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
