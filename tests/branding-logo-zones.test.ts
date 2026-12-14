import { readFileSync, existsSync } from "node:fs";
import { describe, expect, it } from "vitest";

const read = (p: string) => readFileSync(p, "utf8");

/** Branding batch 2026-12-13: nav logo 渲染機制＋專區主題＋排行榜入口。
 *  注意：Wei 2026-12-13 17:58 選定了新 LOGO（v6 選項 4「SN 字標組合」），
 *  本批（logo swap）把 mark／橫式字標／側欄反白版都換成新的 SN 資產，
 *  所以這裡鎖的是「新資產＋正確機制」，不再是舊資產。OG 圖與 app icon
 *  也在本批換新（見 tests/logo-swap-sn.test.ts）。專區主題 mark 不變
 *  （Wei 還沒批准新的專區 mark）。 */
describe("branding batch: logo rendering mechanism (SN asset)", () => {
  it("Wordmark width/height attributes match the true 3.487:1 image ratio (2092x600)", () => {
    const brand = read("src/components/brand.tsx");
    expect(brand).toContain("width={Math.round(size * 7.4)}");
    expect(brand).toContain("height={Math.round(size * 7.4 / 3.487)}");
    expect(brand).not.toContain("size * 4.95");
    expect(brand).not.toContain("size * 7.4 / 3)}");
  });

  it("LogoMark uses the new SN square asset with no rounded-full disc or box shadow", () => {
    const brand = read("src/components/brand.tsx");
    expect(brand).toContain('src="/brand/studynova-logo-sn-mark.png"');
    expect(brand).not.toContain("studynova-logo.svg");
    expect(brand).not.toContain("studynova-logo-square.png");
    const mark = brand.slice(brand.indexOf("export function LogoMark"));
    expect(mark.slice(0, mark.indexOf("export function Wordmark"))).not.toContain("rounded-full");
    expect(mark).not.toContain("shadow-[0_2px_0_#e2e8f0]");
  });

  it("the SN logo swap finalized the OG image (no SVG was created)", () => {
    expect(existsSync("public/brand/studynova-logo.svg")).toBe(false);
    expect(existsSync("public/brand/studynova-og.png")).toBe(true);
  });

  it("leaderboard nav entry exists in buildStudentNav with an existing icon", () => {
    const shell = read("src/components/AppShell.tsx");
    expect(shell).toContain('{ href: "/leaderboard", label: "排行榜", icon: "crown" }');
    // "trophy" 不在 SymbolIcon 集合裡；crown 是現有 icon（見 Symbol.tsx）。
    expect(read("src/components/Symbol.tsx")).toContain('"crown"');
  });

  it("each visible zone page renders a ZoneHeader with its own theme", () => {
    const zones: Array<[string, string]> = [
      ["src/app/(app)/question-bank/page.tsx", 'zone="question-bank"'],
      ["src/app/(app)/exam-hubs/[id]/page.tsx", 'zone="exam-hub"'],
      ["src/app/(app)/ai/page.tsx", 'zone="ai"'],
    ];
    for (const [file, marker] of zones) {
      const source = read(file);
      expect(source).toContain("ZoneHeader");
      expect(source).toContain(marker);
    }
    // 單字總匯三明治 2026-12-14 改 B 三明治疊層式 hero，不再用 ZoneHeader，
    // 但 zone theme class 保留。
    const vocab = read("src/app/(app)/exam-vocabulary/page.tsx");
    expect(vocab).toContain("zone-theme-exam-vocabulary");
    expect(vocab).toContain("VOCABULARY SANDWICH");
  });

  it("zone theme variables exist in globals.css and hidden zones are not themed", () => {
    const css = read("src/app/globals.css");
    for (const zone of ["ai", "question-bank", "exam-hub", "exam-vocabulary", "exam-prep", "leaderboard"]) {
      expect(css).toContain(`.zone-theme-${zone}`);
    }
    expect(css).not.toContain(".zone-theme-ielts");
    expect(css).not.toContain(".zone-theme-toeic");
    expect(css).toContain(".zone-header");
    expect(css).toContain(".nav-mobile-logo img");
  });
});
