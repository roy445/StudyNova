import { describe, expect, it } from "vitest";
import { readFileSync, readdirSync, statSync } from "node:fs";
import { resolve, join } from "node:path";

const root = process.cwd();

/**
 * Wei 2026-12-15: 記憶卡右下 Novi 圖不見，只剩白色 ring。
 * 根因：手寫 /_next/image?url=...&w=160，但 next.config images 的
 * imageSizes/deviceSizes 沒有 160，Next optimizer 直接回 400，
 * 圖載不到（圖檔 public/brand/novi-stellar-avatar.png 本身完好，
 * 其他走 next/image 元件的 Novi 頭像都正常）。
 * 這支測試掃全站手寫 optimizer URL，w 必須在允許清單內。
 */
function allowedWidths(): Set<number> {
  const config = readFileSync(resolve(root, "next.config.ts"), "utf8");
  const widths = new Set<number>();
  for (const key of ["deviceSizes", "imageSizes"]) {
    const match = config.match(new RegExp(`${key}:\\s*\\[([^\\]]+)\\]`));
    expect(match, `next.config.ts 缺少 ${key}`).toBeTruthy();
    for (const n of match![1].matchAll(/\d+/g)) widths.add(Number(n[0]));
  }
  return widths;
}

function sourceFiles(dir: string): string[] {
  return readdirSync(dir).flatMap((name) => {
    const path = join(dir, name);
    if (statSync(path).isDirectory()) return sourceFiles(path);
    return /\.(tsx?|css)$/.test(name) ? [path] : [];
  });
}

describe("hand-written /_next/image widths are optimizer-allowed", () => {
  it("every w= in src is in deviceSizes/imageSizes", () => {
    const allowed = allowedWidths();
    const offenders: string[] = [];
    for (const file of sourceFiles(resolve(root, "src"))) {
      const text = readFileSync(file, "utf8");
      for (const match of text.matchAll(/_next\/image\?[^"'`\s]*?[?&]w=(\d+)/g)) {
        if (!allowed.has(Number(match[1]))) {
          offenders.push(`${file.replace(root + "/", "")}: w=${match[1]}`);
        }
      }
    }
    expect(offenders).toEqual([]);
  });

  it("memory-card Novi peek uses an allowed width and the real asset", () => {
    for (const rel of [
      "src/components/ExamVocabularyFlashcard.tsx",
      "src/components/MemoryCard.tsx",
    ]) {
      const text = readFileSync(resolve(root, rel), "utf8");
      expect(text).toContain("novi-stellar-avatar.png&w=256");
      expect(text).not.toContain("novi-stellar-avatar.png&w=160");
    }
    const asset = readFileSync(
      resolve(root, "public/brand/novi-stellar-avatar.png"),
    );
    // PNG magic bytes — asset itself exists and is a real PNG.
    expect([...asset.subarray(0, 4)]).toEqual([0x89, 0x50, 0x4e, 0x47]);
  });
});
