import { describe, expect, it } from "vitest";
import { existsSync, readFileSync } from "node:fs";
import { resolve } from "node:path";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

// Wei 2026-12-14: the 段考專區 list page/entry is removed entirely.
// Papers live in 題庫大雜燴 (/question-bank); every former entry point
// and the early-end (abandon) exit go there. The single-paper page
// /exam-hubs/:id, its report, the /exam-hubs API and the admin
// 段考專區管理 stay — question-bank cards link to the paper page.
describe("段考專區 removal (Wei 2026-12-14)", () => {
  it("/exam-hubs is only a redirect to 題庫大雜燴, no list page left", () => {
    const page = read("src/app/(app)/exam-hubs/page.tsx");
    expect(page).toContain('redirect("/question-bank")');
    expect(page).not.toContain("/exam-hubs/available");
    expect(page).not.toContain("<h1");
  });

  it("student nav has no 段考專區 entry; paper pages light up 題庫大雜燴", () => {
    const shell = read("src/components/AppShell.tsx");
    expect(shell).toContain('{ href: "/question-bank", label: "題庫大雜燴"');
    expect(shell).not.toContain('href: "/exam-hubs"');
    expect(shell).toContain('pathname.startsWith("/exam-hubs/")');
  });

  it("features page card goes to 題庫大雜燴, not the removed list", () => {
    const features = read("src/app/(app)/features/page.tsx");
    expect(features).toContain('{ href: "/question-bank", icon: "archive", title: "題庫大雜燴"');
    expect(features).not.toContain('href: "/exam-hubs"');
    expect(features).toContain("目前開放題庫大雜燴與單字區。");
  });

  it("leaderboard 去刷題 goes to 題庫大雜燴", () => {
    const leaderboard = read("src/components/Leaderboard.tsx");
    expect(leaderboard).toContain('<Link href="/question-bank">');
    expect(leaderboard).not.toContain('href="/exam-hubs"');
  });

  it("ending an exam early lands on 題庫大雜燴", () => {
    const hubPage = read("src/app/(app)/exam-hubs/[id]/page.tsx");
    expect(hubPage).toContain('router.push("/question-bank")');
    expect(hubPage).not.toContain('router.push("/exam-hubs")');
  });

  it("exam-date reminder notifications link to 題庫大雜燴", () => {
    const queue = read("src/server/queue.ts");
    expect(queue).toContain('link: "/question-bank"');
    expect(queue).not.toContain('link: "/exam-hubs"');
  });

  it("admin preview presets list 題庫大雜燴 instead of the removed page", () => {
    const presets = read("src/lib/preview-presets.ts");
    expect(presets).toContain('{ label: "題庫大雜燴", path: "/question-bank" }');
    expect(presets).not.toContain('path: "/exam-hubs"');
  });

  it("question-bank student copy says 段考試卷, never 段考專區", () => {
    const page = read("src/app/(app)/question-bank/page.tsx");
    expect(page).not.toContain("段考專區");
    expect(page).toContain('<h2 className="text-lg font-black text-[#1e293b]">段考試卷</h2>');
    // Paper cards still open the single-paper exam page.
    expect(page).toContain("`/exam-hubs/${hub.id}`");
  });

  it("the paper page, report and API routes are untouched", () => {
    expect(existsSync(resolve(root, "src/app/(app)/exam-hubs/[id]/page.tsx"))).toBe(true);
    expect(existsSync(resolve(root, "src/app/(app)/exam-hubs/[id]/report/page.tsx"))).toBe(true);
    const routes = read("src/server/routes/exam-hub-routes.ts");
    expect(routes).toContain('path: "/exam-hubs/available"');
    expect(routes).toContain('path: "/exam-hubs/:id/timed-abandon"');
  });
});
