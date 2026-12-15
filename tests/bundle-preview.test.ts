import { readFileSync } from "node:fs";
import { describe, expect, it } from "vitest";
import { SHOP_BUNDLES } from "@/lib/shop-bundles";

const read = (p: string) => readFileSync(new URL(`../${p}`, import.meta.url), "utf8");

describe("bundle premium combined preview (Wei 2026-12-15)", () => {
  it("every bundle has a premium stage theme", () => {
    const page = read("src/app/(app)/shop/page.tsx");
    for (const bundle of SHOP_BUNDLES) {
      expect(page).toContain(`"${bundle.code}": { stage:`);
      // 每包都必須同時有框＋稱號＋名稱樣式可預覽
      expect(bundle.items.map((i) => i.kind)).toEqual(["frame", "title", "name_style"]);
    }
  });

  it("preview shows own avatar + bundle frame + name style + title together", () => {
    const page = read("src/app/(app)/shop/page.tsx");
    expect(page).toContain('bundle.items.find((i) => i.kind === "frame")');
    expect(page).toContain('bundle.items.find((i) => i.kind === "title")');
    expect(page).toContain('bundle.items.find((i) => i.kind === "name_style")');
    expect(page).toContain("<AvatarFrame frameCode={frameItem?.code} size={112}>");
    expect(page).toContain("avatarSeed={effectiveAvatarSeed}");
    expect(page).toContain("nameStyleCode={styleItem?.code}");
    expect(page).toContain("<TitleBadge titleCode={titleItem?.code}");
    expect(page).toContain("用你的頭像與名字預覽・框不會蓋住頭像");
  });

  it("frame never covers the avatar (72% inner + masked centre)", () => {
    const frame = read("src/components/AvatarFrame.tsx");
    expect(frame).toContain('transform: "scale(0.72)"');
    expect(frame).toContain('<circle cx="60" cy="60" r="44" fill="#000000" />');
  });

  it("sheen respects reduced motion", () => {
    const css = read("src/app/globals.css");
    expect(css).toContain(".bundle-stage-sheen");
    expect(css).toContain("@media (prefers-reduced-motion: reduce) {\n  .bundle-stage-sheen { animation: none; opacity: 0; }");
  });
});
