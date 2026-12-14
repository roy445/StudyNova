import { createElement } from "react";
import { renderToStaticMarkup } from "react-dom/server";
import { describe, expect, it } from "vitest";
import { CHEST_AVATAR_CODES, ChestAvatar, isChestAvatarCode } from "@/components/ChestAvatar";
import { UserAvatar } from "@/components/UserAvatar";
import { SHOP_FRAMES } from "@/lib/avatar-frames";
import { NAME_STYLE_COSMETICS, TITLE_COSMETICS } from "@/lib/cosmetics";
import { DEFAULT_ROBOT_VARIANTS } from "@/lib/default-robot";

/**
 * 寶箱專屬頭像專屬化（Wei 2026-12-14）：舊版是預設機器人 + 漸層 + emoji 徽章，
 * 和人人可用的預設頭像幾乎一樣。這裡鎖住：三款各有專屬造型、不渲染預設機器人、
 * 不在商店可購買目錄、動畫尊重 prefers-reduced-motion。
 */

const SIGNATURE_PARTS: Record<string, string[]> = {
  "chest-silver-novi": ["crescent-hood", "shield-face", "moon-earring", "silver-armor"],
  "chest-aurora-novi": ["aurora-ribbons", "aurora-halo", "ribbon-hair", "star-eyes"],
  "chest-legend-novi": ["gold-crown", "cape", "throne", "throne-gem", "amber-eyes"],
};

function renderChest(code: string): string {
  return renderToStaticMarkup(createElement(ChestAvatar, { code, size: 92 }));
}

describe("chest exclusive avatars", () => {
  it("renders three genuinely distinct designs, never the default robot", () => {
    const markups = CHEST_AVATAR_CODES.map((code) => renderChest(code));
    for (const [index, code] of CHEST_AVATAR_CODES.entries()) {
      const html = markups[index];
      expect(html).toContain(`data-chest-avatar="${code}"`);
      // 專屬造型的標誌性部件都在
      for (const part of SIGNATURE_PARTS[code]) {
        expect(html).toContain(`data-chest-part="${part}"`);
      }
      // 不是預設機器人換皮：沒有預設機器人標記，也沒有舊的 emoji 徽章
      expect(html).not.toContain("data-default-robot");
      for (const variant of DEFAULT_ROBOT_VARIANTS) expect(html).not.toContain(variant);
      expect(html).not.toContain("🌙");
      expect(html).not.toContain("🌌");
      expect(html).not.toContain("👑");
    }
    // 三款彼此的 SVG 內容完全不同（去掉隨機 gradient id 後比對）
    const normalized = markups.map((html) => html.replace(/chest-[a-z]+-[A-Za-z0-9]+/g, "chest-id"));
    expect(new Set(normalized).size).toBe(3);
  });

  it("keeps subtle animation but respects prefers-reduced-motion", () => {
    for (const code of CHEST_AVATAR_CODES) {
      const html = renderChest(code);
      expect(html).toContain("@keyframes ca-bob");
      expect(html).toContain("@media (prefers-reduced-motion: reduce)");
      expect(html).toContain("animation:none");
    }
  });

  it("rejects unknown codes so UserAvatar falls back to upload/default", () => {
    expect(isChestAvatarCode("chest-silver-novi")).toBe(true);
    expect(isChestAvatarCode("chest-gold-novi")).toBe(false);
    expect(isChestAvatarCode("mint-star")).toBe(false);
    expect(isChestAvatarCode(null)).toBe(false);
    expect(isChestAvatarCode(undefined)).toBe(false);
    expect(renderChest("not-a-chest-avatar")).toBe("");
  });

  it("is not in any purchasable shop catalog", () => {
    const purchasableCodes = new Set([
      ...SHOP_FRAMES.map((f) => f.code),
      ...TITLE_COSMETICS.map((t) => t.code),
      ...NAME_STYLE_COSMETICS.map((n) => n.code),
    ]);
    for (const code of CHEST_AVATAR_CODES) {
      expect(purchasableCodes.has(code)).toBe(false);
    }
  });

  it("UserAvatar shows the exclusive design when equipped, default robot otherwise", () => {
    for (const code of CHEST_AVATAR_CODES) {
      const html = renderToStaticMarkup(
        createElement(UserAvatar, { displayName: "測試", chestAvatarCode: code, size: 92 }),
      );
      expect(html).toContain(`data-chest-avatar="${code}"`);
      expect(html).not.toContain("data-default-robot");
    }
    const fallback = renderToStaticMarkup(
      createElement(UserAvatar, { displayName: "測試", chestAvatarCode: "unknown-code", size: 92 }),
    );
    expect(fallback).toContain("data-default-robot");
    expect(fallback).not.toContain("data-chest-avatar");
  });
});
