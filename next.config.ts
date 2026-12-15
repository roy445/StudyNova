import type { NextConfig } from "next";

const securityHeaders = [
  // 1. 防點擊劫持 (Clickjacking)：SAMEORIGIN 只允許本站自己的頁面互相嵌 iframe
  // （後台「預覽中心」用 iframe 預覽本站頁面），其他網站仍然不能嵌本站，
  // 點擊劫持防護不變。絕對不要改回 DENY，否則預覽中心的 iframe 會全空白；
  // 也不要拿掉，否則任何網站都能嵌本站。
  {
    key: "X-Frame-Options",
    value: "SAMEORIGIN",
  },
  // 2. 防 MIME-sniffing 嗅探攻擊
  {
    key: "X-Content-Type-Options",
    value: "nosniff",
  },
  // 3. 跨站腳本保護 (XSS Filter)
  {
    key: "X-XSS-Protection",
    value: "1; mode=block",
  },
  // 4. Referrer 策略保護隱私
  {
    key: "Referrer-Policy",
    value: "strict-origin-when-cross-origin",
  },
  // 5. 限制瀏覽器敏感權限存取 (Permissions-Policy)
  {
    key: "Permissions-Policy",
    value: "camera=(), microphone=(), geolocation=(), browsing-topics=()",
  },
  // 6. 強制 HTTPS (HSTS)
  {
    key: "Strict-Transport-Security",
    value: "max-age=63072000; includeSubDomains; preload",
  },
];

/**
 * Content-Security-Policy（Report-Only，先回報不強制執行）。
 * 站台實際用到的外部來源：
 * - Google Fonts（NoviStickers 的 @import）：fonts.googleapis.com（CSS）、fonts.gstatic.com（字型檔）
 * - 使用者上傳的圖片／音訊／影片與外部圖片連結：img-src / media-src 允許 https:
 * - 直接上傳到 Vercel Blob／S3 相容儲存：connect-src 允許 Blob 與 S3_ENDPOINT 的 origin
 * - 背景工作（Whisper Web Worker 等）：worker-src 允許 blob:
 * 違規回報送到 /api/csp-report（只記錄，不寫資料庫）。強制執行前要先看回報、收緊政策。
 */
function buildCspReportOnly(): string {
  const connectSources = ["'self'", "https://*.blob.vercel-storage.com"];
  const s3Endpoint = process.env.S3_ENDPOINT?.trim();
  if (s3Endpoint) {
    try {
      connectSources.push(new URL(s3Endpoint).origin);
    } catch {
      // 無效的環境變數值，忽略。
    }
  }
  return [
    "default-src 'self'",
    "script-src 'self' 'unsafe-inline'",
    "style-src 'self' 'unsafe-inline' https://fonts.googleapis.com",
    "font-src 'self' https://fonts.gstatic.com",
    "img-src 'self' data: blob: https:",
    "media-src 'self' blob: https:",
    `connect-src ${connectSources.join(" ")}`,
    "frame-src 'none'",
    "object-src 'none'",
    "base-uri 'self'",
    "form-action 'self'",
    // 注意：frame-ancestors 'none' 目前只是 Report-Only（回報、不強制），所以不擋
    // 預覽中心的 iframe。將來如果要強制執行 CSP，一定要先把這裡改成
    // frame-ancestors 'self'，否則連本站自己的預覽 iframe 也會被擋下來。
    "frame-ancestors 'none'",
    "worker-src 'self' blob:",
    "upgrade-insecure-requests",
    "report-uri /api/csp-report",
  ].join("; ");
}

// Vercel usage (2026-12-14 audit): the CJK fonts are ~17MB. They were traced
// into EVERY function ("/*": 132 pages + 14 routes), inflating Functions
// Storage (5.41/10GB) and every cold start. Only the API dispatcher, the
// queue-drain cron (which delegates to the same router) and the font route
// ever read font/logo files from disk; page server components never do
// (verified: the only process.cwd() reads are in src/server/* + seed).
const FONT_AND_LOGO_FILES = [
  "./src/server/fonts/**/*",
  // NOTE: do NOT add ./node_modules/subset-font/** etc. here. With pnpm
  // those are symlinks into node_modules/.pnpm, and Vercel rejects the
  // function package ("invalid deployment package ... symlinked
  // directories", 2026-12-15 d948d52). subset-font/harfbuzzjs/fontverter
  // stay in serverExternalPackages, so Next nft traces them (incl. the
  // harfbuzz wasm read via require.resolve) from their real .pnpm paths.
  "./public/brand/studynova-logo-sn-mark.png",
  "./public/brand/studynova-logo-sn-horizontal.png",
  "./public/brand/novi-stellar-avatar.png",
  "./data/english-phrases.txt",
];

// public/ filenames are NOT content-hashed, so no `immutable` here: a week
// of CDN caching with stale-while-revalidate. Replacing a file under the
// same name can therefore take up to a week to reach every visitor; use a
// new filename when an announcement/brand image must change immediately.
const PUBLIC_ASSET_CACHE = "public, max-age=86400, s-maxage=604800, stale-while-revalidate=86400";

const nextConfig: NextConfig = {
  serverExternalPackages: ["@napi-rs/canvas", "subset-font", "harfbuzzjs", "fontverter"],
  // 每週小考可能一次上傳多頁 PDF／圖片；避免 Next proxy 直接回應 413。
  // 2026-12-15 Functions Storage 6.58/10GB: narrow ONLY the includes to
  // the 3 entry routes that read font/logo files from disk (API dispatcher
  // incl. PDF export + AI image rendering + font health, queue-drain cron
  // delegating to the same router, legacy font route). Do NOT re-add
  // tracing excludes or broaden .vercelignore in the same change:
  // on 2026-12-14 those three together caused the boundary-constants
  // production 500, and this change must stay a single variable so a
  // Preview deployment can prove it in isolation.
  // NOTE: "/api/v1/[...path]" as a key does NOT match in practice
  // (verified in local build nft traces 2026-12-15: font missing from
  // the dispatcher function); "/api/v1/**" does.
  outputFileTracingIncludes: {
    "/api/v1/**": FONT_AND_LOGO_FILES,
    "/api/cron/queue-drain": FONT_AND_LOGO_FILES,
    "/api/fonts/cjk": ["./src/server/fonts/**/*"],
  },
  images: {
    // AVIF/WebP variants + a month of optimizer cache: brand/Novi images are
    // requested at many small sizes, so each variant should be generated
    // once and then served from the CDN, not re-fetched from origin.
    formats: ["image/avif", "image/webp"],
    minimumCacheTTL: 2678400,
    // No full-bleed hero Image exists (largest display ~768px CSS), so cap
    // generated variants at 1920: stops w=3840 optimizer variants of the
    // 680KB Novi / 5MB announcement PNGs from ever being produced.
    deviceSizes: [640, 750, 828, 1080, 1200, 1920],
    imageSizes: [16, 32, 48, 64, 96, 128, 256, 384],
  },
  experimental: {
    proxyClientMaxBodySize: "100mb",
  },
  async headers() {
    return [
      {
        source: "/:path*",
        headers: [
          ...securityHeaders,
          // 7. CSP（Report-Only）：先回報違規、不強制執行，確認不誤傷再收緊。
          { key: "Content-Security-Policy-Report-Only", value: buildCspReportOnly() },
        ],
      },
      // Static public assets: long CDN cache (see PUBLIC_ASSET_CACHE note).
      { source: "/brand/:path*", headers: [{ key: "Cache-Control", value: PUBLIC_ASSET_CACHE }] },
      { source: "/promos/:path*", headers: [{ key: "Cache-Control", value: PUBLIC_ASSET_CACHE }] },
      { source: "/materials/:path*", headers: [{ key: "Cache-Control", value: PUBLIC_ASSET_CACHE }] },
      { source: "/reference/:path*", headers: [{ key: "Cache-Control", value: PUBLIC_ASSET_CACHE }] },
      { source: "/assets/:path*", headers: [{ key: "Cache-Control", value: PUBLIC_ASSET_CACHE }] },
      {
        source: "/:file(icon.png|icon-192.png|icon-512.png|icon-512-maskable.png|apple-touch-icon.png|favicon.ico)",
        headers: [{ key: "Cache-Control", value: PUBLIC_ASSET_CACHE }],
      },
      {
        source: "/fonts/:path*",
        headers: [{ key: "Cache-Control", value: "public, max-age=2592000, s-maxage=2592000, stale-while-revalidate=86400" }],
      },
      // The service worker must always revalidate so PWA updates land.
      { source: "/sw.js", headers: [{ key: "Cache-Control", value: "public, max-age=0, must-revalidate" }] },
      { source: "/manifest.webmanifest", headers: [{ key: "Cache-Control", value: "public, max-age=3600" }] },
      // Root-level public images/PDFs (exam figures, zone logos, TOEIC photos)
      // were NOT covered by the folder rules above and revalidated at origin
      // on every view (2026-12-14 emergency audit).
      { source: "/:file(.*\\.(?:png|jpg|jpeg|webp|avif|svg|ico|pdf))", headers: [{ key: "Cache-Control", value: PUBLIC_ASSET_CACHE }] },
    ];
  },
};

export default nextConfig;
