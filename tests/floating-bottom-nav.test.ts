import { readFileSync } from "node:fs";
import { describe, expect, it } from "vitest";

const read = (rel: string) => readFileSync(new URL(`../${rel}`, import.meta.url), "utf8");

describe("floating mobile bottom dock (Wei 2026-12-14)", () => {
  const shell = read("src/components/AppShell.tsx");
  const css = read("src/app/globals.css");

  it("is a detached floating pill, not a full-width bar", () => {
    expect(shell).toContain("floating-bottom-nav fixed inset-x-3");
    expect(shell).not.toContain("bottom-nav fixed inset-x-0 bottom-0");
    expect(css).toContain("nav.bottom-nav.floating-bottom-nav");
    expect(css).toContain("bottom: calc(12px + env(safe-area-inset-bottom, 0px))");
    expect(css).toContain("border-radius: 24px");
    expect(css).toContain("backdrop-filter: blur(18px)");
  });

  it("is visibly scrollable: peek width, fade, chevron, progress", () => {
    expect(shell).toContain('className="w-[62px] shrink-0 snap-start"');
    expect(shell).toContain("mobile-nav-hint-right");
    expect(shell).toContain("向右滑動看更多導覽項目");
    expect(shell).toContain("mobile-nav-hint-left");
    expect(shell).toContain("mobile-nav-progress");
    expect(shell).toContain("canRight");
    expect(shell).toContain("canLeft");
    expect(css).toContain("mobile-nav-chevron-nudge");
    expect(css).toContain("linear-gradient(90deg");
    expect(css).toContain("-webkit-overflow-scrolling: touch");
  });

  it("scrolls the active item into view and keeps 44px+ targets (smaller dock, Wei 17:45)", () => {
    expect(shell).toContain('[aria-current="page"]');
    expect(shell).toContain("el.scrollTo({ left: Math.max(0, target)");
    expect(shell).toContain("min-h-[52px]");
    expect(shell).toContain("text-[10px]");
    expect(shell).toContain("break-words text-center leading-[1.25]");
  });

  it("keeps content and the Novi dock clear of the floating dock", () => {
    expect(css).toContain("padding-bottom: calc(102px + env(safe-area-inset-bottom))");
    expect(css).toContain("bottom: calc(90px + env(safe-area-inset-bottom))");
    const examPrep = read("src/app/(app)/exam-prep/[id]/page.tsx");
    expect(examPrep).toContain("bottom-[calc(90px+env(safe-area-inset-bottom))]");
  });

  it("auto-hides on scroll down and returns on scroll up (Wei 17:08)", () => {
    expect(shell).toContain("mobileNavHidden");
    expect(shell).toContain("accumulated > 28 && y > 160");
    expect(shell).toContain("accumulated < -14");
    expect(shell).toContain("if (y < 80 || mobileNavInteractingRef.current)");
    expect(shell).toContain("floating-bottom-nav-hidden");
    expect(shell).toContain("inert={mobileNavHidden}");
    expect(css).toContain("nav.bottom-nav.floating-bottom-nav-hidden");
    expect(css).toContain("translateY(calc(100% + 28px");
    expect(css).toContain("pointer-events: none");
  });

  it("respects reduced motion and stays print-hidden", () => {
    expect(css).toContain("@media (prefers-reduced-motion: reduce)");
    expect(shell).toContain('print:hidden bottom-nav floating-bottom-nav');
  });

  it("個人設定 is last in the mobile bottom nav only (Wei 2026-12-16)", () => {
    // 底欄用 buildMobileStudentNav：個人設定移到最後，桌機側欄不動。
    expect(shell).toContain("function buildMobileStudentNav()");
    expect(shell).toContain('items.filter((item) => item.href !== "/profile")');
    expect(shell).toContain('items.filter((item) => item.href === "/profile")');
    expect(shell).toContain("{buildMobileStudentNav().map((item) => {");
    // 桌機側欄仍用原清單。
    expect(shell).toContain("{buildStudentNav().map((item) => {");
    // 底欄順序：首頁 → Novi AI → 排行榜 → 商店 → 簽到 → 題庫大雜燴 → 單字總匯三明治 → 個人設定
    const labels = [...shell.matchAll(/\{ href: "(\/[^"]+)", label: "([^"]+)"/g)].map((m) => m[2]);
    const mobileLabels = [...labels.filter((label) => label !== "個人設定"), "個人設定"];
    expect(mobileLabels).toEqual(["首頁", "Novi AI", "排行榜", "商店", "簽到", "題庫大雜燴", "單字總匯三明治", "個人設定"]);
    expect(mobileLabels[mobileLabels.length - 1]).toBe("個人設定");
  });

  it("學測歷屆試題 lives in the question bank, not the nav (Wei 17:46)", () => {
    expect(shell).not.toContain('{ href: "/gsat", label: "學測歷屆"');
    expect(shell).toContain("isStudentNavActive");
    expect(shell).toContain('href === "/question-bank" && (pathname === "/gsat"');
    const qb = read("src/app/(app)/question-bank/page.tsx");
    expect(qb).toContain('href="/gsat"');
    expect(qb).toContain("學測歷屆試題");
    expect(qb).toContain("111–115 學測英文・聽力練習專區");
  });
});
