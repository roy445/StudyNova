import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { canAccessDuringMaintenance } from "@/server/maintenance";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

/**
 * Maintenance admin bypass (Wei 2026-12-10): when maintenance is ON,
 * admins enter and use the site normally; logged-in non-admins and
 * logged-out visitors are blocked. The decision lives in one helper so
 * the page layouts, the RPC gate and the file routes all agree.
 */
describe("maintenance admin bypass: shared decision", () => {
  it("admits admin/owner (and the legacy uppercase variants) only", () => {
    for (const role of ["admin", "owner", "ADMIN", "SUPER_ADMIN"]) expect(canAccessDuringMaintenance(role)).toBe(true);
    for (const role of ["student", "tester", "", null, undefined]) expect(canAccessDuringMaintenance(role)).toBe(false);
  });

  it("the helper reuses the shared isAdminRole (single source of truth)", () => {
    const maintenance = read("src/server/maintenance.ts");
    expect(maintenance).toContain('import { isAdminRole } from "@/lib/is-admin";');
    expect(maintenance).toContain("export function canAccessDuringMaintenance");
    expect(maintenance).toContain("return isAdminRole(role);");
  });
});

describe("maintenance admin bypass: page layouts", () => {
  it("the (app) layout shows the maintenance screen to non-admins only", () => {
    const layout = read("src/app/(app)/layout.tsx");
    expect(layout).toContain("canAccessDuringMaintenance(user.role)");
    expect(layout).toContain("if (maintenance.enabled && !canAccessDuringMaintenance(user.role)) return <MaintenanceScreen state={maintenance} />;");
    expect(layout).not.toContain("if (maintenance.enabled) return <MaintenanceScreen");
    expect(layout).toContain('redirect("/login")');
  });

  it("the (zones) layout shows the maintenance screen to non-admins only", () => {
    const layout = read("src/app/(zones)/layout.tsx");
    expect(layout).toContain("canAccessDuringMaintenance(session.user.role)");
    expect(layout).toContain("if (maintenance.enabled && !canAccessDuringMaintenance(session.user.role)) return <MaintenanceScreen state={maintenance} />;");
    expect(layout).not.toContain("if (maintenance.enabled) return <MaintenanceScreen");
    expect(layout).toContain('redirect("/login")');
  });

  it("the admin layout has no maintenance block (admin pages stay reachable)", () => {
    const layout = read("src/app/admin/layout.tsx");
    expect(layout).not.toContain("MaintenanceScreen");
    expect(layout).not.toContain("getMaintenanceState");
    expect(layout).toContain("isAdminRole(session.user.role)");
  });

  it("logged-out visitors are sent to /login first (login page stays reachable)", () => {
    // /login lives at the top level, outside the (app)/(zones) groups, so
    // it is never behind the maintenance screen; the layouts redirect
    // logged-out visitors there, and /auth/* RPC routes are exempt.
    expect(read("src/app/(app)/layout.tsx")).toContain('redirect("/login")');
    expect(read("src/app/(zones)/layout.tsx")).toContain('redirect("/login")');
    expect(read("src/app/admin/layout.tsx")).toContain('redirect("/login")');
  });

  it("the emergency admin entry still exists for a logged-out admin", () => {
    const page = read("src/app/admin-access/page.tsx");
    expect(page).toContain('"/auth/admin-login"');
    expect(page).toContain("管理員維護入口");
  });
});

describe("maintenance admin bypass: RPC gate", () => {
  it("the router exempts admins from the maintenance block on user routes", () => {
    const router = read("src/server/router.ts");
    expect(router).toContain('import { canAccessDuringMaintenance } from "./maintenance";');
    expect(router).toContain("!canAccessDuringMaintenance(user?.role)");
    expect(router).toContain('throw fail("SERVICE_MAINTENANCE"');
  });

  it("the router still exempts /auth, /health and /system/cron", () => {
    const router = read("src/server/router.ts");
    expect(router).toContain('!def.path.startsWith("/auth")');
    expect(router).toContain('def.path !== "/health"');
    expect(router).toContain('def.path !== "/system/cron"');
  });

  it("admin-auth routes stay exempt as before", () => {
    const router = read("src/server/router.ts");
    expect(router).toContain('if (def.auth === "admin") user = await requireAdmin();');
  });
});

describe("maintenance admin bypass: file routes", () => {
  it("/api/files/[id] lets admins through during maintenance", () => {
    const route = read("src/app/api/files/[id]/route.ts");
    expect(route).toContain("canAccessDuringMaintenance(session?.user.role)");
    expect(route).toContain('if (maintenance.enabled && !canAccessDuringMaintenance(session?.user.role)) return Response.json({ ok: false, code: "SERVICE_MAINTENANCE"');
    // The session must be read before the maintenance check, or the role
    // is unknown and every admin would be blocked too.
    expect(route.indexOf("const session = await getSession();")).toBeLessThan(route.indexOf("canAccessDuringMaintenance(session?.user.role)"));
  });

  it("/api/textbook-covers/[id] lets admins through during maintenance", () => {
    const route = read("src/app/api/textbook-covers/[id]/route.ts");
    expect(route).toContain("canAccessDuringMaintenance(session?.user.role)");
    expect(route).toContain('if (maintenance.enabled && !canAccessDuringMaintenance(session?.user.role)) return Response.json({ ok: false, code: "SERVICE_MAINTENANCE"');
    expect(route.indexOf("const session = await getSession();")).toBeLessThan(route.indexOf("canAccessDuringMaintenance(session?.user.role)"));
  });
});

describe("maintenance admin bypass: maintenance OFF is unchanged", () => {
  it("no layout or route blocks anyone when maintenance is off", () => {
    // All gates are `if (maintenance.enabled && ...)` — when the stored
    // service setting says the service is running, the check is false and
    // everyone passes through exactly as before.
    // (app) destructures the session user; (zones) reads session.user.
    expect(read("src/app/(app)/layout.tsx")).toContain("if (maintenance.enabled && !canAccessDuringMaintenance(user.role))");
    expect(read("src/app/(zones)/layout.tsx")).toContain("if (maintenance.enabled && !canAccessDuringMaintenance(session.user.role))");
    expect(read("src/server/router.ts")).toContain("if (!control.enabled) throw fail(");
  });

  it("the public layout still shows only a banner (no block) for visitors", () => {
    const layout = read("src/app/(public)/layout.tsx");
    expect(layout).toContain("<MaintenanceNotice state={maintenance} />");
    expect(layout).not.toContain("MaintenanceScreen");
  });

  it("the maintenance screen itself is untouched (teal look kept)", () => {
    const screen = read("src/components/MaintenanceScreen.tsx");
    expect(screen).toContain("StudyNova 正在進行系統維護");
    expect(screen).toContain("你的帳號沒有被登出");
  });
});
