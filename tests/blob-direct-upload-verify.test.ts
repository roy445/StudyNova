import { describe, expect, it, vi, beforeEach, afterEach } from "vitest";

// storage.ts 會 import @/db（連線池）與 @vercel/blob；這裡只測驗證邏輯，
// 不連真實資料庫也不碰真的 Blob，所以把這兩個來源 mock 掉。
const { insertedRows, deletedBlobPaths } = vi.hoisted(() => ({
  insertedRows: [] as Array<Record<string, unknown>>,
  deletedBlobPaths: [] as string[],
}));

vi.mock("@vercel/blob", () => ({
  del: vi.fn(async (pathname: string) => {
    deletedBlobPaths.push(pathname);
  }),
  get: vi.fn(),
  head: vi.fn(),
}));
vi.mock("@/db", () => ({
  db: {
    insert: () => ({
      values: (row: Record<string, unknown>) => ({
        returning: async () => {
          insertedRows.push(row);
          return [{ id: "obj-1", storageKey: row.storageKey, mimeType: row.mimeType, sizeBytes: row.sizeBytes }];
        },
      }),
    }),
  },
}));
vi.mock("@/db/schema", () => ({ storageObjects: {} }));

import { del, head } from "@vercel/blob";
import { assertRealFileType, normalizeMime } from "@/server/file-type-check";
import { registerBlobObject, verifyBlobFileType } from "@/server/storage";

/** 真實檔案的最小檔頭（已用 file-type@22.3.0 對照真實檔案驗證過會被辨識）。 */
const PNG = Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a, 0, 0, 0, 13, 0x49, 0x48, 0x44, 0x52, 0, 0, 0, 1, 0, 0, 0, 1, 8, 2, 0, 0, 0]);
const PDF = Buffer.from("%PDF-1.7\n%âãÏÓ\n");
const ZIP = Buffer.from([0x50, 0x4b, 0x03, 0x04, 20, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]);
const OLE = Buffer.from([0xd0, 0xcf, 0x11, 0xe0, 0xa1, 0xb1, 0x1a, 0xe1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]);
const HTML = Buffer.from("<!DOCTYPE html><html><head><title>x</title></head><body>hi</body></html>");
const TEXT = Buffer.from("hello world, this is plain text.");
const CSV = Buffer.from("name,score\nAlice,90\nBob,80\n");
/** 真實音訊 webm 的前 128 bytes（ffmpeg 產生，已驗證 file-type 辨識為 video/webm）。 */
const WEBM_AUDIO = Buffer.from(
  "1a45dfa39f4286810142f7810142f2810442f381084282847765626d42878104428581021853806701000000000026d3114d9b74ba4dbb8b53ab841549a96653ac81a14dbb8b53ab841654ae6b53ac81d84dbb8c53ab841254c36753ac8201424dbb8c53ab841c53bb6b53ac8226bdec01000000000000590000000000000000",
  "hex",
);

const PATHNAME = "ai-solution/test-abc.png";
const DOWNLOAD_URL = "https://blob.example/x?sig=test";

function mockHeadOk(contentType = "image/png", size = 1234) {
  vi.mocked(head).mockResolvedValue({
    url: "https://blob.example/x",
    downloadUrl: DOWNLOAD_URL,
    pathname: PATHNAME,
    size,
    uploadedAt: new Date(),
    contentType,
    contentDisposition: "",
    cacheControl: "",
    etag: "",
  });
}

function mockFetchBytes(bytes: Buffer, status = 206) {
  const fetchMock = vi.fn(async () => new Response(new Uint8Array(bytes), { status }));
  vi.stubGlobal("fetch", fetchMock);
  return fetchMock;
}

describe("file-type 容器對應（Blob 直傳用）", () => {
  it("ZIP 容器宣稱 xlsx／docx 視為同一種", async () => {
    expect(normalizeMime("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet")).toBe("application/zip");
    expect(normalizeMime("application/vnd.openxmlformats-officedocument.wordprocessingml.document")).toBe("application/zip");
    await expect(assertRealFileType(ZIP, "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet")).resolves.toBeUndefined();
    await expect(assertRealFileType(ZIP, "application/vnd.openxmlformats-officedocument.wordprocessingml.document")).resolves.toBeUndefined();
  });

  it("OLE2 複合文件宣稱 xls 視為同一種", async () => {
    expect(normalizeMime("application/vnd.ms-excel")).toBe("application/x-cfb");
    await expect(assertRealFileType(OLE, "application/vnd.ms-excel")).resolves.toBeUndefined();
  });

  it("CSV 是純文字，沒有檔頭也放行", async () => {
    await expect(assertRealFileType(CSV, "text/csv")).resolves.toBeUndefined();
    await expect(assertRealFileType(TEXT, "text/csv")).resolves.toBeUndefined();
  });

  it("HTML 假冒 xlsx 仍被擋下（SN-FILE-7009）", async () => {
    await expect(assertRealFileType(HTML, "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet")).rejects.toMatchObject({ code: "SN-FILE-7009" });
    await expect(assertRealFileType(HTML, "application/vnd.ms-excel")).rejects.toMatchObject({ code: "SN-FILE-7009" });
    await expect(assertRealFileType(HTML, "text/csv")).resolves.toBeUndefined();
  });

  it("音訊 webm 宣稱 audio/webm 通過（file-type 一律辨識為 video/webm）", async () => {
    expect(normalizeMime("audio/webm")).toBe("video/webm");
    await expect(assertRealFileType(WEBM_AUDIO, "audio/webm")).resolves.toBeUndefined();
    await expect(assertRealFileType(WEBM_AUDIO, "video/webm")).resolves.toBeUndefined();
  });
});

describe("verifyBlobFileType（直傳檔頭驗證）", () => {
  beforeEach(() => {
    vi.clearAllMocks();
    insertedRows.length = 0;
    deletedBlobPaths.length = 0;
    vi.unstubAllGlobals();
  });

  afterEach(() => {
    vi.unstubAllGlobals();
  });

  it("合法檔案通過，回傳 head 的 size 與 contentType", async () => {
    mockHeadOk("image/png", 1234);
    const fetchMock = mockFetchBytes(PNG, 206);
    await expect(verifyBlobFileType(PATHNAME, "image/png")).resolves.toEqual({ size: 1234, contentType: "image/png" });
    expect(fetchMock).toHaveBeenCalledWith(DOWNLOAD_URL, { headers: { Range: "bytes=0-8191" } });
  });

  it("假檔案被拒絕（SN-FILE-7009）", async () => {
    mockHeadOk("image/png", 1234);
    mockFetchBytes(HTML, 206);
    await expect(verifyBlobFileType(PATHNAME, "image/png")).rejects.toMatchObject({ code: "SN-FILE-7009" });
  });

  it("head() 第一次 404 就重試：Blob 剛上傳還沒出現時，驗證會等它而不是立刻失敗（2026-12-13 實測）", async () => {
    mockHeadOk("image/png", 1234);
    vi.mocked(head).mockRejectedValueOnce(new Error("The requested blob does not exist"));
    mockFetchBytes(PNG, 206);
    await expect(verifyBlobFileType(PATHNAME, "image/png")).resolves.toEqual({ size: 1234, contentType: "image/png" });
    expect(vi.mocked(head).mock.calls.length).toBeGreaterThan(1);
  });

  it("head() 一直 404 就 fail closed（SN-FILE-7006），不採信宣稱", async () => {
    vi.mocked(head).mockImplementation(async () => {
      throw new Error("The requested blob does not exist");
    });
    mockFetchBytes(PNG, 206);
    await expect(verifyBlobFileType(PATHNAME, "image/png")).rejects.toMatchObject({ code: "SN-FILE-7006" });
  }, 15000);

  it("下載失敗／非 200 也 fail closed（SN-FILE-7006）", async () => {
    mockHeadOk("image/png", 1234);
    vi.stubGlobal("fetch", vi.fn(async () => new Response("oops", { status: 404 })));
    await expect(verifyBlobFileType(PATHNAME, "image/png")).rejects.toMatchObject({ code: "SN-FILE-7006" });

    mockHeadOk("image/png", 1234);
    vi.stubGlobal("fetch", vi.fn(async () => {
      throw new Error("network down");
    }));
    await expect(verifyBlobFileType(PATHNAME, "image/png")).rejects.toMatchObject({ code: "SN-FILE-7006" });
  });

  it("Range 被忽略回 200 整檔時，只讀前 8KB 就取消串流", async () => {
    mockHeadOk("text/plain", 40000);
    let cancelled = false;
    const stream = new ReadableStream<Uint8Array>({
      start(controller) {
        for (let i = 0; i < 10; i++) controller.enqueue(new Uint8Array(4096).fill(65));
        controller.close();
      },
      cancel() {
        cancelled = true;
      },
    });
    vi.stubGlobal("fetch", vi.fn(async () => new Response(stream, { status: 200 })));
    await expect(verifyBlobFileType(PATHNAME, "text/plain")).resolves.toEqual({ size: 40000, contentType: "text/plain" });
    expect(cancelled).toBe(true);
  });

  it("純文字類型沒有檔頭也放行", async () => {
    mockHeadOk("text/plain", 100);
    mockFetchBytes(TEXT, 206);
    await expect(verifyBlobFileType(PATHNAME, "text/plain")).resolves.toEqual({ size: 100, contentType: "text/plain" });
  });
});

describe("registerBlobObject（直傳登記驗證）", () => {
  const OLD_TOKEN = process.env.BLOB_READ_WRITE_TOKEN;

  beforeEach(() => {
    vi.clearAllMocks();
    insertedRows.length = 0;
    deletedBlobPaths.length = 0;
    vi.unstubAllGlobals();
    process.env.BLOB_READ_WRITE_TOKEN = "test-token";
  });

  afterEach(() => {
    vi.unstubAllGlobals();
    if (OLD_TOKEN === undefined) delete process.env.BLOB_READ_WRITE_TOKEN;
    else process.env.BLOB_READ_WRITE_TOKEN = OLD_TOKEN;
  });

  it("假檔案登記被拒絕，Blob 被刪除、資料庫沒有登記", async () => {
    mockHeadOk("image/png", 1234);
    mockFetchBytes(HTML, 206);
    await expect(
      registerBlobObject({ userId: "u-1", pathname: PATHNAME, filename: "fake.png", mimeType: "image/png", sizeBytes: 1234 }),
    ).rejects.toMatchObject({ code: "SN-FILE-7009" });
    expect(deletedBlobPaths).toEqual([PATHNAME]);
    expect(insertedRows).toHaveLength(0);
  });

  it("合法檔案登記成功，Blob 不會被刪除", async () => {
    mockHeadOk("image/png", 1234);
    mockFetchBytes(PNG, 206);
    const row = await registerBlobObject({ userId: "u-1", pathname: PATHNAME, filename: "real.png", mimeType: "image/png", sizeBytes: 1234 });
    expect(row.id).toBe("obj-1");
    expect(deletedBlobPaths).toHaveLength(0);
    expect(insertedRows).toHaveLength(1);
    expect(insertedRows[0]).toMatchObject({ driver: "blob", storageKey: PATHNAME, mimeType: "image/png", sizeBytes: 1234 });
  });

  it("PDF 登記也驗真實類型（段考匯入路徑）", async () => {
    mockHeadOk("application/pdf", 9999);
    mockFetchBytes(PDF, 206);
    await expect(
      registerBlobObject({ userId: "admin-1", pathname: "exam-prep/a1/x.pdf", filename: "x.pdf", mimeType: "application/pdf", sizeBytes: 9999 }),
    ).resolves.toMatchObject({ id: "obj-1" });
    expect(insertedRows).toHaveLength(1);
  });

  it("head() 第一次 404 就重試：登記會等 Blob 出現，合法檔案登記成功、Blob 不會被刪除", async () => {
    mockHeadOk("image/png", 1234);
    vi.mocked(head).mockRejectedValueOnce(new Error("The requested blob does not exist"));
    mockFetchBytes(PNG, 206);
    const row = await registerBlobObject({ userId: "u-1", pathname: PATHNAME, filename: "real.png", mimeType: "image/png", sizeBytes: 1234 });
    expect(row.id).toBe("obj-1");
    expect(deletedBlobPaths).toHaveLength(0);
    expect(insertedRows).toHaveLength(1);
  });

  it("Blob 一直無法驗證就 fail closed：登記被拒、Blob 被刪除", async () => {
    vi.mocked(head).mockImplementation(async () => {
      throw new Error("The requested blob does not exist");
    });
    mockFetchBytes(PNG, 206);
    await expect(
      registerBlobObject({ userId: "u-1", pathname: PATHNAME, filename: "real.png", mimeType: "image/png", sizeBytes: 1234 }),
    ).rejects.toMatchObject({ code: "SN-FILE-7006" });
    expect(deletedBlobPaths).toEqual([PATHNAME]);
    expect(insertedRows).toHaveLength(0);
  }, 15000);

  it("未設定 BLOB_READ_WRITE_TOKEN 就拒絕登記", async () => {
    delete process.env.BLOB_READ_WRITE_TOKEN;
    await expect(
      registerBlobObject({ userId: "u-1", pathname: PATHNAME, filename: "real.png", mimeType: "image/png", sizeBytes: 1234 }),
    ).rejects.toMatchObject({ code: "SN-FILE-7007" });
    expect(insertedRows).toHaveLength(0);
  });
});
