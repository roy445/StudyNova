import { readFileSync } from "node:fs";
import { describe, expect, it } from "vitest";
import { getArtifactView } from "@/components/ArtifactResult";
import { PAGE_NAV_LINKS } from "@/server/ai-chat-rules";

const read = (path: string) => readFileSync(path, "utf8");

// Wei 2026-12-15: 不要再顯示「前往學習中心預覽」卡，點進去又跑到舊的
// 線上學習專區——根本沒隱藏。產物只在對話裡預覽；線上學習整區隱藏
// （頁面與資料保留，進去一律回首頁）。
describe("artifact card has no learning-center link", () => {
  it("getArtifactView ignores old payloads' studyCenterUrl", () => {
    const view = getArtifactView({
      kind: "pdf",
      openUrl: "/api/files/abc",
      studyCenterUrl: "/study?tab=visual-notes",
    });
    expect(view).not.toHaveProperty("studyCenterUrl");
    expect(view.openUrl).toBe("/api/files/abc");
  });

  it("neither chat surface renders the card, server no longer sends it", () => {
    for (const path of [
      "src/app/(app)/ai/page.tsx",
      "src/components/NoviFloatingChat.tsx",
      "src/server/routes/ai-routes.ts",
    ]) {
      const src = read(path);
      expect(src, path).not.toContain("studyCenterUrl");
      expect(src, path).not.toContain("前往學習中心預覽");
    }
  });
});

describe("線上學習 zone is hidden, not deleted", () => {
  it("/learning and everything under it redirects to the dashboard", () => {
    const layout = read("src/app/(app)/learning/layout.tsx");
    expect(layout).toContain('redirect("/dashboard")');
    // Course pages/data stay in the repo for a future reopening.
    expect(read("src/app/(app)/learning/page.tsx")).toContain("線上學習");
  });

  it("/study no longer shows the 線上學習 hero or links into /learning", () => {
    const study = read("src/app/(app)/study/page.tsx");
    expect(study).not.toContain("線上學習");
    expect(study).not.toContain('href="/learning"');
    expect(study).not.toContain("OnlineCoursesPanel");
    // The tools themselves (materials/quiz/wrong/visual-notes) still work.
    expect(study).toContain("VisualNotesPanel");
    expect(study).toContain("MaterialsPanel");
  });

  it("Novi never suggests the old 學習中心, admin presets drop the zone", () => {
    expect(PAGE_NAV_LINKS.map((l) => l.path)).not.toContain("/study");
    const presets = read("src/lib/preview-presets.ts");
    expect(presets).not.toContain('path: "/learning"');
    expect(presets).not.toContain('path: "/study"');
  });

  it("student nav still has no 線上學習 entry", () => {
    const shell = read("src/components/AppShell.tsx");
    expect(shell).not.toContain('{ href: "/learning", label: "線上學習"');
    expect(shell).not.toContain('{ href: "/study", label:');
  });
});
