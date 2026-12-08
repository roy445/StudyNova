import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

/**
 * Listening audio proxy (GET /api/audio/listening) — fallback coverage.
 *
 * Root cause under test: Kokoro segments carry audioObjectId "seg_<uuid>"
 * that was NEVER registered in storageObjects, so path (1) threw
 * FILE_NOT_FOUND (500) and the route never reached path (2); path (2)
 * then did a raw unauthenticated fetch of a private Blob URL (403).
 * The fix: path (1) falls through on any readObject failure, and path (2)
 * reads through the Vercel Blob SDK with private access.
 *
 * Everything external is mocked: session, token check, segment lookup,
 * storage read, and the Blob SDK. The HMAC token itself is already
 * covered by tests/listening-segments.test.ts.
 */

const { getSession, verifyToken, getSegment, readObject, getBlob } = vi.hoisted(() => ({
  getSession: vi.fn(),
  verifyToken: vi.fn(),
  getSegment: vi.fn(),
  readObject: vi.fn(),
  getBlob: vi.fn(),
}));

vi.mock("@/server/auth", () => ({ getSession }));
vi.mock("@/server/audio-proxy", () => ({ verifyListeningAudioToken: verifyToken }));
vi.mock("@/server/listening", () => ({ getStoredListeningSegment: getSegment }));
vi.mock("@/server/storage", () => ({ readObject }));
vi.mock("@vercel/blob", () => ({ get: getBlob }));

import { GET } from "@/app/api/audio/listening/route";
import { buildQuestionAudioSegment, getQuestionSpeechText, type ListeningQuestion } from "@/lib/listening-sync";

const VIEWER = "user-1";
const SET_ID = "set-abc";
const AUDIO_URL = "https://store-xyz.public.blob.vercel-storage.com/seg_11111111-2222-3333-4444-555555555555.mp3";
const MP3 = new Uint8Array([0x49, 0x44, 0x33, 0x04, 0x00, 0x00, 0x00, 0x00, 0x00, 0x21]);

function req(q = 0, headers: Record<string, string> = {}) {
  return new Request(`http://localhost/api/audio/listening?set=${SET_ID}&q=${q}&exp=9999999999&sig=sig&v=${VIEWER}`, { headers });
}

function blobResult(bytes: Uint8Array, extraHeaders: Record<string, string> = {}) {
  return {
    statusCode: 200 as const,
    stream: new Response(Buffer.from(bytes)).body,
    headers: new Headers({ "content-length": String(bytes.length), ...extraHeaders }),
    blob: {
      url: AUDIO_URL,
      downloadUrl: AUDIO_URL,
      pathname: "seg_11111111-2222-3333-4444-555555555555.mp3",
      contentType: "audio/mpeg",
      size: bytes.length,
      contentDisposition: "",
      cacheControl: "",
      uploadedAt: new Date(),
      etag: "etag-1",
    },
  };
}

describe("GET /api/audio/listening proxy fallback", () => {
  const savedToken = process.env.BLOB_READ_WRITE_TOKEN;

  beforeEach(() => {
    vi.clearAllMocks();
    process.env.BLOB_READ_WRITE_TOKEN = "vercel_blob_rw_test_token";
    getSession.mockResolvedValue({ user: { userId: VIEWER } });
    verifyToken.mockReturnValue(true);
  });

  afterEach(() => {
    if (savedToken === undefined) delete process.env.BLOB_READ_WRITE_TOKEN;
    else process.env.BLOB_READ_WRITE_TOKEN = savedToken;
  });

  it("(a) returns audio bytes via the Blob fallback when storageObjects has NO row for the segment id", async () => {
    getSegment.mockResolvedValue({ qIndex: 0, text: "Hello.", startSec: 0, endSec: 5, audioUrl: AUDIO_URL, audioObjectId: "seg_11111111-2222-3333-4444-555555555555", estimated: false });
    readObject.mockRejectedValue(new Error("FILE_NOT_FOUND"));
    getBlob.mockResolvedValue(blobResult(MP3));

    const res = await GET(req());
    expect(res.status).toBe(200);
    expect(new Uint8Array(await res.arrayBuffer())).toEqual(MP3);
    expect(res.headers.get("content-type")).toBe("audio/mpeg");
    expect(res.headers.get("content-disposition")).toBe("inline");
    expect(res.headers.get("content-disposition")).not.toContain("filename");
    expect(res.headers.get("cache-control")).toBe("private, no-store");
    expect(readObject).toHaveBeenCalledWith("seg_11111111-2222-3333-4444-555555555555");
    expect(getBlob).toHaveBeenCalledWith(AUDIO_URL, { access: "private", headers: undefined });
  });

  it("(b) returns an honest 503 (Traditional Chinese) when the Blob token is absent", async () => {
    delete process.env.BLOB_READ_WRITE_TOKEN;
    getSegment.mockResolvedValue({ qIndex: 0, text: "Hello.", startSec: 0, endSec: 5, audioUrl: AUDIO_URL, audioObjectId: "seg_11111111-2222-3333-4444-555555555555", estimated: false });
    readObject.mockRejectedValue(new Error("FILE_NOT_FOUND"));

    const res = await GET(req());
    expect(res.status).toBe(503);
    expect(await res.text()).toContain("音檔儲存尚未設定");
    expect(getBlob).not.toHaveBeenCalled();
  });

  it("(c) path (1) still works when a storageObjects row exists (Blob SDK never called)", async () => {
    const stored = Buffer.from([1, 2, 3, 4, 5, 6, 7, 8, 9, 10]);
    getSegment.mockResolvedValue({ qIndex: 0, text: "Hello.", startSec: 0, endSec: 5, audioUrl: AUDIO_URL, audioObjectId: "obj-1", estimated: false });
    readObject.mockResolvedValue({ data: stored, mimeType: "audio/mpeg", filename: "seg.mp3", userId: null });

    const res = await GET(req());
    expect(res.status).toBe(200);
    expect(new Uint8Array(await res.arrayBuffer())).toEqual(new Uint8Array(stored));
    expect(getBlob).not.toHaveBeenCalled();
  });

  it("(d1) Range works on path (1): 206 + content-range + sliced bytes", async () => {
    const stored = Buffer.from([0, 1, 2, 3, 4, 5, 6, 7, 8, 9]);
    getSegment.mockResolvedValue({ qIndex: 0, text: "Hello.", startSec: 0, endSec: 5, audioUrl: AUDIO_URL, audioObjectId: "obj-1", estimated: false });
    readObject.mockResolvedValue({ data: stored, mimeType: "audio/mpeg", filename: "seg.mp3", userId: null });

    const res = await GET(req(0, { Range: "bytes=2-5" }));
    expect(res.status).toBe(206);
    expect(res.headers.get("content-range")).toBe("bytes 2-5/10");
    expect(res.headers.get("content-length")).toBe("4");
    expect(new Uint8Array(await res.arrayBuffer())).toEqual(new Uint8Array([2, 3, 4, 5]));
  });

  it("(d2) Range works on path (2): forwards Range to the Blob SDK and returns its 206", async () => {
    const slice = new Uint8Array([2, 3, 4, 5]);
    getSegment.mockResolvedValue({ qIndex: 0, text: "Hello.", startSec: 0, endSec: 5, audioUrl: AUDIO_URL, audioObjectId: "seg_11111111-2222-3333-4444-555555555555", estimated: false });
    readObject.mockRejectedValue(new Error("FILE_NOT_FOUND"));
    getBlob.mockResolvedValue(blobResult(slice, { "content-range": "bytes 2-5/10", "content-length": "4" }));

    const res = await GET(req(0, { Range: "bytes=2-5" }));
    expect(res.status).toBe(206);
    expect(res.headers.get("content-range")).toBe("bytes 2-5/10");
    expect(res.headers.get("content-length")).toBe("4");
    expect(new Uint8Array(await res.arrayBuffer())).toEqual(slice);
    expect(getBlob).toHaveBeenCalledWith(AUDIO_URL, { access: "private", headers: { Range: "bytes=2-5" } });
  });

  it("returns 404 when the Blob object is missing (null from the SDK)", async () => {
    getSegment.mockResolvedValue({ qIndex: 0, text: "Hello.", startSec: 0, endSec: 5, audioUrl: AUDIO_URL, audioObjectId: "seg_missing", estimated: false });
    readObject.mockRejectedValue(new Error("FILE_NOT_FOUND"));
    getBlob.mockResolvedValue(null);

    const res = await GET(req());
    expect(res.status).toBe(404);
  });

  it("returns 404 when there is no audioObjectId and no audioUrl to fall back to", async () => {
    getSegment.mockResolvedValue({ qIndex: 0, text: "Hello.", startSec: 0, endSec: 5, audioUrl: null, audioObjectId: "obj-gone", estimated: true });
    readObject.mockRejectedValue(new Error("FILE_NOT_FOUND"));

    const res = await GET(req());
    expect(res.status).toBe(404);
    expect(getBlob).not.toHaveBeenCalled();
  });

  it("returns 401 without a session and 403 for a bad token / wrong viewer", async () => {
    getSession.mockResolvedValueOnce(null);
    expect((await GET(req())).status).toBe(401);

    getSession.mockResolvedValue({ user: { userId: VIEWER } });
    verifyToken.mockReturnValueOnce(false);
    expect((await GET(req())).status).toBe(403);
  });

  it("keeps the anti-download headers on every audio response", async () => {
    getSegment.mockResolvedValue({ qIndex: 0, text: "Hello.", startSec: 0, endSec: 5, audioUrl: AUDIO_URL, audioObjectId: "seg_x", estimated: false });
    readObject.mockRejectedValue(new Error("FILE_NOT_FOUND"));
    getBlob.mockResolvedValue(blobResult(MP3));

    const res = await GET(req());
    expect(res.headers.get("content-disposition")).toBe("inline");
    expect(res.headers.get("x-content-type-options")).toBe("nosniff");
    expect(res.headers.get("accept-ranges")).toBe("bytes");
    expect(res.headers.get("cache-control")).toBe("private, no-store");
  });
});

describe("question speech text (audio reads the questions)", () => {
  const QUESTION: ListeningQuestion = {
    qIndex: 0,
    question: "What is the woman's full name?",
    options: ["Maya Chan", "Maya Chen", "Maria Chen", "Maya Cheng"],
  };

  it("reads the stem plus lettered options", () => {
    const text = getQuestionSpeechText(QUESTION, 1);
    expect(text).toBe(
      "Question 1. What is the woman's full name? Option A: Maya Chan. Option B: Maya Chen. Option C: Maria Chen. Option D: Maya Cheng.",
    );
  });

  it("reads just the stem when there are no options", () => {
    expect(getQuestionSpeechText({ qIndex: 2, question: "Why did she call?", options: [] }, 3)).toBe("Question 3. Why did she call?");
  });

  it("builds a question-audio segment with browser-TTS shape (audioUrl null for a future Kokoro render)", () => {
    const segment = buildQuestionAudioSegment(QUESTION, 1);
    expect(segment).toEqual({
      kind: "question",
      qIndex: 0,
      speechText: "Question 1. What is the woman's full name? Option A: Maya Chan. Option B: Maya Chen. Option C: Maria Chen. Option D: Maya Cheng.",
      estimatedSec: expect.any(Number),
      audioUrl: null,
    });
    expect(segment.estimatedSec).toBeGreaterThan(0);
  });
});
