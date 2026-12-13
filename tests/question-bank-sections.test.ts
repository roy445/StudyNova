import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import {
  SECTION_CHOICES,
  hubMatchesSection,
  hubSectionValue,
  sectionLabel,
} from "@/lib/question-bank";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

// The nine semester-1 English papers, as they exist in the live DB
// (drizzle/0164-0172): hub id, title, and the examNumber the grouping reads.
// The grouping must come from this data — never from a hardcoded paper list.
const NINE_PAPERS = [
  { id: "2b30d9f4-3960-4f62-ad9f-cb1381aacd48", name: "高一 英文 練習題1", examNumber: "期末考" },
  { id: "2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", name: "高一 英文 練習題2", examNumber: "期末考" },
  { id: "dd6d06d8-5190-4c90-975a-061b9c4b1607", name: "高一 英文 練習題3", examNumber: "第三次期中考" },
  { id: "3471c748-5f45-4333-b6e8-548f269ace66", name: "高二 英文 練習題1", examNumber: "期末考" },
  { id: "ece4fb63-9579-4aad-818e-5e2ccdcf8692", name: "高二 英文 練習題2", examNumber: "期末考" },
  { id: "9dba49a5-6aae-47c4-a32e-07a618446b5c", name: "高二 英文 練習題3", examNumber: "期末考" },
  { id: "55c55dc1-e415-49a5-8ec3-88a81f2e071d", name: "高三 英文 練習題1", examNumber: "期末考" },
  { id: "a261e0e7-c4e3-4211-ac3d-c164a58595e2", name: "高三 英文 練習題2", examNumber: "期末考" },
  { id: "02e9a026-c753-4d38-98dd-ecb50034cea8", name: "高三 英文 練習題3", examNumber: "期末考" },
] as const;

describe("question bank sections: hubSectionValue (Wei 2026-12-12)", () => {
  it("all nine semester-1 papers are 三段：8 期末考 + 1 第三次期中考", () => {
    for (const paper of NINE_PAPERS) {
      expect(hubSectionValue({ examNumber: paper.examNumber })).toBe(3);
      expect(hubMatchesSection({ examNumber: paper.examNumber }, 3)).toBe(true);
    }
  });

  it("names with 第一次／第二次／第三次 map to 一段／二段／三段", () => {
    expect(hubSectionValue({ examNumber: "第一次段考" })).toBe(1);
    expect(hubSectionValue({ examNumber: "第二次段考" })).toBe(2);
    expect(hubSectionValue({ examNumber: "第三次段考" })).toBe(3);
    expect(hubSectionValue({ examNumber: "第一次期中考" })).toBe(1);
    expect(hubSectionValue({ examNumber: "第二次期中考" })).toBe(2);
    expect(hubSectionValue({ examNumber: "第三次期中考" })).toBe(3);
  });

  it("期末考 is 三段 — the final is the semester's third sectional exam", () => {
    expect(hubSectionValue({ examNumber: "期末考" })).toBe(3);
  });

  it("unrecognized or missing exam names are null — never guessed, never dropped", () => {
    expect(hubSectionValue({ examNumber: "模擬考" })).toBeNull();
    expect(hubSectionValue({ examNumber: "" })).toBeNull();
    expect(hubSectionValue({ examNumber: null })).toBeNull();
    expect(hubSectionValue({})).toBeNull();
  });

  it("section labels and choices are 一段／二段／三段", () => {
    expect(SECTION_CHOICES).toEqual([1, 2, 3]);
    expect(sectionLabel(1)).toBe("一段");
    expect(sectionLabel(2)).toBe("二段");
    expect(sectionLabel(3)).toBe("三段");
  });
});

describe("question bank sections: no paper is dropped", () => {
  it("grouping the nine papers keeps all nine — all in 三段，一段／二段 honestly empty", () => {
    const bySection = new Map<number, string[]>();
    const unsectioned: string[] = [];
    for (const paper of NINE_PAPERS) {
      const section = hubSectionValue({ examNumber: paper.examNumber });
      if (section === null) unsectioned.push(paper.id);
      else bySection.set(section, [...(bySection.get(section) ?? []), paper.id]);
    }
    expect([...bySection.values()].flat()).toHaveLength(9);
    expect(bySection.get(3)).toHaveLength(9);
    expect(bySection.get(1) ?? []).toHaveLength(0);
    expect(bySection.get(2) ?? []).toHaveLength(0);
    expect(unsectioned).toHaveLength(0);
  });

  it("a hub with an unknown section lands in 未分類 instead of disappearing", () => {
    const hub = { examNumber: "模擬考" };
    expect(hubSectionValue(hub)).toBeNull();
    expect(hubMatchesSection(hub, 1)).toBe(false);
    expect(hubMatchesSection(hub, 2)).toBe(false);
    expect(hubMatchesSection(hub, 3)).toBe(false);
  });
});

describe("question bank page: sections render (Wei 2026-12-12)", () => {
  it("the 段考專區 is split into 一段／二段／三段 subsections, with 未分類 only when needed", () => {
    const src = read("src/app/(app)/question-bank/page.tsx");
    expect(src).toContain("SECTION_CHOICES.map((section)");
    expect(src).toContain("sectionLabel(section)");
    expect(src).toContain("sectionHubs.map((hub) => <HubCard");
    expect(src).toContain("目前還沒有題目");
    // 未分類 renders only when a hub has no recognizable section.
    expect(src).toContain("unsectionedHubs.length > 0");
    expect(src).toContain("未分類");
    expect(src).toContain("unsectionedHubs.map((hub) => <HubCard");
  });

  it("the grouping is data-driven: no paper id or count is hardcoded in the page", () => {
    const src = read("src/app/(app)/question-bank/page.tsx");
    for (const paper of NINE_PAPERS) {
      expect(src).not.toContain(paper.id);
    }
    expect(src).not.toContain("0164");
    expect(src).not.toContain("0172");
  });

  it("段考衝刺 is not split by section — activities carry no 段 field", () => {
    const src = read("src/app/(app)/question-bank/page.tsx");
    expect(src).toContain("semesterActivities.map((activity) => <ActivityCard");
    expect(src).not.toContain("sectionActivities");
  });

  it("the semester flow still works: grade → semester → sections", () => {
    const src = read("src/app/(app)/question-bank/page.tsx");
    expect(src).toContain("?grade=");
    expect(src).toContain("semesterHubs");
    expect(src).toContain("ungradedHubs.map((hub) => <HubCard");
  });
});
