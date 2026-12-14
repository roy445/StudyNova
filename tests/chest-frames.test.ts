import { createElement } from "react";
import { renderToStaticMarkup } from "react-dom/server";
import { describe, expect, it } from "vitest";
import { AvatarFrame } from "@/components/AvatarFrame";
import { CHEST_FRAMES, EXCLUSIVE_FRAMES, SHOP_FRAMES, isPurchasableFrame } from "@/lib/avatar-frames";

/**
 * 寶箱專屬框（Wei 2026-12-14 21:25「頭像框沒做啊」）：
 * 六款造型／動畫各自獨立，不可再與商店框、排行榜框共用裝飾或 motion。
 */
const EXPECTED: Record<string, { threshold: number; parts: string[] }> = {
  "chest-mint-sprout": { threshold: 500, parts: ["leaf-wreath", "star-sprout"] },
  "chest-silver-bookmark": { threshold: 1000, parts: ["crescent-moon", "bookmark-ribbon", "book-pages"] },
  "chest-sakura-crown": { threshold: 2500, parts: ["sakura-tiara", "falling-petals", "crown-band"] },
  "chest-aurora-crown": { threshold: 5000, parts: ["aurora-ribbons", "crystal-crown"] },
  "chest-galaxy-throne": { threshold: 10000, parts: ["galaxy-orbit", "throne-arch", "nebula"] },
  "chest-legend-throne": { threshold: 20000, parts: ["wing-left", "wing-right", "throne-gem", "crimson-banner"] },
};

function renderFrame(code: string): string {
  return renderToStaticMarkup(createElement(AvatarFrame, { frameCode: code, size: 92 }, createElement("span", null, "頭像")));
}

describe("chest exclusive avatar frames", () => {
  it("has six tiers with escalating thresholds, all animated and not purchasable", () => {
    expect(CHEST_FRAMES).toHaveLength(6);
    expect(CHEST_FRAMES.map((f) => f.chestThreshold)).toEqual([500, 1000, 2500, 5000, 10000, 20000]);
    for (const frame of CHEST_FRAMES) {
      expect(frame.source).toBe("chest");
      expect(frame.kind).toBe("animated");
      expect(frame.priceNova).toBe(0);
      expect(isPurchasableFrame(frame)).toBe(false);
      expect(frame.chestThreshold).toBe(EXPECTED[frame.code].threshold);
      expect(frame.description).toContain(frame.chestThreshold!.toLocaleString("en-US"));
    }
    // 高階動畫強度不低於低階
    const tiers = CHEST_FRAMES.map((f) => f.animationTier);
    expect([...tiers].sort((a, b) => a - b)).toEqual(tiers);
  });

  it("motions are unique and never shared with shop or leaderboard frames", () => {
    const chestMotions = CHEST_FRAMES.map((f) => f.motion);
    expect(new Set(chestMotions).size).toBe(6);
    const otherMotions = new Set([...SHOP_FRAMES, ...EXCLUSIVE_FRAMES].map((f) => f.motion));
    for (const motion of chestMotions) expect(otherMotions.has(motion)).toBe(false);
  });

  it("each chest frame renders its own distinct parts", () => {
    const markups: string[] = [];
    for (const frame of CHEST_FRAMES) {
      const html = renderFrame(frame.code);
      expect(html).toContain(`data-chest-frame="${frame.code}"`);
      expect(html).toContain(`data-chest-motion="${frame.motion}"`);
      for (const part of EXPECTED[frame.code].parts) {
        expect(html).toContain(`data-chest-part="${part}"`);
      }
      markups.push(html.replace(/avatar-frame-[a-z0-9-]+/g, "frame-id"));
    }
    expect(new Set(markups).size).toBe(6);
  });

  it("chest frames no longer render the old shop/leaderboard twin decorations", () => {
    const twins: Record<string, string> = {
      "chest-mint-sprout": "mint-ring",
      "chest-silver-bookmark": "champion-silver",
      "chest-sakura-crown": "sakura-ring",
      "chest-aurora-crown": "aurora-crown-sticker",
      "chest-galaxy-throne": "galaxy-party-sticker",
      "chest-legend-throne": "champion-gold",
    };
    for (const [chest, twin] of Object.entries(twins)) {
      const chestHtml = renderFrame(chest);
      const twinHtml = renderFrame(twin);
      expect(twinHtml).not.toContain("data-chest-frame");
      // 去掉 code/漸層 id 後，兩者標記不得相同（舊版是同一份裝飾）
      const normalize = (html: string) =>
        html.replace(/[a-z]+(?:-[a-z0-9]+)+/g, "code").replace(/\d+(\.\d+)?/g, "n");
      expect(normalize(chestHtml)).not.toBe(normalize(twinHtml));
    }
  });
});
