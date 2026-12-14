/**
 * Browser-media routes that cannot send the x-studynova-version header.
 *
 * JSON API calls go through src/lib/api.ts, which sets the version header.
 * These routes are instead loaded directly by the browser through <img>,
 * <video>, EventSource, an <a> download, or window.location navigation.
 * Browsers do not allow custom headers on those requests, so applying the
 * app-version / feature-version gate here only breaks the media itself
 * (Wei 2026-12-14: every uploaded avatar image got SN-VER-9601 / 426
 * because the live minimumSupportedVersion is 1.1.1).
 *
 * This is an explicit method+path allowlist, not a blanket GET exemption:
 * authentication, authorization, rate limits, CSRF checks and the route
 * handlers' own ownership checks all still run. Fetch-capable downloads
 * (export preview-file, admin customization/tester export) are NOT here;
 * their clients send the version header instead.
 */
export const BROWSER_MEDIA_ROUTES = [
  // <img> avatar image (nav, shop, profile, leaderboard, PK, public card).
  "GET /account/avatar/:userId",
  // <img> / <a> public share asset preview.
  "GET /shares/public/:slug/asset",
  // <video src> stream.
  "GET /learning/videos/:id/stream",
  // EventSource streams (no custom headers possible).
  "GET /exam-pk/rooms/:id/events",
  "GET /pk/matches/:id/events",
  // window.location / <a> file downloads.
  "GET /exports/download",
  "GET /exports/my-learning",
  "GET /exam-hubs/:id/my-usage/export",
  "GET /exam-hubs/:id/my-attempt/:sessionId/report/export",
  "GET /admin/exam-hubs/:id/usage/export",
  "GET /admin/exam-hubs/:id/attempts/:sessionId/report/export",
  "GET /admin/error-logs/pdf",
  "GET /admin/export/:kind",
  // Already exempt before this list existed; the PDF client now also
  // sends the version header, but direct navigation stays safe.
  "GET /exam-vocabulary/:id/pdf",
] as const;

const BROWSER_MEDIA_ROUTE_SET = new Set<string>(BROWSER_MEDIA_ROUTES);

export function isBrowserMediaRoute(method: string, path: string): boolean {
  return BROWSER_MEDIA_ROUTE_SET.has(`${method} ${path}`);
}

/**
 * Identity/public-preview media that should also load during maintenance
 * and before usage-rules consent: the avatar in the header/account menu
 * and a public share preview are page chrome, not app usage. Downloads,
 * streams and exports stay behind the maintenance/consent gates.
 */
export const BROWSER_IDENTITY_MEDIA_ROUTES = [
  "GET /account/avatar/:userId",
  "GET /shares/public/:slug/asset",
] as const;

const BROWSER_IDENTITY_MEDIA_ROUTE_SET = new Set<string>(BROWSER_IDENTITY_MEDIA_ROUTES);

export function isBrowserIdentityMediaRoute(method: string, path: string): boolean {
  return BROWSER_IDENTITY_MEDIA_ROUTE_SET.has(`${method} ${path}`);
}

/**
 * Expected client-state errors that must not spam the admin error log:
 * version/maintenance/consent gates are normal client states with their
 * own UI, and a missing browser-media file (deleted avatar/share asset)
 * is a plain 404 the page already handles with a fallback.
 */
const EXPECTED_GATE_ERROR_CODES = new Set([
  "SN-VER-9601", // APP_VERSION_REQUIRED
  "SN-VER-9602", // APP_VERSION_UPDATE_REQUIRED
  "SN-VER-9603", // FEATURE_VERSION_REQUIRED
  "SN-SYS-9905", // SERVICE_MAINTENANCE
  "SN-AUTH-1012", // AUTH_USAGE_RULES_REQUIRED
]);

export function isExpectedClientGateError(code: string, status: number, method: string, path: string): boolean {
  if (EXPECTED_GATE_ERROR_CODES.has(code)) return true;
  if (status === 404 && isBrowserMediaRoute(method, path)) return true;
  return false;
}
