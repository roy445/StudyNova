/**
 * Byte-range helpers for the signed listening-audio proxies.
 *
 * Why this exists (GSAT listening stopped at ~1:21, pressing play
 * restarted from 0): the proxy used to forward the browser's Range
 * header verbatim to Vercel Blob `get()` and trust whatever came back —
 * 206 only if upstream sent a `content-range` header, otherwise 200
 * with upstream's `content-length`. That breaks media playback whenever
 * upstream does not behave like a textbook range server:
 *
 *   - Upstream ignores Range and returns the full body with 200.
 *     The browser asked for `bytes=N-` (resume / next chunk) but got a
 *     200 full body, which media elements treat as a non-seekable
 *     progressive download: when the (unbounded, whole-file) stream is
 *     cut — function duration limit, throttled media download — playback
 *     stops at the end of the buffer and pressing play reloads from 0.
 *   - Upstream returns a partial body WITHOUT `content-range`. The
 *     proxy labelled it 200 with the partial `content-length`, so the
 *     browser believed the file simply ended at that chunk (~1:21 of
 *     audio), fired `ended`, and play restarted from the beginning.
 *   - `@vercel/blob` `get()` always reports `statusCode: 200` and its
 *     `blob.size` is the content-length of THIS response (partial when
 *     Range was honoured), never the object total — so it cannot be
 *     used as the total, and is 0 when upstream sends no content-length.
 *
 * The fix: the proxy owns range semantics. It learns the true total via
 * `head()`, parses/clamps/caps the client's range itself, forwards the
 * exact capped range upstream, then VALIDATES the upstream response and
 * slices the stream itself when upstream ignored the range. Every 206
 * it emits carries proxy-computed `content-range`/`content-length`.
 */

/**
 * Cap each 206 response at 4 MiB (~4 minutes at 128 kbps). Browsers
 * happily issue the next range request when a chunk ends; capping keeps
 * every function invocation short instead of holding one whole-file
 * stream open while the media element throttles its download, which is
 * what got the connection cut mid-file.
 */
export const MAX_AUDIO_CHUNK_BYTES = 4 * 1024 * 1024;

export type ParsedRange =
  | { kind: "none" }
  | { kind: "range"; start: number; end: number }
  | { kind: "unsatisfiable" };

/**
 * Parse a single-range `Range` header against the known total size.
 * Malformed, multi-range, or non-bytes headers are ignored (`none`),
 * per RFC 9110 §14.2 — the caller then serves a plain 200.
 * The returned end is clamped to the file and capped to one chunk.
 */
export function parseRangeHeader(header: string | null, total: number): ParsedRange {
  if (!header) return { kind: "none" };
  const m = /^bytes=(\d*)-(\d*)$/.exec(header.trim());
  if (!m || (m[1] === "" && m[2] === "")) return { kind: "none" };
  if (!Number.isSafeInteger(total) || total <= 0) return { kind: "unsatisfiable" };

  let start: number;
  let end: number;
  if (m[1] === "") {
    // Suffix range: last N bytes.
    const suffix = Number(m[2]);
    if (!Number.isSafeInteger(suffix) || suffix <= 0) return { kind: "none" };
    start = Math.max(0, total - suffix);
    end = total - 1;
  } else {
    start = Number(m[1]);
    if (!Number.isSafeInteger(start)) return { kind: "none" };
    if (start >= total) return { kind: "unsatisfiable" };
    end = m[2] === "" ? total - 1 : Number(m[2]);
    if (!Number.isSafeInteger(end) || end < start) return { kind: "none" };
    end = Math.min(end, total - 1);
  }
  end = Math.min(end, start + MAX_AUDIO_CHUNK_BYTES - 1);
  return { kind: "range", start, end };
}

/** Parse an upstream `content-range: bytes start-end/total|*` header. */
export function parseContentRange(
  header: string | null,
): { start: number; end: number; total: number | null } | null {
  if (!header) return null;
  const m = /^bytes (\d+)-(\d+)\/(\d+|\*)$/.exec(header.trim());
  if (!m) return null;
  const start = Number(m[1]);
  const end = Number(m[2]);
  if (!Number.isSafeInteger(start) || !Number.isSafeInteger(end) || end < start) return null;
  return { start, end, total: m[3] === "*" ? null : Number(m[3]) };
}

export type UpstreamRangeDecision =
  | { action: "passthrough"; start: number; end: number }
  | { action: "slice"; skip: number; take: number; start: number; end: number };

/**
 * Decide how to turn an upstream response into the exact 206 body the
 * client asked for, given the requested (already clamped/capped) range
 * and the true total. Never trusts upstream status/headers blindly:
 *
 * - Upstream `content-range` starting at the requested start: partial
 *   body. Pass through (using upstream's end if it sent less than
 *   asked), or trim the tail if it sent more than asked.
 * - No `content-range`, but `content-length` is at most the requested
 *   length and less than the total: a partial body whose range header
 *   was dropped — pass through and synthesise the range ourselves.
 *   (A full body would have length === total, so this cannot be one.)
 * - `content-length` longer than requested but shorter than total:
 *   partial body from the requested start, longer than asked — trim.
 * - Otherwise (length === total, or no length at all): upstream
 *   ignored Range and sent the full body — slice skip/take ourselves.
 *   Chunked partial bodies without any length/range header would be
 *   misread by this last branch, but Blob objects are served with a
 *   content-length; range-ignored full bodies are the observed failure.
 */
export function decideUpstreamRangeBody(args: {
  requested: { start: number; end: number };
  total: number;
  upstreamContentRange: string | null;
  upstreamContentLength: number | null;
}): UpstreamRangeDecision {
  const { requested, total } = args;
  const requestedLength = requested.end - requested.start + 1;

  const upstreamRange = parseContentRange(args.upstreamContentRange);
  if (upstreamRange && upstreamRange.start === requested.start) {
    const upstreamEnd = Math.min(upstreamRange.end, total - 1);
    if (upstreamEnd <= requested.end) {
      return { action: "passthrough", start: requested.start, end: upstreamEnd };
    }
    return { action: "slice", skip: 0, take: requestedLength, start: requested.start, end: requested.end };
  }

  const length = args.upstreamContentLength;
  if (length !== null && length > 0 && length < total) {
    if (length <= requestedLength) {
      return { action: "passthrough", start: requested.start, end: requested.start + length - 1 };
    }
    return { action: "slice", skip: 0, take: requestedLength, start: requested.start, end: requested.end };
  }

  return {
    action: "slice",
    skip: requested.start,
    take: requestedLength,
    start: requested.start,
    end: requested.end,
  };
}

/**
 * Stream exactly `take` bytes after skipping `skip` bytes, without
 * buffering the whole object. Cancels the upstream reader as soon as
 * the slice is complete or the client disconnects, so an ignored-range
 * full-body response is not downloaded to the end.
 */
export function sliceByteStream(
  stream: ReadableStream<Uint8Array>,
  skip: number,
  take: number,
): ReadableStream<Uint8Array> {
  const reader = stream.getReader();
  let remainingSkip = skip;
  let remainingTake = take;
  let cancelled = false;

  const cancelUpstream = async () => {
    if (cancelled) return;
    cancelled = true;
    try {
      await reader.cancel();
    } catch {
      // Upstream already gone; nothing to clean up.
    }
  };

  return new ReadableStream<Uint8Array>({
    async pull(controller) {
      while (remainingTake > 0) {
        const { done, value } = await reader.read();
        if (done || !value) {
          controller.close();
          return;
        }
        let chunk = value;
        if (remainingSkip > 0) {
          if (chunk.length <= remainingSkip) {
            remainingSkip -= chunk.length;
            continue;
          }
          chunk = chunk.subarray(remainingSkip);
          remainingSkip = 0;
        }
        if (chunk.length > remainingTake) chunk = chunk.subarray(0, remainingTake);
        remainingTake -= chunk.length;
        controller.enqueue(chunk);
        if (remainingTake === 0) {
          controller.close();
          await cancelUpstream();
        }
        return;
      }
      controller.close();
      await cancelUpstream();
    },
    async cancel() {
      await cancelUpstream();
    },
  });
}
