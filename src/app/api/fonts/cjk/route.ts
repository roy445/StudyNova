import { createHash } from "node:crypto";
import { NextResponse } from "next/server";
import { getCjkFont } from "@/server/cjk-font";

export const runtime = "nodejs";

// Legacy route: the site no longer loads this as a webfont (2026-12-14,
// 16MB TTF per visitor = 1.03GB/76 requests). Kept for old cached CSS;
// s-maxage lets the CDN serve it without hitting origin, ETag gives 304s.
let cachedEtag: string | null = null;

export async function GET(request: Request) {
  try {
    const font = getCjkFont();
    if (!cachedEtag) cachedEtag = `"${createHash("sha256").update(font).digest("hex").slice(0, 32)}"`;
    const headers = {
      "cache-control": "public, max-age=31536000, s-maxage=31536000, immutable",
      etag: cachedEtag,
    };
    if (request.headers.get("if-none-match") === cachedEtag) {
      return new NextResponse(null, { status: 304, headers });
    }
    return new NextResponse(new Uint8Array(font), {
      headers: {
        ...headers,
        "content-type": "font/ttf",
        "content-length": String(font.byteLength),
      },
    });
  } catch (error) {
    return NextResponse.json({ error: error instanceof Error ? error.message : String(error) }, { status: 503 });
  }
}
