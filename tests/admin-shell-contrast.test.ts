import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { join } from "node:path";

const repoRoot = process.cwd();
const source = readFileSync(join(repoRoot, "src", "app", "admin", "admin-shell.tsx"), "utf8");

// WCAG relative luminance / contrast ratio (same math as the audit that found
// this bug: Wei 2026-12-11 21:46 reported the mobile admin drawer text as
// invisible — inactive nav items were `text-white/85` inside white group
// cards, i.e. white on white, 1.00:1).
function luminance(hex: string): number {
  const c = hex.replace("#", "");
  const channels = [0, 2, 4].map((i) => parseInt(c.slice(i, i + 2), 16) / 255);
  const f = (v: number) => (v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4));
  return 0.2126 * f(channels[0]) + 0.7152 * f(channels[1]) + 0.0722 * f(channels[2]);
}

function contrast(fg: string, bg: string): number {
  const l1 = luminance(fg);
  const l2 = luminance(bg);
  return (Math.max(l1, l2) + 0.05) / (Math.min(l1, l2) + 0.05);
}

const TEAL = "#0e9f8a";
const WHITE_CARD = "#ffffff";
const MINT = "#D9F2EE";
const MINT_HOVER = "#EAF7F5";

describe("admin sidebar contrast (Wei 2026-12-11: drawer text was invisible)", () => {
  it("renders one aside for both mobile drawer and desktop sidebar", () => {
    const asides = [...source.matchAll(/<aside className=\{`[^`]*`\}>/g)];
    expect(asides).toHaveLength(1);
    expect(asides[0][0]).toContain("bg-[#0e9f8a]");
    expect(asides[0][0]).toContain("-translate-x-full");
    expect(asides[0][0]).toContain("lg:translate-x-0");
  });

  it("keeps nav groups as white cards on the teal sidebar", () => {
    expect(source).toContain('bg-white shadow-[0_3px_0_#1e293b]');
  });

  it("never puts white text on the white group cards (the 1.00:1 bug)", () => {
    const linkMatch = source.match(/admin-nav-item group flex[\s\S]*?active \? "([^"]+)" : "([^"]+)"/);
    expect(linkMatch, "nav item link should exist").not.toBeNull();
    const [, activeBranch, inactiveBranch] = linkMatch!;
    expect(activeBranch).not.toContain("text-white");
    expect(inactiveBranch).not.toContain("text-white");
    expect(inactiveBranch).toContain("text-[#1e293b]");
  });

  it("gives the active nav item a mint background so it stands out from the white card", () => {
    expect(source).toContain('bg-[#D9F2EE] font-semibold text-[#0B3D36]');
    expect(source).not.toContain('bg-white font-semibold text-[#0B7A6B]');
  });

  it("keeps section headers white on teal, never slate on teal", () => {
    for (const label of ["Navigation", "Display"]) {
      const line = source.split("\n").find((l) => l.includes(`>${label}<`));
      expect(line, `${label} header should exist`).toBeDefined();
      expect(line!).toContain("text-white");
      expect(line!).not.toContain("text-slate-400");
      expect(line!).not.toContain("admin-shell-muted");
      expect(line!).toContain("admin-shell-section-label");
    }
  });

  it("never uses admin-shell-muted on the teal background (high-contrast mode turns it dark)", () => {
    const mutedLines = source.split("\n").filter((l) => l.includes("admin-shell-muted") && !l.includes(".admin-contrast-high"));
    expect(mutedLines.length).toBeGreaterThan(0);
    for (const line of mutedLines) {
      // Every remaining muted element sits on a white card, where the
      // high-contrast #334155 override is safe.
      expect(line).toContain("text-slate-500");
    }
  });

  it("keeps the high-contrast override for teal-background labels white", () => {
    expect(source).toContain(".admin-contrast-high .admin-shell-section-label { color: #ffffff; }");
  });

  it("meets WCAG AA (4.5:1) for every text pair on the white cards", () => {
    const pairs: Array<[string, string, string]> = [
      ["inactive item label", "#1e293b", WHITE_CARD],
      ["inactive item hover text", "#0B3D36", MINT_HOVER],
      ["active item text", "#0B3D36", MINT],
      ["active item icon", "#0B3D36", MINT],
      ["inactive item icon", "#64748b", WHITE_CARD],
      ["item description", "#64748b", WHITE_CARD],
      ["inactive group label", "#334155", WHITE_CARD],
      ["active group label", "#0B3D36", MINT],
      ["group description", "#64748b", WHITE_CARD],
      ["high-contrast description", "#334155", WHITE_CARD],
    ];
    for (const [name, fg, bg] of pairs) {
      expect(contrast(fg, bg), `${name}: ${fg} on ${bg}`).toBeGreaterThanOrEqual(4.5);
    }
  });

  it("keeps every text pair on teal at or above 3:1 (pure white on #0e9f8a caps at 3.31:1)", () => {
    expect(contrast("#ffffff", TEAL)).toBeGreaterThanOrEqual(3.0);
    const pairs: Array<[string, string, string]> = [
      ["section header", "#ffffff", TEAL],
      ["close button", "#ffffff", TEAL],
      ["header eyebrow", "#ffffff", TEAL],
      ["header title", "#ffffff", TEAL],
    ];
    for (const [name, fg, bg] of pairs) {
      expect(contrast(fg, bg), `${name}: ${fg} on ${bg}`).toBeGreaterThanOrEqual(3.0);
    }
  });

  it("documents the old bug as impossible: no white-on-white pair remains", () => {
    expect(contrast("#ffffff", WHITE_CARD)).toBeLessThan(1.1);
    expect(source).not.toMatch(/text-white\/85 hover:bg-white\/15/);
  });
});
