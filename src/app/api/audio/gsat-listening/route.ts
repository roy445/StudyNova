import { get as getBlob, head as headBlob } from "@vercel/blob";
import { eq } from "drizzle-orm";
import { db } from "@/db";
import { getSession } from "@/server/auth";
import { verifyGsatListeningAudioToken } from "@/server/audio-proxy";
import {
  decideUpstreamRangeBody,
  parseContentRange,
  parseRangeHeader,
  sliceByteStream,
} from "@/server/audio-range";
import { listeningSets } from "@/server/listening";

export const dynamic = "force-dynamic";
export const runtime = "nodejs";
// A capped chunk normally streams in seconds; this only guards a slow
// client holding the response open (the route previously had no
// maxDuration, so a whole-file stream could be cut mid-playback).
export const maxDuration = 300;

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
 * always audio/mpeg. There is no download button anywhere in the
 * listening UI and no native <audio controls> element.
 *
 * Range handling is owned by this route, NOT delegated to upstream
 * (see src/server/audio-range.ts for the 1:21-stop root cause): the
 * true total comes from `head()`, the client's range is parsed,
 * clamped and capped to one chunk, and the upstream response is
 * validated — if Blob ignored the Range header and sent the full body,
 * the exact slice is cut from the stream here. Every 206 carries
 * proxy-computed content-range/content-length, so the media element
 * can always resume with the next range request instead of stopping
 * at the end of the buffer and restarting on play.
 */

const PROXY_HEADERS = {
  "content-type": "audio/mpeg",
  "content-disposition": "inline",
  "cache-control": "private, no-store",
  "x-content-type-options": "nosniff",
  "accept-ranges": "bytes",
} as const;

function positiveIntHeader(value: string | null): number | null {
  if (value === null) return null;
  const n = Number(value);
  return Number.isSafeInteger(n) && n > 0 ? n : null;
}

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
  if (!process.env.BLOB_READ_WRITE_TOKEN) {
    return new Response("音檔儲存尚未設定，請稍後再試。", { status: 503 });
  }
  const audioUrl = set.audioUrl;

  // Authoritative total size. `get()` cannot provide it: its blob.size
  // is the content-length of that one (possibly partial) response.
  // If head() fails we still try to serve from the get() response.
  let total: number | null = null;
  try {
    const meta = await headBlob(audioUrl);
    if (Number.isSafeInteger(meta.size) && meta.size > 0) total = meta.size;
  } catch {
    total = null;
  }

  const rangeHeader = req.headers.get("range");
  const parsed = total !== null ? parseRangeHeader(rangeHeader, total) : { kind: "none" as const };
  if (parsed.kind === "unsatisfiable") {
    return new Response("Range not satisfiable", {
      status: 416,
      headers: { ...PROXY_HEADERS, "content-range": `bytes */${total}` },
    });
  }

  const fetchBlob = async (range: { start: number; end: number } | null) => {
    try {
      const result = await getBlob(audioUrl, {
        access: "private",
        headers: range ? { Range: `bytes=${range.start}-${range.end}` } : undefined,
      });
      return result && result.stream ? result : null;
    } catch {
      return null;
    }
  };

  if (parsed.kind === "range" && total !== null) {
    // Forward the exact capped range; if upstream rejects Range
    // outright (SDK throws on 416/400), retry without it and slice.
    let blobResult = await fetchBlob(parsed);
    let retriedWithoutRange = false;
    if (!blobResult) {
      blobResult = await fetchBlob(null);
      retriedWithoutRange = true;
    }
    if (!blobResult || !blobResult.stream) return new Response("Not found", { status: 404 });

    const decision = retriedWithoutRange
      ? {
          action: "slice" as const,
          skip: parsed.start,
          take: parsed.end - parsed.start + 1,
          start: parsed.start,
          end: parsed.end,
        }
      : decideUpstreamRangeBody({
          requested: parsed,
          total,
          upstreamContentRange: blobResult.headers.get("content-range"),
          upstreamContentLength: positiveIntHeader(blobResult.headers.get("content-length")),
        });
    const body =
      decision.action === "slice"
        ? sliceByteStream(blobResult.stream, decision.skip, decision.take)
        : blobResult.stream;
    return new Response(body, {
      status: 206,
      headers: {
        ...PROXY_HEADERS,
        "content-range": `bytes ${decision.start}-${decision.end}/${total}`,
        "content-length": String(decision.end - decision.start + 1),
      },
    });
  }

  // No (valid) client range, or total unknown because head() failed.
  // Forward a syntactically single range verbatim only in the
  // head()-failed case, and still validate what comes back instead of
  // trusting it: a partial body must never be labelled 200 (that is
  // what made the player think the file ended at ~1:21).
  const forwardRange =
    total === null && rangeHeader && /^bytes=\d*-\d*$/.test(rangeHeader.trim())
      ? rangeHeader.trim()
      : null;
  let blobResult: Awaited<ReturnType<typeof getBlob>> | null;
  try {
    blobResult = await getBlob(audioUrl, {
      access: "private",
      headers: forwardRange ? { Range: forwardRange } : undefined,
    });
  } catch {
    blobResult = null;
  }
  if (!blobResult || !blobResult.stream) return new Response("Not found", { status: 404 });

  const upstreamRange = parseContentRange(blobResult.headers.get("content-range"));
  const upstreamLength = positiveIntHeader(blobResult.headers.get("content-length"));
  if (upstreamRange) {
    const headers: Record<string, string> = {
      ...PROXY_HEADERS,
      "content-range": `bytes ${upstreamRange.start}-${upstreamRange.end}/${upstreamRange.total ?? "*"}`,
      "content-length": String(upstreamRange.end - upstreamRange.start + 1),
    };
    return new Response(blobResult.stream, { status: 206, headers });
  }
  const headers: Record<string, string> = { ...PROXY_HEADERS };
  const fullLength = total ?? upstreamLength;
  if (fullLength !== null) headers["content-length"] = String(fullLength);
  return new Response(blobResult.stream, { headers });
}
