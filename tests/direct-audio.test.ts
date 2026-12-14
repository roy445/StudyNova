import { describe, expect, it } from "vitest";
import { blobPathname, DIRECT_AUDIO_TTL_MS } from "../src/server/direct-audio";
describe("direct audio", () => {
  it("parses private blob pathname only", () => {
    expect(blobPathname("https://x.private.blob.vercel-storage.com/7-.mp3")).toBe("7-.mp3");
    expect(blobPathname("https://evil.example/7-.mp3")).toBeNull();
  });
  it("65 minute expiry covers 50 minute exam", () => expect(DIRECT_AUDIO_TTL_MS).toBe(65*60*1000));
});
