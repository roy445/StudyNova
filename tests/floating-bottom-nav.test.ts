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
    // 段考衝刺頁已移除（Wei 2026-12-14），舊連結導向題庫大雜燴，
    // 不再需要為它留底欄避讓距離。
    const examPrep = read("src/app/(app)/exam-prep/[id]/page.tsx");
    expect(examPrep).toContain('redirect("/question-bank")');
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

  it("mobile order: 單字總匯 in first five, 簽到 behind, 個人設定 last (Wei 2026-12-16)", () => {
    // 底欄用 buildMobileStudentNav 的 MOBILE_NAV_ORDER，桌機側欄不動。
    expect(shell).toContain("function buildMobileStudentNav()");
    expect(shell).toContain("{buildMobileStudentNav().map((item) => {");
    // 桌機側欄仍用原清單。
    expect(shell).toContain("{buildStudentNav().map((item) => {");
    const labelByHref = new Map(
      [...shell.matchAll(/\{ href: "(\/[^"]+)", label: "([^"]+)"/g)].map((m) => [m[1], m[2]]),
    );
    const orderBlock = shell.match(/const MOBILE_NAV_ORDER = \[([\s\S]*?)\] as const;/);
    expect(orderBlock).not.toBeNull();
    const mobileHrefs = [...orderBlock![1].matchAll(/"(\/[^"]+)"/g)].map((m) => m[1]);
    const mobileLabels = mobileHrefs.map((href) => labelByHref.get(href));
    // 底欄順序：首頁 → 單字總匯三明治 → 題庫大雜燴 → 排行榜 → Novi AI → 商店 → 簽到 → 個人設定
    expect(mobileLabels).toEqual(["首頁", "單字總匯三明治", "題庫大雜燴", "排行榜", "Novi AI", "商店", "簽到", "個人設定"]);
    // 單字總匯在前五、簽到在前五之後、個人設定最後。
    expect(mobileLabels.slice(0, 5)).toContain("單字總匯三明治");
    expect(mobileLabels.indexOf("簽到")).toBeGreaterThanOrEqual(5);
    expect(mobileLabels[mobileLabels.length - 1]).toBe("個人設定");
  });

  it("單字總匯 / 題庫大雜燴（歷屆）/ 排行榜 get a special pill + badge (Wei 2026-12-16)", () => {
    // 「歷屆」= 題庫大雜燴裡的學測歷屆與模考，徽章掛在題庫大雜燴上。
    expect(shell).toContain('"/exam-vocabulary": { badge: "推薦"');
    expect(shell).toContain('"/question-bank": { badge: "歷屆", badgeLabel: "含學測歷屆與模考" }');
    expect(shell).toContain('"/leaderboard": { badge: "HOT"');
    expect(shell).toContain("mobile-nav-item-special");
    expect(shell).toContain('className="mobile-nav-badge"');
    // 薄荷金漸層藥丸底＋金色小徽章；選取中維持實心青綠、只留徽章。
    expect(css).toContain(".mobile-nav-scroll .mobile-nav-item-special:not([aria-current=\"page\"])");
    expect(css).toContain("linear-gradient(135deg, #dcf7ee");
    expect(css).toContain("#fff0bf");
    expect(css).toContain(".mobile-nav-scroll .mobile-nav-item .mobile-nav-badge");
    expect(css).toContain("background: #ffc53d");
    // 徽章往上凸出藥丸，捲動列上方留白加大才不會被裁掉。
    expect(shell).toContain("pb-3 pt-2.5");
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
