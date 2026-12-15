import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";

const read = (rel: string) => readFileSync(resolve(process.cwd(), rel), "utf8");

/**
 * Vercel usage audit (2026-12-14): Fast Origin Transfer 8.03/10GB and
 * Functions Storage 5.41/10GB were the tightest quotas. These assertions
 * lock in the safe optimizations so they cannot silently regress:
 * fonts traced only into API functions, public assets CDN-cached,
 * authenticated API responses never publicly cacheable.
 */
describe("vercel usage: function bundle tracing", () => {
  const config = read("next.config.ts");

  it("traces fonts only into the 3 entry routes, with no excludes", () => {
    // 2026-12-15: Functions Storage 6.58/10GB. Narrowing includes alone is
    // the single-variable change; excludes/.vercelignore broadening caused
    // the 2026-12-14 boundary-constants production 500 together with it.
    expect(config).toContain('"/api/v1/**": FONT_AND_LOGO_FILES');
    expect(config).toContain('"/api/cron/queue-drain": FONT_AND_LOGO_FILES');
    expect(config).toContain('"/api/fonts/cjk": ["./src/server/fonts/**/*"]');
    expect(config).not.toContain('"/*": FONT_AND_LOGO_FILES');
    expect(config).not.toContain("outputFileTracingExcludes");
  });

  it("caches public static assets at the CDN but always revalidates sw.js", () => {
    expect(config).toContain("s-maxage=604800");
    expect(config).toContain('source: "/sw.js"');
    expect(config).toContain("max-age=0, must-revalidate");
  });
});

describe("vercel usage: API cache-control safety", () => {
  const router = read("src/server/router.ts");

  it("only honours cacheControl on auth:none GET routes", () => {
    expect(router).toContain('(def.auth ?? "user") === "none" ? def.cacheControl : undefined');
    expect(router).toContain('publicCache ?? "private, no-store"');
  });

  it("marks the provably-public routes cacheable and nothing authenticated", () => {
    expect(read("src/server/routes/support-routes.ts")).toContain(
      'path: "/support/legal/:slug",\n    auth: "none",\n    cacheControl:',
    );
    const releases = read("src/server/routes/release-routes.ts");
    expect(releases).toContain('path: "/releases/history", auth: "none", cacheControl:');
    expect(releases).toContain('path: "/feature-gates", auth: "none", cacheControl:');
    // No authenticated route file may declare a public cache.
    for (const file of ["auth-routes.ts", "admin-routes.ts", "ai-routes.ts"]) {
      expect(read(`src/server/routes/${file}`)).not.toContain("cacheControl:");
    }
  });

  it("keeps the avatar private (browser-only) despite the long max-age", () => {
    const auth = read("src/server/routes/auth-routes.ts");
    expect(auth).toContain('"cache-control": "private, max-age=31536000, immutable"');
    expect(auth).not.toContain('"cache-control": "public');
  });
});

describe("vercel usage: polling is visible-only and slower", () => {
  it("pk match poll is a 2.5s visible-only SSE fallback", () => {
    const pk = read("src/app/(app)/pk/page.tsx");
    expect(pk).toContain('document.visibilityState === "visible") void match.reload(); }, 2500)');
    expect(pk).not.toContain("}, 1200);");
  });

  it("mailing bulk-send poll keeps the same 2-minute window with half the calls", () => {
    const status = read("src/lib/mailing-send-status.ts");
    expect(status).toContain("BULK_SEND_POLL_INTERVAL_MS = 10_000");
    expect(status).toContain("BULK_SEND_POLL_MAX_ROUNDS = 12");
  });
});

describe("CJK webfont emergency removal", () => {
  it("globals.css does not download the 16MB CJK TTF as a webfont", async () => {
    const { readFileSync } = await import("node:fs");
    const css = readFileSync("src/app/globals.css", "utf8");
    expect(css).not.toContain("/api/fonts/cjk");
    expect(css).toContain("PingFang TC");
    expect(css).toContain("Microsoft JhengHei");
  });
});
