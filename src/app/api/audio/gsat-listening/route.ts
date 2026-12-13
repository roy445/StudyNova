import { get as getBlob } from "@vercel/blob";
import { eq } from "drizzle-orm";
import { db } from "@/db";
import { getSession } from "@/server/auth";
import { verifyGsatListeningAudioToken } from "@/server/audio-proxy";
import { listeningSets } from "@/server/listening";

export const dynamic = "force-dynamic";
export const runtime = "nodejs";

/**
 * Anti-download GSAT listening audio proxy (Wei 2026-12-13).
 *
 * GET /api/audio/gsat-listening?set=<setId>&exp=<unixSec>&sig=<hmac>&v=<viewerId>
 *
 * One full-test mp3 per listening example (not per-question segments).
 * The token is verified (HMAC + expiry + viewer must equal the logged-in
 * session), then the set's stored Blob URL is fetched SERVER-side and
 * streamed back. The Blob URL never appears in any header or body:
 * content-disposition is `inline` with NO filename, content-type is
 * always audio/mpeg. Range requests are supported so the custom player's
 * progress bar can seek. There is no download button anywhere in the
 * listening UI and no native <audio controls> element.
 */

const PROXY_HEADERS = {
  "content-type": "audio/mpeg",
  "content-disposition": "inline",
  "cache-control": "private, no-store",
  "x-content-type-options": "nosniff",
  "accept-ranges": "bytes",
} as const;

export async function GET(req: Request) {
  const session = await getSession();
  if (!session) return new Response("Unauthorized", { status: 401 });
  const url = new URL(req.url);
  const setId = url.searchParams.get("set") ?? "";
  const exp = Number(url.searchParams.get("exp") ?? 0);
  const sig = url.searchParams.get("sig") ?? "";
  const viewer = url.searchParams.get("v") ?? "";

  // Token must be valid AND bound to the logged-in viewer.
  if (viewer !== session.user.userId || !verifyGsatListeningAudioToken(setId, viewer, exp, sig)) {
    return new Response("Forbidden", { status: 403 });
  }

  const set = (await db.select({ audioUrl: listeningSets.audioUrl }).from(listeningSets).where(eq(listeningSets.id, setId)).limit(1))[0];
  if (!set || set.audioUrl == null || set.audioUrl === "") {
    // Audio not uploaded yet (Wei uploads the mp3 to the private Blob
    // store and runs the UPDATE in the migration SQL). Honest 404, not a
    // fake silent file.
    return new Response("Not found", { status: 404 });
  }

  const rangeHeader = req.headers.get("range");
  if (!process.env.BLOB_READ_WRITE_TOKEN) {
    return new Response("音檔儲存尚未設定，請稍後再試。", { status: 503 });
  }
  let blobResult: Awaited<ReturnType<typeof getBlob>> | null;
  try {
    blobResult = await getBlob(set.audioUrl, {
      access: "private",
      headers: rangeHeader ? { Range: rangeHeader } : undefined,
    });
  } catch {
    return new Response("Not found", { status: 404 });
  }
  if (!blobResult || !blobResult.stream) return new Response("Not found", { status: 404 });
  const headers: Record<string, string> = { ...PROXY_HEADERS };
  const upstreamRange = blobResult.headers.get("content-range");
  const upstreamLength = blobResult.headers.get("content-length");
  if (upstreamRange) {
    headers["content-range"] = upstreamRange;
    if (upstreamLength) headers["content-length"] = upstreamLength;
    return new Response(blobResult.stream, { status: 206, headers });
  }
  headers["content-length"] = upstreamLength ?? String(blobResult.blob.size);
  return new Response(blobResult.stream, { headers });
}
