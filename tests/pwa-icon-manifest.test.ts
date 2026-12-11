import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

describe("PWA install icon (Wei 2026-12-11): new logo + new brand colors", () => {
  it("manifest uses the new teal theme color and a white background", () => {
    const manifest = JSON.parse(read("public/manifest.webmanifest")) as {
      theme_color: string;
      background_color: string;
      start_url: string;
    };
    expect(manifest.theme_color).toBe("#0E9F8A");
    expect(manifest.background_color).toBe("#FFFFFF");
    expect(manifest.start_url).toBe("/dashboard");
  });

  it("manifest declares separate any + maskable icons (no more 'any maskable' on one file)", () => {
    const manifest = JSON.parse(read("public/manifest.webmanifest")) as {
      icons: Array<{ src: string; sizes: string; type: string; purpose: string }>;
    };
    const bySrc = new Map(manifest.icons.map((icon) => [icon.src, icon]));
    expect(bySrc.get("/icon-192.png")?.purpose).toBe("any");
    expect(bySrc.get("/icon-192.png")?.sizes).toBe("192x192");
    expect(bySrc.get("/icon-512.png")?.purpose).toBe("any");
    expect(bySrc.get("/icon-512.png")?.sizes).toBe("512x512");
    expect(bySrc.get("/icon-512-maskable.png")?.purpose).toBe("maskable");
    expect(bySrc.get("/icon-512-maskable.png")?.sizes).toBe("512x512");
    for (const icon of manifest.icons) expect(icon.type).toBe("image/png");
  });

  it("layout points the Apple touch icon at the white-background file (transparent would render black on iOS)", () => {
    const layout = read("src/app/layout.tsx");
    expect(layout).toContain('"/apple-touch-icon.png"');
    expect(layout).toContain('"180x180"');
    expect(layout).toContain('"/icon-192.png"');
    expect(layout).toContain('"/icon-512.png"');
    expect(layout).toContain('manifest: "/manifest.webmanifest"');
  });
});
