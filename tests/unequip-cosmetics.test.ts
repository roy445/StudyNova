import { readFileSync } from "node:fs";
import { describe, expect, it } from "vitest";

const read = (p: string) => readFileSync(new URL(`../${p}`, import.meta.url), "utf8");
const page = read("src/app/(app)/shop/page.tsx");
const routes = read("src/server/routes/avatar-shop-routes.ts");

describe("frame/title/style unequip (Wei 2026-12-15)", () => {
  it("equipped card button is clickable cancel, never disabled 已裝備", () => {
    expect(page).not.toContain("disabled>✓ 已裝備</Button>");
    expect(page).not.toContain("卸下");
    expect(page).toContain("✓ 已裝備・取消裝備");
  });

  it("three button states are distinct in colour and label", () => {
    // 未擁有＝金色購買（花 Nova）
    expect(page).toContain('variant="gold"');
    expect(page).toContain("購買・${frame.priceNova} Nova");
    // 已擁有＝薄荷綠裝備
    expect(page).toContain('variant="primary"');
    expect(page).toContain("已擁有・裝備");
    // 已裝備＝珊瑚色取消裝備
    expect(page).toContain('variant="coral"');
  });

  it("frame, title, style and chest avatar all unequip from their own card", () => {
    expect(page).toContain("const frameButton");
    expect(page).toContain('frameButton(frame)');
    expect(page).toContain('frameButton(frame, "開寶箱取得")');
    expect(page).toContain('frameButton(frame, "非賣品")');
    expect(page).toContain("unequipCosmetic(item.kind)");
    expect(page).toContain("/shop/chest-avatar/unequip");
  });

  it("my-avatar card offers cancel for frame, title and style together", () => {
    expect(page).toContain("取消裝備頭像框");
    expect(page).toContain("取消裝備稱號");
    expect(page).toContain("取消裝備名稱樣式");
  });

  it("backend unequip routes clear each equipped column", () => {
    expect(routes).toContain('path: "/shop/frames/unequip"');
    expect(routes).toContain("equippedFrameCode: null");
    expect(routes).toContain('path: "/shop/cosmetics/:kind/unequip"');
    expect(routes).toContain("equippedTitleCode: null");
    expect(routes).toContain("equippedNameStyleCode: null");
    expect(routes).toContain('path: "/shop/chest-avatar/unequip"');
    expect(routes).toContain("equippedChestAvatarCode: null");
  });
});
