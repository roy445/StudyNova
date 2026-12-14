import { readFileSync } from "node:fs";
import { describe, expect, it } from "vitest";

const page = readFileSync("src/app/(app)/exam-vocabulary/page.tsx", "utf8");

describe("單字總匯三明治 B 三明治疊層式 (Wei picked 2026-12-14)", () => {
  it("warm cream theme + hero with real totals only", () => {
    expect(page).toContain("bg-[#fff8ec]");
    expect(page).toContain("VOCABULARY SANDWICH");
    expect(page).toContain("catalog.data.totalItems.toLocaleString()");
    expect(page).toContain("catalog.data.sets.length");
    // no fake per-set progress in the catalog cards
    expect(page).not.toContain("已複習 {");
  });

  it("segmented 單卡／條列 toggle with SVG icons, labels and pressed state", () => {
    expect(page).toContain("單卡");
    expect(page).toContain("條列");
    expect(page).toContain('aria-pressed={view === "flashcard"}');
    expect(page).toContain('aria-pressed={view === "overview"}');
    expect(page).toContain("h-9");
    expect(page).not.toContain(">▣</button>");
    expect(page).not.toContain(">▤</button>");
  });

  it("set cards have coloured layered bottom edge and clear selected state", () => {
    expect(page).toContain("LAYER_COLORS");
    expect(page).toContain("shadow-[0_5px_0_var(--layer)");
    expect(page).toContain("aria-pressed={isSelected}");
    expect(page).toContain("bg-[#effaf6]");
    expect(page).toContain("set.examLabel");
    expect(page).toContain("set.itemCount.toLocaleString()");
    // desktop two columns
    expect(page).toContain("sm:grid-cols-2");
  });

  it("dark detail panel keeps unit select, all modes and PDF actions", () => {
    expect(page).toContain("bg-[#123c35]");
    expect(page).toContain("目前選擇");
    for (const label of ["單字卡", "記憶卡", "中翻英", "英翻中", "綜合學習", "克漏字", "錯題複習", "模擬考", "下載 PDF", "列印／匯出", "全部單元"]) {
      expect(page).toContain(label);
    }
    expect(page).toContain("exportPdf(false)");
    expect(page).toContain("exportPdf(true)");
  });
});
