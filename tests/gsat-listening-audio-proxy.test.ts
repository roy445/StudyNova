import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

/**
 * GSAT listening audio proxy (GET /api/audio/gsat-listening).
 *
 * Bug: playback stopped at ~1:21 and pressing play restarted from 0.
 * The route forwarded the browser's Range verbatim to Vercel Blob
 * `get()` and trusted the response: 206 only when upstream sent
 * `content-range`, otherwise 200 with upstream's content-length.
 * Upstream ignoring Range (200 full body) makes the media element
 * treat the stream as non-seekable progressive download — a cut
 * connection stops playback at the buffer end and play reloads from 0.
 * Upstream returning a partial body without `content-range` was
 * labelled 200 + partial content-length, so the browser believed the
 * file ended at that chunk (~1:21), fired `ended`, and play restarted.
 * `@vercel/blob` get() also always reports statusCode 200 and
 * blob.size = that response's content-length, never the total.
 *
 * Fix under test: total from head(), range parsed/clamped/capped by
 * the proxy, upstream validated and sliced server-side when it ignored
 * Range, proxy-computed content-range/content-length on every 206.
 */

const { getSession, signObjectUrl, verifyObjectSignature, getBlob, headBlob, dbSelect } =
  vi.hoisted(() => ({
    getSession: vi.fn(),
    signObjectUrl: vi.fn(),
    verifyObjectSignature: vi.fn(),
    getBlob: vi.fn(),
    headBlob: vi.fn(),
    dbSelect: vi.fn(),
  }));

vi.mock("@/server/auth", () => ({ getSession }));
vi.mock("@/server/storage", () => ({ signObjectUrl, verifyObjectSignature }));
vi.mock("@vercel/blob", () => ({ get: getBlob, head: headBlob }));
vi.mock("@/db", () => ({
  db: {
    select: () => ({
      from: () => ({
        where: () => ({ limit: () => dbSelect() }),
      }),
    }),
  },
}));
vi.mock("@/server/listening", () => ({
  listeningSets: { id: "id", audioUrl: "audioUrl" },
}));
vi.mock("drizzle-orm", () => ({ eq: vi.fn(() => ({})) }));

import { GET } from "@/app/api/audio/gsat-listening/route";
import { GSAT_LISTENING_AUDIO_TTL_SEC, signGsatListeningAudioUrl } from "@/server/audio-proxy";
import { MAX_AUDIO_CHUNK_BYTES, parseRangeHeader } from "@/server/audio-range";

const VIEWER = "user-1";
const SET_ID = "gsat-listening-115-example-7";
const AUDIO_URL = "https://store-xyz.private.blob.vercel-storage.com/gsat-115-7.mp3";
// 10 bytes standing in for the full-test mp3.
const MP3 = new Uint8Array([0, 1, 2, 3, 4, 5, 6, 7, 8, 9]);

function req(headers: Record<string, string> = {}) {
  return new Request(
    `http://localhost/api/audio/gsat-listening?set=${SET_ID}&exp=9999999999&sig=sig&v=${VIEWER}`,
    { headers },
  );
}

function blobResult(bytes: Uint8Array, headers: Record<string, string> = {}) {
  return {
    statusCode: 200 as const,
    stream: new Response(Buffer.from(bytes)).body,
    headers: new Headers(headers),
    blob: {
      url: AUDIO_URL,
      downloadUrl: AUDIO_URL,
      pathname: "gsat-115-7.mp3",
      contentType: "audio/mpeg",
      // SDK semantics: size = this response's content-length.
      size: Number(headers["content-length"] ?? 0),
      contentDisposition: "",
      cacheControl: "",
      uploadedAt: new Date(),
      etag: "etag-1",
    },
  };
}

describe("GET /api/audio/gsat-listening range handling", () => {
  const savedToken = process.env.BLOB_READ_WRITE_TOKEN;

  beforeEach(() => {
    vi.clearAllMocks();
    process.env.BLOB_READ_WRITE_TOKEN = "vercel_blob_rw_test_token";
    getSession.mockResolvedValue({ user: { userId: VIEWER } });
    verifyObjectSignature.mockReturnValue(true);
    dbSelect.mockResolvedValue([{ audioUrl: AUDIO_URL }]);
    headBlob.mockResolvedValue({ size: MP3.length, url: AUDIO_URL, pathname: "gsat-115-7.mp3" });
  });

  afterEach(() => {
    if (savedToken === undefined) delete process.env.BLOB_READ_WRITE_TOKEN;
    else process.env.BLOB_READ_WRITE_TOKEN = savedToken;
  });

  it("(bug) upstream ignores Range (200 full body, no content-range): proxy slices and answers 206", async () => {
    getBlob.mockResolvedValue(blobResult(MP3, { "content-length": "10" }));

    const res = await GET(req({ Range: "bytes=2-5" }));
    expect(res.status).toBe(206);
    expect(res.headers.get("content-range")).toBe("bytes 2-5/10");
    expect(res.headers.get("content-length")).toBe("4");
    expect(new Uint8Array(await res.arrayBuffer())).toEqual(new Uint8Array([2, 3, 4, 5]));
    expect(getBlob).toHaveBeenCalledWith(AUDIO_URL, {
      access: "private",
      headers: { Range: "bytes=2-5" },
    });
  });

  it("(bug) upstream partial body WITHOUT content-range is not labelled 200/end-of-file", async () => {
    getBlob.mockResolvedValue(blobResult(new Uint8Array([2, 3, 4, 5]), { "content-length": "4" }));

    const res = await GET(req({ Range: "bytes=2-5" }));
    expect(res.status).toBe(206);
    expect(res.headers.get("content-range")).toBe("bytes 2-5/10");
    expect(res.headers.get("content-length")).toBe("4");
    expect(new Uint8Array(await res.arrayBuffer())).toEqual(new Uint8Array([2, 3, 4, 5]));
  });

  it("upstream proper 206 passes through with proxy-computed headers", async () => {
    getBlob.mockResolvedValue(
      blobResult(new Uint8Array([2, 3, 4, 5]), {
        "content-range": "bytes 2-5/10",
        "content-length": "4",
      }),
    );

    const res = await GET(req({ Range: "bytes=2-5" }));
    expect(res.status).toBe(206);
    expect(res.headers.get("content-range")).toBe("bytes 2-5/10");
    expect(res.headers.get("content-length")).toBe("4");
    expect(new Uint8Array(await res.arrayBuffer())).toEqual(new Uint8Array([2, 3, 4, 5]));
  });

  it("open-ended range is capped to one chunk so no whole-file stream is held open", async () => {
    const total = MAX_AUDIO_CHUNK_BYTES * 3;
    headBlob.mockResolvedValue({ size: total, url: AUDIO_URL, pathname: "gsat-115-7.mp3" });
    getBlob.mockResolvedValue(
      blobResult(new Uint8Array([0, 1, 2, 3]), {
        "content-range": `bytes 0-${MAX_AUDIO_CHUNK_BYTES - 1}/${total}`,
        "content-length": String(MAX_AUDIO_CHUNK_BYTES),
      }),
    );

    const res = await GET(req({ Range: "bytes=0-" }));
    expect(res.status).toBe(206);
    expect(res.headers.get("content-range")).toBe(
      `bytes 0-${MAX_AUDIO_CHUNK_BYTES - 1}/${total}`,
    );
    expect(res.headers.get("content-length")).toBe(String(MAX_AUDIO_CHUNK_BYTES));
    expect(getBlob).toHaveBeenCalledWith(AUDIO_URL, {
      access: "private",
      headers: { Range: `bytes=0-${MAX_AUDIO_CHUNK_BYTES - 1}` },
    });
  });

  it("resume range past the first chunk slices correctly across stream chunk boundaries", async () => {
    // Upstream ignores Range and streams the full body in 3-byte chunks.
    const stream = new ReadableStream<Uint8Array>({
      start(controller) {
        controller.enqueue(new Uint8Array([0, 1, 2]));
        controller.enqueue(new Uint8Array([3, 4, 5]));
        controller.enqueue(new Uint8Array([6, 7, 8]));
        controller.enqueue(new Uint8Array([9]));
        controller.close();
      },
    });
    getBlob.mockResolvedValue({
      ...blobResult(MP3, { "content-length": "10" }),
      stream,
    });

    const res = await GET(req({ Range: "bytes=4-8" }));
    expect(res.status).toBe(206);
    expect(res.headers.get("content-range")).toBe("bytes 4-8/10");
    expect(new Uint8Array(await res.arrayBuffer())).toEqual(new Uint8Array([4, 5, 6, 7, 8]));
  });

  it("suffix range and end clamping", async () => {
    getBlob.mockImplementation(async () => blobResult(MP3, { "content-length": "10" }));

    const suffix = await GET(req({ Range: "bytes=-3" }));
    expect(suffix.status).toBe(206);
    expect(suffix.headers.get("content-range")).toBe("bytes 7-9/10");
    expect(new Uint8Array(await suffix.arrayBuffer())).toEqual(new Uint8Array([7, 8, 9]));

    const clamped = await GET(req({ Range: "bytes=8-9999" }));
    expect(clamped.status).toBe(206);
    expect(clamped.headers.get("content-range")).toBe("bytes 8-9/10");
    expect(new Uint8Array(await clamped.arrayBuffer())).toEqual(new Uint8Array([8, 9]));
  });

  it("unsatisfiable range is 416 with content-range */total, upstream never fetched", async () => {
    const res = await GET(req({ Range: "bytes=10-" }));
    expect(res.status).toBe(416);
    expect(res.headers.get("content-range")).toBe("bytes */10");
    expect(getBlob).not.toHaveBeenCalled();
  });

  it("no Range: 200 full body with the true total as content-length", async () => {
    getBlob.mockResolvedValue(blobResult(MP3, { "content-length": "10" }));

    const res = await GET(req());
    expect(res.status).toBe(200);
    expect(res.headers.get("content-length")).toBe("10");
    expect(res.headers.get("content-range")).toBeNull();
    expect(new Uint8Array(await res.arrayBuffer())).toEqual(MP3);
    expect(getBlob).toHaveBeenCalledWith(AUDIO_URL, { access: "private", headers: undefined });
  });

  it("upstream rejecting Range outright: retries without Range and slices", async () => {
    getBlob
      .mockRejectedValueOnce(new Error("Failed to fetch blob: 416 Range Not Satisfiable"))
      .mockResolvedValueOnce(blobResult(MP3, { "content-length": "10" }));

    const res = await GET(req({ Range: "bytes=6-9" }));
    expect(res.status).toBe(206);
    expect(res.headers.get("content-range")).toBe("bytes 6-9/10");
    expect(new Uint8Array(await res.arrayBuffer())).toEqual(new Uint8Array([6, 7, 8, 9]));
    expect(getBlob).toHaveBeenCalledTimes(2);
  });

  it("head() failure still never labels a partial body as 200", async () => {
    headBlob.mockRejectedValue(new Error("head failed"));
    getBlob.mockResolvedValue(
      blobResult(new Uint8Array([2, 3, 4, 5]), {
        "content-range": "bytes 2-5/10",
        "content-length": "4",
      }),
    );

    const res = await GET(req({ Range: "bytes=2-5" }));
    expect(res.status).toBe(206);
    expect(res.headers.get("content-range")).toBe("bytes 2-5/10");
    expect(res.headers.get("content-length")).toBe("4");
  });

  it("anti-download headers kept, no filename, no Blob URL leaked", async () => {
    getBlob.mockResolvedValue(blobResult(MP3, { "content-length": "10" }));

    const res = await GET(req({ Range: "bytes=0-3" }));
    expect(res.headers.get("content-type")).toBe("audio/mpeg");
    expect(res.headers.get("content-disposition")).toBe("inline");
    expect(res.headers.get("content-disposition")).not.toContain("filename");
    expect(res.headers.get("cache-control")).toBe("private, no-store");
    expect(res.headers.get("accept-ranges")).toBe("bytes");
    for (const value of res.headers.values()) {
      expect(value).not.toContain("blob.vercel-storage.com");
    }
  });

  it("401 without session, 403 for bad token, 404 when audio not uploaded", async () => {
    getSession.mockResolvedValueOnce(null);
    expect((await GET(req())).status).toBe(401);

    verifyObjectSignature.mockReturnValueOnce(false);
    expect((await GET(req())).status).toBe(403);

    dbSelect.mockResolvedValueOnce([{ audioUrl: null }]);
    expect((await GET(req())).status).toBe(404);
    expect(getBlob).not.toHaveBeenCalled();
  });
});

describe("parseRangeHeader", () => {
  it("ignores malformed, multi-range and non-bytes headers", () => {
    expect(parseRangeHeader(null, 10)).toEqual({ kind: "none" });
    expect(parseRangeHeader("bytes=0-1,4-5", 10)).toEqual({ kind: "none" });
    expect(parseRangeHeader("items=0-1", 10)).toEqual({ kind: "none" });
    expect(parseRangeHeader("bytes=-", 10)).toEqual({ kind: "none" });
    expect(parseRangeHeader("bytes=5-2", 10)).toEqual({ kind: "none" });
  });

  it("caps open-ended ranges to one chunk", () => {
    expect(parseRangeHeader("bytes=0-", MAX_AUDIO_CHUNK_BYTES * 2)).toEqual({
      kind: "range",
      start: 0,
      end: MAX_AUDIO_CHUNK_BYTES - 1,
    });
  });
});

describe("GSAT listening token TTL", () => {
  it("signs with a 3-hour TTL so chunk requests survive a full exam with pauses", () => {
    signObjectUrl.mockImplementation(
      (objectId: string, viewerId: string, ttlSec: number) =>
        `/api/files/${objectId}?exp=${1_700_000_000 + ttlSec}&sig=sig&v=${viewerId}`,
    );
    const url = signGsatListeningAudioUrl(SET_ID, VIEWER);
    expect(GSAT_LISTENING_AUDIO_TTL_SEC).toBe(3 * 60 * 60);
    expect(signObjectUrl).toHaveBeenCalledWith(
      `gsat-listening-audio:${SET_ID}`,
      VIEWER,
      GSAT_LISTENING_AUDIO_TTL_SEC,
    );
    expect(url).toContain(`/api/audio/gsat-listening?set=${SET_ID}`);
    expect(url).toContain(`exp=${1_700_000_000 + GSAT_LISTENING_AUDIO_TTL_SEC}`);
  });
});
