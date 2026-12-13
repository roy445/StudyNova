import { readFileSync, readdirSync } from "node:fs";
import { describe, expect, it } from "vitest";

const read = (p: string) => readFileSync(p, "utf8");

/** Wei 2026-12-11 21:33: the top-left sidebar LOGO is still ugly — after
 *  background removal the dark-teal "Study" and teal mark are nearly
 *  invisible on the teal sidebar. The white rounded card (b2365c7) was only
 *  a stopgap and recreates the white box Wei disliked. Fix: a dedicated
 *  sidebar variant at /brand/studynova-logo-sn-sidebar.png (Wei 2026-12-13
 *  17:58 選定的 SN 字標組合的反白版：白色方塊＋青綠 SN＋白色 StudyNova，
 *  透明底），no card. The default (light-background) variant is
 *  /brand/studynova-logo-sn-horizontal.png. */
describe("sidebar LOGO: teal-background variant, no white card", () => {
  it("the desktop sidebar uses the sidebar variant, with no white card", () => {
    const source = read("src/components/AppShell.tsx");
    const aside = source.slice(source.indexOf("{/* Desktop sidebar */}"));
    expect(aside).toContain('<Wordmark size={42} variant="sidebar" />');
    const link = aside.slice(0, aside.indexOf('<Wordmark size={42} variant="sidebar" />'));
    expect(link).not.toContain("bg-white");
    expect(link).not.toContain("rounded-2xl");
    expect(link).not.toContain("shadow-[0_3px_0_#1e293b]");
  });

  it("Wordmark maps the sidebar variant to the sidebar file, default to the normal file", () => {
    const brand = read("src/components/brand.tsx");
    expect(brand).toContain('variant === "sidebar" ? "/brand/studynova-logo-sn-sidebar.png" : "/brand/studynova-logo-sn-horizontal.png"');
    expect(brand).toContain('variant?: "default" | "sidebar"');
  });

  it("Wordmark still scales to its container instead of a fixed vw cap", () => {
    // At size 42 the sidebar render wants ~279px wide (3.487:1 at the 80px
    // max-h-20 cap) in a 232px content column, so max-w-full is the cap
    // that keeps it inside; the old min(78vw,360px) cap would not
    // constrain it at desktop widths.
    const brand = read("src/components/brand.tsx");
    expect(brand).toContain("max-w-full");
    expect(brand).not.toContain("max-w-[min(78vw,360px)]");
  });

  it("the white-text logo file is not referenced anywhere (backup only)", () => {
    // 只查「/brand/…」路徑形式的引用（真正的圖片 src），不查單純在註解裡
    // 提到檔名的文字（brand.tsx 的註解會說明它是備份、不要接）。
    const walk = (dir: string): string[] =>
      readdirSync(dir, { withFileTypes: true }).flatMap((e) =>
        e.isDirectory() ? walk(`${dir}/${e.name}`) : [`${dir}/${e.name}`],
      );
    const hits = walk("src")
      .filter((f) => /\.(ts|tsx)$/.test(f))
      .filter((f) => read(f).includes('"/brand/studynova-logo-horizontal-white'));
    expect(hits).toEqual([]);
    expect(read("src/components/AppShell.tsx")).not.toContain(
      '"/brand/studynova-logo-horizontal-white',
    );
    expect(read("src/components/brand.tsx")).not.toContain(
      '"/brand/studynova-logo-horizontal-white',
    );
  });

  it("every other Wordmark call site stays on the default variant (white/light backgrounds)", () => {
    const walk = (dir: string): string[] =>
      readdirSync(dir, { withFileTypes: true }).flatMap((e) =>
        e.isDirectory() ? walk(`${dir}/${e.name}`) : [`${dir}/${e.name}`],
      );
    const hits = walk("src")
      .filter((f) => /\.(ts|tsx)$/.test(f))
      .filter((f) => f !== "src/components/brand.tsx")
      .filter((f) => read(f).includes('variant="sidebar"'));
    expect(hits).toEqual(["src/components/AppShell.tsx"]);
  });

  it("the mobile top bar still uses the square mark on its white header (no sidebar variant there)", () => {
    const source = read("src/components/AppShell.tsx");
    const header = source.slice(source.indexOf("{/* Header */}"));
    expect(header).toContain("bg-white");
    expect(header).toContain("<LogoMark size={62} />");
    expect(header).not.toContain('variant="sidebar"');
  });
});
