import { get as getBlob } from "@vercel/blob";
import { getSession } from "@/server/auth";
import { verifyListeningAudioToken } from "@/server/audio-proxy";
import { getStoredListeningSegment } from "@/server/listening";
import { readObject } from "@/server/storage";

export const dynamic = "force-dynamic";
export const runtime = "nodejs";

/**
 * Anti-download listening audio proxy.
 *
 * GET /api/audio/listening?set=<setId>&q=<qIndex>&exp=<unixSec>&sig=<hmac>&v=<viewerId>
 *
 * The token is verified (HMAC + expiry + viewer must equal the logged-in
 * session), then the stored audio is fetched SERVER-side — from the
 * storage object (segment.audioObjectId) or from the stored Blob URL
 * (segment.audioUrl) — and streamed back. The original filename, bucket
 * and vendor name never appear in any header or body: content-disposition
 * is `inline` with NO filename, content-type is always audio/mpeg.
 * Range requests are supported so <audio> seeking works.
 */

const PROXY_HEADERS = {
  "content-type": "audio/mpeg",
  "content-disposition": "inline",
  "cache-control": "private, no-store",
  "x-content-type-options": "nosniff",
  "accept-ranges": "bytes",
} as const;

/** Parse `bytes=start-end` (either end may be omitted). Null when malformed. */
function parseRange(header: string | null, total: number): { start: number; end: number } | null {
  if (!header) return null;
  const m = /^bytes=(\d*)-(\d*)$/.exec(header.trim());
  if (!m) return null;
  const start = m[1] ? Number(m[1]) : 0;
  const end = m[2] ? Number(m[2]) : total - 1;
  if (!Number.isFinite(start) || !Number.isFinite(end) || start < 0 || end < start || start >= total) return null;
  return { start, end: Math.min(end, total - 1) };
}

export async function GET(req: Request) {
  const session = await getSession();
  if (!session) return new Response("Unauthorized", { status: 401 });
  const url = new URL(req.url);
  const setId = url.searchParams.get("set") ?? "";
  const qRaw = url.searchParams.get("q") ?? "";
  const qIndex = Number(qRaw);
  const exp = Number(url.searchParams.get("exp") ?? 0);
  const sig = url.searchParams.get("sig") ?? "";
  const viewer = url.searchParams.get("v") ?? "";

  // Token must be valid AND bound to the logged-in viewer.
  if (!Number.isInteger(qIndex) || qIndex < 0 || viewer !== session.user.userId || !verifyListeningAudioToken(setId, qIndex, viewer, exp, sig)) {
    return new Response("Forbidden", { status: 403 });
  }

  const segment = await getStoredListeningSegment(setId, qIndex);
  if (!segment || (!segment.audioUrl && !segment.audioObjectId)) return new Response("Not found", { status: 404 });

  const rangeHeader = req.headers.get("range");

  // (1) Storage object id: read server-side, slice for Range.
  // Kokoro segments carry an audioObjectId ("seg_<uuid>") that was never
  // registered in storageObjects, so readObject throws FILE_NOT_FOUND —
  // fall through to the Blob URL below instead of failing the request.
  if (segment.audioObjectId) {
    try {
      const obj = await readObject(segment.audioObjectId);
      const data = obj.data;
      const range = parseRange(rangeHeader, data.length);
      if (range) {
        const slice = data.subarray(range.start, range.end + 1);
        return new Response(new Uint8Array(slice), {
          status: 206,
          headers: {
            ...PROXY_HEADERS,
            "content-length": String(slice.length),
            "content-range": `bytes ${range.start}-${range.end}/${data.length}`,
          },
        });
      }
      return new Response(new Uint8Array(data), { headers: { ...PROXY_HEADERS, "content-length": String(data.length) } });
    } catch {
      // Missing storage-object row: fall through to (2), the stored Blob URL.
    }
  }

  // (2) Stored Blob URL: fetch server-side through the Vercel Blob SDK
  // with private access (BLOB_READ_WRITE_TOKEN). The store is private, so
  // a raw unauthenticated fetch is rejected (403) — never fetch it raw.
  // The Blob URL itself is never exposed to the client.
  if (segment.audioUrl) {
    if (!process.env.BLOB_READ_WRITE_TOKEN) {
      return new Response("音檔儲存尚未設定，請稍後再試。", { status: 503 });
    }
    let blobResult: Awaited<ReturnType<typeof getBlob>> | null;
    try {
      blobResult = await getBlob(segment.audioUrl, {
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
      // Upstream honoured the Range request: forward its 206 + range headers.
      headers["content-range"] = upstreamRange;
      if (upstreamLength) headers["content-length"] = upstreamLength;
      return new Response(blobResult.stream, { status: 206, headers });
    }
    // No Range (or upstream ignored it): full body, 200.
    headers["content-length"] = upstreamLength ?? String(blobResult.blob.size);
    return new Response(blobResult.stream, { headers });
  }

  return new Response("Not found", { status: 404 });
}
