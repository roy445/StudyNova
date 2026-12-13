import { readFileSync } from "node:fs";
import { describe, expect, it } from "vitest";

const root = process.cwd();

// Minimal PNG reader: magic + IHDR width/height/color type (no decode).
function pngInfo(rel: string) {
  const buf = readFileSync(`${root}/${rel}`);
  expect(buf.subarray(0, 8)).toEqual(Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]));
  expect(buf.toString("ascii", 12, 16)).toBe("IHDR");
  return {
    width: buf.readUInt32BE(16),
    height: buf.readUInt32BE(20),
    bitDepth: buf[24],
    colorType: buf[25], // 2 = RGB, 6 = RGBA
  };
}

describe("logo swap (Wei 2026-12-13 17:58: v6 選項 4 SN 字標組合）", () => {
  it("new SN brand assets exist with the right sizes", () => {
    expect(pngInfo("public/brand/studynova-logo-sn-mark.png")).toMatchObject({ width: 592, height: 592, colorType: 6 });
    expect(pngInfo("public/brand/studynova-logo-sn-horizontal.png")).toMatchObject({ width: 2092, height: 600, colorType: 6 });
    expect(pngInfo("public/brand/studynova-logo-sn-sidebar.png")).toMatchObject({ width: 2092, height: 600, colorType: 6 });
    expect(pngInfo("public/brand/studynova-og.png")).toMatchObject({ width: 1200, height: 630, colorType: 2 });
  });

  it("app icons exist with the right sizes; maskable + apple touch are opaque RGB", () => {
    expect(pngInfo("public/icon-192.png")).toMatchObject({ width: 192, height: 192 });
    expect(pngInfo("public/icon-512.png")).toMatchObject({ width: 512, height: 512 });
    expect(pngInfo("public/icon.png")).toMatchObject({ width: 1024, height: 1024 });
    expect(pngInfo("public/icon-512-maskable.png")).toMatchObject({ width: 512, height: 512, colorType: 2 });
    expect(pngInfo("public/apple-touch-icon.png")).toMatchObject({ width: 180, height: 180, colorType: 2 });
    const ico = readFileSync(`${root}/public/favicon.ico`);
    expect(ico.subarray(0, 4)).toEqual(Buffer.from([0x00, 0x00, 0x01, 0x00]));
    expect(ico.length).toBeGreaterThan(0);
  });

  it("the SN brand assets are transparent (RGBA) so they blend with the site background", () => {
    expect(pngInfo("public/brand/studynova-logo-sn-mark.png").colorType).toBe(6);
    expect(pngInfo("public/brand/studynova-logo-sn-horizontal.png").colorType).toBe(6);
    expect(pngInfo("public/brand/studynova-logo-sn-sidebar.png").colorType).toBe(6);
  });

  it("brand.tsx no longer references the old logo files", () => {
    const brand = readFileSync(`${root}/src/components/brand.tsx`, "utf8");
    expect(brand).not.toContain("studynova-logo-square.png");
    expect(brand).not.toContain("studynova-logo-horizontal.webp");
    expect(brand).not.toContain("studynova-logo-sidebar.webp");
  });
});
