import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { groupMockHubs, hubGradeMatchesOrUngraded, isMockHub } from "@/lib/question-bank";

const read = (rel: string) => readFileSync(resolve(process.cwd(), rel), "utf8");
const mock = (name: string, year: number, organizer: string) => ({
  name, grade: 0, examNumber: "模擬考",
  formalScope: { subject: "英文", grade: 0, kind: "mock", year, organizer },
});

describe("mock exams in question bank (Wei 2026-12-15)", () => {
  it("grade=0 mock hubs never match a grade view — root cause they were invisible", () => {
    const hub = mock("113 北北基模擬考英文", 113, "北北基");
    expect(isMockHub(hub)).toBe(true);
    for (const g of [1, 2, 3] as const) expect(hubGradeMatchesOrUngraded(hub, g)).toBe(false);
  });
  it("groups by year desc then organizer, keeps all six, drops non-mock", () => {
    const hubs = [
      mock("111 全國", 111, "全國模擬考第一次（翰林）"),
      mock("112 全國", 112, "全國"), mock("112 新竹", 112, "新竹區"),
      mock("112 臺中", 112, "臺中區"), mock("113 全國", 113, "全國"),
      mock("113 北北基", 113, "北北基"),
      { name: "學測", formalScope: { kind: "gsat", year: 113 } },
    ];
    const groups = groupMockHubs(hubs as never);
    expect(groups.flatMap((g) => g.hubs)).toHaveLength(6);
    expect(groups[0].year).toBe(113);
    expect(groups.at(-1)?.year).toBe(111);
  });
  it("question-bank landing renders mock section linking to paper page", () => {
    const page = read("src/app/(app)/question-bank/page.tsx");
    expect(page).toContain('aria-label="模擬考"');
    expect(page).toContain("groupMockHubs(hubs)");
    expect(page).toContain("依學年度與主辦單位分類");
    expect(page).toContain("模擬考尚未開放");
  });
});
