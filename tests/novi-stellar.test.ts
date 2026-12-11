import { describe, expect, it } from "vitest";
import { existsSync, readdirSync, readFileSync, statSync } from "node:fs";
import { join } from "node:path";

const root = process.cwd();
const src = (rel: string) => readFileSync(join(root, "src", rel), "utf8");

/** Walk src/ and return every .ts/.tsx file (excluding tests). */
function allSourceFiles(dir: string): string[] {
  const out: string[] = [];
  for (const name of readdirSync(dir)) {
    const p = join(dir, name);
    if (statSync(p).isDirectory()) out.push(...allSourceFiles(p));
    else if (/\.(ts|tsx)$/.test(name)) out.push(p);
  }
  return out;
}

describe("Novi is the style-A robot everywhere — one avatar, no classic look", () => {
  it("brand.tsx has no theme override and no classic rendering", () => {
    const s = src("components/brand.tsx");
    // The festive forcing is gone: no dataset flag is read, no classic branch exists.
    expect(s).not.toContain("christmasNovi");
    expect(s).not.toContain("festive");
    expect(s).not.toContain("classic");
    expect(s).not.toContain("NoviStyleToggle");
    expect(s).not.toContain("useNoviStyle");
    expect(s).not.toContain("studynova-novi-style");
    expect(s).not.toContain("localStorage");
    // No robot SVG is drawn anywhere in the file.
    expect(s).not.toContain("<svg");
    // The only assistant image is the Novi avatar (one <Image> usage;
    // a comment may also name the path).
    expect(s).toContain("/brand/novi-stellar-avatar.png");
    expect(s.match(/src="\/brand\/novi-stellar-avatar\.png"/g)?.length).toBe(1);
  });

  it("the avatar keeps state feedback without a face: a coloured state dot", () => {
    const s = src("components/brand.tsx");
    expect(s).toContain("STATE_COLOR[state]");
    expect(s).toContain("STATE_LABEL[state]");
    // Thinking / analyzing / speaking pulse.
    expect(s).toContain("PULSING_STATES");
    expect(s).toContain("anim-pulse");
  });

  it("a stored 'classic' preference cannot bring the old look back", () => {
    // Nothing reads the preference key any more, so any stored value (including
    // "classic") is inert; the avatar below proves it renders the style-A robot regardless.
    const s = src("components/brand.tsx");
    expect(s).not.toContain("studynova-novi-style");
    expect(s).not.toContain("localStorage");
    // The profile page offers no style switch any more.
    const profile = src("app/(app)/profile/page.tsx");
    expect(profile).not.toContain("NoviStyleToggle");
    expect(profile).not.toContain("舊版");
    expect(profile).not.toContain("Novi 外觀");
  });

  it("there is no theme system left to carry a Novi override (deleted 2026-12-11)", () => {
    // ThemeLayer, the festival resolver and the admin themes page are gone;
    // no theme code path can override the robot avatar any more.
    expect(existsSync(join(root, "src", "components", "ThemeLayer.tsx"))).toBe(false);
    expect(existsSync(join(root, "src", "server", "festival.ts"))).toBe(false);
    expect(existsSync(join(root, "src", "app", "admin", "themes", "page.tsx"))).toBe(false);
  });

  it("no dead classic-only Novi CSS remains, and the snowfall went with the themes", () => {
    const css = src("app/globals.css");
    expect(css).not.toContain("novi-festive");
    expect(css).not.toContain("christmas-novi-sparkle");
    // The theme system (and its snowfall) was deleted 2026-12-11, so none
    // of the Christmas CSS may remain — it used to break the account menu.
    for (const needle of [".christmas-snowfall", ".christmas-snowflake", "snowflake-fall", "snowflake-sway", "snowflake-spin", "data-festival"]) {
      expect(css).not.toContain(needle);
    }
  });

  it("the stickers are the style-A robot, not the classic look", () => {
    const s = src("components/NoviStickers.tsx");
    expect(s).toContain("/brand/novi-stellar-avatar.png");
    expect(s).not.toContain("天線");
    expect(s).not.toContain("機身");
    expect(s).not.toContain("臉部面板");
    // The expression accessories survived the restyle (same events, new face).
    expect(s).toContain("嗨");
    expect(s).toContain("Sparkle");
    expect(s).toContain("M96 10a9 9 0 1 0 3 17");
  });

  it("no NoviAvatar call site passes classic-only or dead props", () => {
    const files = allSourceFiles(join(root, "src"));
    for (const file of files) {
      const flat = readFileSync(file, "utf8").replace(/\s+/g, " ");
      const usages = flat.match(/<NoviAvatar[^>]*>/g) ?? [];
      for (const usage of usages) {
        expect(usage).not.toMatch(/\b(skin|core|effect|level|variant)=/);
      }
    }
    // And no call site asks for the classic variant anywhere.
    for (const file of files) {
      expect(readFileSync(file, "utf8")).not.toContain('variant="classic"');
    }
  });

  it("the AI page no longer promises a style switch in profile", () => {
    const s = src("app/(app)/ai/page.tsx");
    expect(s).not.toContain("可在個人中心調整");
    expect(s).toContain("新版小機器人外觀");
  });
});
