import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import {
  hubGradeMatchesOrUngraded,
  hubMatchesSection,
  hubMatchesSemester,
  hubSectionValue,
  isWeisPaperHub,
  parseAvailableGradeParam,
} from "@/lib/question-bank";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

// Regression (Wei 2026-12-13): the student question bank showed 高一 12 papers
// but 高二 0 and 高三 0, while admin /admin/exam-hubs showed the G2/G3 hubs
// exist and are published. Root cause was server-side, not the bank page:
// GET /exam-hubs/available filtered through matchingUserHubs, which always
// scoped to the viewer's own settings.grade — so a 高一 student could never
// receive a 高二／高三 hub, and the bank's grade cards for 2/3 were always 0.
// The fix: ?grade=all returns every grade (the bank does its own grade /
// semester / section split), and opening a single hub no longer requires the
// hub's grade to match the viewer's grade. The default (no ?grade=) still
// returns only the viewer's own grade — dashboard learning map, 段考專區 list
// and study page keep their "my grade" view.

describe("parseAvailableGradeParam (?grade= on /exam-hubs/available)", () => {
  it("all → all grades; 1/2/3 → that grade", () => {
    expect(parseAvailableGradeParam("all")).toBe("all");
    expect(parseAvailableGradeParam("1")).toBe(1);
    expect(parseAvailableGradeParam("2")).toBe(2);
    expect(parseAvailableGradeParam("3")).toBe(3);
  });

  it("missing or unrecognized → null (viewer's own grade, the default)", () => {
    expect(parseAvailableGradeParam(null)).toBeNull();
    expect(parseAvailableGradeParam(undefined)).toBeNull();
    expect(parseAvailableGradeParam("")).toBeNull();
    expect(parseAvailableGradeParam("0")).toBeNull();
    expect(parseAvailableGradeParam("4")).toBeNull();
    expect(parseAvailableGradeParam("g2")).toBeNull();
  });
});

// Published G2/G3 hubs, as they exist in the live DB / SQLs. Once the server
// returns them, the bank's own filters must place them — the client side was
// never the blocker, and this pins that down so a future client change can't
// silently hide a grade again.
const LIVE_HUBS = [
  { id: "3471c748-5f45-4333-b6e8-548f269ace66", name: "高二 上學期 第三次段考", grade: 2, formalScope: { subject: "英文", grade: 2, semester: 1 }, examNumber: "期末考" },
  { id: "ece4fb63-9579-4aad-818e-5e2ccdcf8692", name: "高二 上學期 第三次段考", grade: 2, formalScope: { subject: "英文", grade: 2, semester: 1 }, examNumber: "期末考" },
  { id: "55c55dc1-e415-49a5-8ec3-88a81f2e071d", name: "高三 上學期 第三次段考", grade: 3, formalScope: { subject: "英文", grade: 3, semester: 1 }, examNumber: "期末考" },
  { id: "d851f297-8fba-4ca2-bd09-3cecf2721ca2", name: "高二 下學期 第一次段考", grade: 2, formalScope: { subject: "英文", grade: 2, semester: 2 }, examNumber: "第一次期中考" },
] as const;

describe("question bank client filters: published G2/G3 hubs are visible", () => {
  it("every live G2/G3 hub passes the English filter and lands in its own grade", () => {
    for (const hub of LIVE_HUBS) {
      expect(isWeisPaperHub(hub)).toBe(true);
      expect(hubGradeMatchesOrUngraded(hub, hub.grade)).toBe(true);
      const other = hub.grade === 2 ? 3 : 2;
      expect(hubGradeMatchesOrUngraded(hub, other as 2 | 3)).toBe(false);
    }
  });

  it("G2/G3 semester-1 hubs are 上學期三段；the semester-2 G2 hub is 下學期一段", () => {
    const [h167, h168, h170, h182] = LIVE_HUBS;
    for (const hub of [h167, h168, h170]) {
      expect(hubMatchesSemester(hub, 1)).toBe(true);
      expect(hubMatchesSemester(hub, 2)).toBe(false);
      expect(hubSectionValue(hub)).toBe(3);
      expect(hubMatchesSection(hub, 3)).toBe(true);
    }
    expect(hubMatchesSemester(h182, 2)).toBe(true);
    expect(hubMatchesSemester(h182, 1)).toBe(false);
    expect(hubSectionValue(h182)).toBe(1);
    expect(hubMatchesSection(h182, 1)).toBe(true);
  });

  it("a 高二 view holds exactly the G2 hubs and a 高三 view exactly the G3 hub", () => {
    const g2 = LIVE_HUBS.filter((hub) => hubGradeMatchesOrUngraded(hub, 2));
    const g3 = LIVE_HUBS.filter((hub) => hubGradeMatchesOrUngraded(hub, 3));
    expect(g2.map((hub) => hub.id).sort()).toEqual([
      "3471c748-5f45-4333-b6e8-548f269ace66",
      "d851f297-8fba-4ca2-bd09-3cecf2721ca2",
      "ece4fb63-9579-4aad-818e-5e2ccdcf8692",
    ]);
    expect(g3.map((hub) => hub.id)).toEqual(["55c55dc1-e415-49a5-8ec3-88a81f2e071d"]);
  });
});

describe("question bank all-grades wiring (server + page)", () => {
  it("the bank page fetches ?grade=all — the endpoint defaults to the viewer's own grade", () => {
    const page = read("src/app/(app)/question-bank/page.tsx");
    expect(page).toContain("/exam-hubs/available?grade=all");
  });

  it("/exam-hubs/available honors ?grade= and passes it to matchingUserHubs", () => {
    const routes = read("src/server/routes/exam-hub-routes.ts");
    expect(routes).toContain('parseAvailableGradeParam(ctx.query.get("grade"))');
    expect(routes).toContain("gradeParam === null ? undefined");
    expect(routes).toContain('gradeParam === "all" ? { grade: null }');
  });

  it("opening a single hub (detail / questions / timed / export) resolves any grade — otherwise bank cards 404", () => {
    const routes = read("src/server/routes/exam-hub-routes.ts");
    const anyGrade = routes.match(/matchingUserHubs\(user\.userId, \{ grade: null \}\)/g) ?? [];
    // detail, questions, timed-start, timed-attempt, timed-judge, timed-analysis,
    // timed-abandon, my-usage/export, my-attempts, my-attempt report,
    // my-attempt report export
    expect(anyGrade.length).toBe(11);
  });

  it("the default (no ?grade=) still scopes the list to the viewer's own grade", () => {
    const routes = read("src/server/routes/exam-hub-routes.ts");
    // matchingUserHubs falls back to settings.grade when no grade override is given.
    expect(routes).toContain("opts?.grade === undefined ? settings.grade : opts.grade");
  });
});

describe("0167 SQL validity (高二 上學期 第三次段考 — missing from the live DB)", () => {
  it("hub / bank / membership ids are consistent, 88 questions, published, grade 2, 英文, 上學期", () => {
    const sql = read("drizzle/0167_minglun_113_1_english_mazu_pilgrimage_sprint.sql");
    const uuid = "[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}";
    const stmt = (marker: string) => {
      const start = sql.indexOf(marker);
      const end = sql.indexOf("INSERT INTO", start + marker.length);
      return sql.slice(start, end === -1 ? undefined : end);
    };
    // Every membership row uses one bank id — that is the paper's bank.
    const membershipBanks = new Set(
      [...sql.matchAll(/question_bank_memberships \(bank_id, question_id, relation, source_metadata\)\s*SELECT \$r\$([0-9a-f-]{36})\$r\$/g)].map((m) => m[1]),
    );
    expect([...membershipBanks]).toEqual(["0fefbfda-1773-4001-815f-0d9713692fee"]);
    const bankId = [...membershipBanks][0];
    // The bank row's id is that bank id, and the hub row carries it as question_bank_id.
    const bankRow = stmt("INSERT INTO question_banks");
    expect(bankRow.match(new RegExp(`SELECT \\$r\\$(${uuid})\\$r\\$`))?.[1]).toBe(bankId);
    const hubRow = stmt("INSERT INTO exam_hubs");
    expect(hubRow.match(new RegExp(`SELECT \\$r\\$(${uuid})\\$r\\$`))?.[1]).toBe("3471c748-5f45-4333-b6e8-548f269ace66");
    expect(hubRow).toContain(`$r$${bankId}$r$`);
    expect(hubRow).toContain("$r$高二 上學期 第三次段考$r$");
    expect(hubRow).toContain("$r$published$r$");
    expect(hubRow).toContain('"grade": 2');
    expect(hubRow).toContain('"subject": "英文"');
    expect(hubRow).toContain('"semester": 1');
    expect(sql.match(/INSERT INTO questions \(bank_id,/g)?.length).toBe(88);
    expect(sql.match(/INSERT INTO question_bank_memberships \(bank_id,/g)?.length).toBe(88);
  });
});
