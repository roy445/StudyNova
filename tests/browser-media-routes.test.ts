import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import {
  BROWSER_IDENTITY_MEDIA_ROUTES,
  BROWSER_MEDIA_ROUTES,
  isBrowserIdentityMediaRoute,
  isBrowserMediaRoute,
  isExpectedClientGateError,
} from "@/server/browser-media-routes";

const read = (rel: string) => readFileSync(resolve(process.cwd(), rel), "utf8");

describe("browser-media version-gate exemption (Wei 2026-12-14 SN-VER-9601)", () => {
  it("exempts the uploaded avatar image that <img> loads without headers", () => {
    expect(isBrowserMediaRoute("GET", "/account/avatar/:userId")).toBe(true);
    expect(isBrowserIdentityMediaRoute("GET", "/account/avatar/:userId")).toBe(true);
  });

  it("exempts other browser-loaded media, streams and download navigation", () => {
    for (const path of [
      "/shares/public/:slug/asset",
      "/learning/videos/:id/stream",
      "/exam-pk/rooms/:id/events",
      "/pk/matches/:id/events",
      "/exports/download",
      "/exports/my-learning",
      "/exam-hubs/:id/my-usage/export",
      "/exam-hubs/:id/my-attempt/:sessionId/report/export",
      "/admin/exam-hubs/:id/usage/export",
      "/admin/exam-hubs/:id/attempts/:sessionId/report/export",
      "/admin/error-logs/pdf",
      "/admin/export/:kind",
      "/exam-vocabulary/:id/pdf",
    ]) {
      expect(isBrowserMediaRoute("GET", path), path).toBe(true);
    }
  });

  it("does not blanket-exempt JSON APIs or mutations", () => {
    for (const [method, path] of [
      ["GET", "/shop"],
      ["GET", "/leaderboard"],
      ["GET", "/account/profile"],
      ["GET", "/exports/policy"],
      ["GET", "/exports/preview-file"],
      ["GET", "/admin/testers/export"],
      ["GET", "/admin/customization/versions/:id/export"],
      ["POST", "/account/avatar"],
      ["DELETE", "/account/avatar"],
      ["POST", "/shop/frames/:code/buy"],
    ] as const) {
      expect(isBrowserMediaRoute(method, path), `${method} ${path}`).toBe(false);
    }
    // Allowlist stays explicit and GET-only.
    for (const entry of BROWSER_MEDIA_ROUTES) expect(entry.startsWith("GET ")).toBe(true);
  });

  it("only identity/public-preview media bypass maintenance and consent", () => {
    expect(BROWSER_IDENTITY_MEDIA_ROUTES).toEqual([
      "GET /account/avatar/:userId",
      "GET /shares/public/:slug/asset",
    ]);
    expect(isBrowserIdentityMediaRoute("GET", "/exports/download")).toBe(false);
    expect(isBrowserIdentityMediaRoute("GET", "/learning/videos/:id/stream")).toBe(false);
  });

  it("router applies the exemption to version and feature gates only", () => {
    const router = read("src/server/router.ts");
    expect(router).toContain("isBrowserMediaRoute(def.method, def.path)");
    expect(router).toContain("const versionExempt = browserMedia ||");
    expect(router).toContain("if (user && enforcedFeatureKey && !browserMedia)");
    expect(router).toContain("!identityMedia && !def.path.startsWith(\"/auth\")");
    // Auth still runs before the gates: avatar route stays login-required.
    const authRoutes = read("src/server/routes/auth-routes.ts");
    expect(authRoutes).toContain('path: "/account/avatar/:userId"');
  });

  it("expected gate errors and media 404s do not spam the error log", () => {
    expect(isExpectedClientGateError("SN-VER-9601", 426, "GET", "/account/avatar/:userId")).toBe(true);
    expect(isExpectedClientGateError("SN-VER-9602", 426, "GET", "/shop")).toBe(true);
    expect(isExpectedClientGateError("SN-SYS-9905", 503, "GET", "/dashboard")).toBe(true);
    expect(isExpectedClientGateError("SN-SOCIAL-9008", 404, "GET", "/shares/public/:slug/asset")).toBe(true);
    expect(isExpectedClientGateError("SN-SYS-9901", 500, "GET", "/account/avatar/:userId")).toBe(false);
    expect(isExpectedClientGateError("SN-SYS-9903", 404, "GET", "/shop")).toBe(false);
  });

  it("fetch-capable downloads send the version header instead of exemption", () => {
    expect(read("src/app/(app)/export/page.tsx")).toContain("headers: clientVersionHeaders()");
    expect(read("src/app/admin/customization/page.tsx")).toContain("headers: clientVersionHeaders()");
    expect(read("src/app/admin/testers/page.tsx")).toContain("headers: clientVersionHeaders()");
    expect(read("src/lib/api.ts")).toContain("export function clientVersionHeaders()");
  });
});
