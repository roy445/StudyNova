import { readFileSync, readdirSync } from "node:fs";
import { describe, expect, it } from "vitest";

const read = (p: string) => readFileSync(p, "utf8");

/** Wei 2026-12-11 21:03: the horizontal LOGO ("Study" in dark green) is unreadable
 *  on the green sidebar. Fix: a white rounded card behind it — NOT the
 *  not-yet-uploaded white-text file (brand/studynova-logo-horizontal-white.webp),
 *  which must stay unwired so nothing 404s before it is uploaded. */
describe("sidebar LOGO: white rounded card on the green sidebar", () => {
  it("the desktop sidebar wraps the Wordmark in a white rounded card", () => {
    const source = read("src/components/AppShell.tsx");
    const aside = source.slice(source.indexOf("{/* Desktop sidebar */}"));
    const link = aside.slice(0, aside.indexOf("<Wordmark size={42} />"));
    expect(link).toContain("bg-white");
    expect(link).toContain("rounded-2xl");
    expect(link).toContain("overflow-hidden");
    expect(link).toContain("shadow-[0_3px_0_#1e293b]");
  });

  it("Wordmark scales to its container instead of a fixed vw cap", () => {
    const brand = read("src/components/brand.tsx");
    expect(brand).toContain("max-w-full");
    expect(brand).not.toContain("max-w-[min(78vw,360px)]");
  });

  it("the white-text logo file is not referenced anywhere (backup only)", () => {
    const walk = (dir: string): string[] =>
      readdirSync(dir, { withFileTypes: true }).flatMap((e) =>
        e.isDirectory() ? walk(`${dir}/${e.name}`) : [`${dir}/${e.name}`],
      );
    const hits = walk("src")
      .filter((f) => /\.(ts|tsx)$/.test(f))
      .filter((f) => read(f).includes("studynova-logo-horizontal-white"));
    expect(hits).toEqual([]);
    expect(read("src/components/AppShell.tsx")).not.toContain(
      "studynova-logo-horizontal-white",
    );
    expect(read("src/components/brand.tsx")).not.toContain(
      "studynova-logo-horizontal-white",
    );
  });
});
