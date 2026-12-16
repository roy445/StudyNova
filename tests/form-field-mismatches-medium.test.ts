import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

// Medium form-field mismatches: labels/options must match what the API
// actually stores and returns, on export / grades / pk / onboarding / support.
describe("export: inclusive end date and honest format labels", () => {
  const page = read("src/app/(app)/export/page.tsx");

  it("end date covers the whole Taipei day, start date starts at Taipei midnight", () => {
    expect(page).toContain('new Date(`${value}T00:00:00+08:00`)');
    expect(page).toContain('new Date(`${value}T23:59:59.999+08:00`)');
    expect(page).toContain("taipeiDateEndInclusive(to)");
    expect(page).toContain("結束日期（含當天）");
    // The old UTC-midnight conversion excluded the end day itself.
    expect(page).not.toContain("new Date(to).toISOString()");
    expect(page).not.toContain("new Date(from).toISOString()");
  });

  it("vocabulary-book labels only appear for a vocabulary-only export", () => {
    expect(page).toContain('selected.length === 1 && selected[0] === "vocabulary"');
    expect(page).toContain('vocabularyOnly ? "CSV（單字表格）" : "CSV（資料表格）"');
    expect(page).toContain('vocabularyOnly ? "PDF（單字書）" : "PDF（學習資料報告）"');
    expect(page).toContain('vocabularyOnly ? "DOCX（Word 單字書）" : "DOCX（Word 文件）"');
    expect(page).toContain('"ZIP（所選資料 JSON 壓縮包）"');
    expect(page).not.toContain("ZIP（完整資料）");
  });

  it("zero cost is only called limited-time free when the policy says so", () => {
    expect(page).toContain('item.limitedFree ? "限時免費" : "免費"');
    expect(page).toContain("本格式目前免費生成。");
  });

  it("ZIP does not call the preview-file endpoint (server renders XLSX for zip)", () => {
    expect(page).toContain('if (format === "zip")');
    expect(page).toContain("ZIP 沒有成品預覽");
  });

  it("a reversed date range is flagged instead of previewing empty results", () => {
    expect(page).toContain("開始日期不能晚於結束日期");
    expect(page).toContain("dateRangeInvalid");
  });
});

describe("grades: note field, custom other subject, per-type labels", () => {
  const page = read("src/app/(app)/grades/page.tsx");

  it("exam countdown has a note input (it was in state/payload with no field) and shows it", () => {
    expect(page).toContain("value={examForm.note}");
    expect(page).toContain("note: examForm.note");
    expect(page).toContain("備註：{e.note}");
    expect(page).toContain("備註：{r.note}");
  });

  it("choosing 其他 asks for the real subject name and sends that, not 其他", () => {
    expect(page).toContain("其他科目名稱");
    expect(page).toContain('subject === "其他" ? customSubject.trim() : subject');
    expect(page).toContain("resolveSubject(form.subject, form.customSubject)");
    expect(page).toContain("resolveSubject(examForm.subject, examForm.customSubject)");
    expect(page).toContain("resolveSubject(goalForm.subject, goalForm.customSubject)");
    expect(page).toContain("請填寫其他科目的實際名稱");
    // customSubject is a form-only field; it must not leak into the payload.
    expect(page).not.toContain("...form,\n                classAverage");
    expect(page).not.toContain('apiPut("/grades/goals", goalForm)');
  });

  it("name/date/scope labels follow the exam type", () => {
    expect(page).toContain("TYPE_LABELS");
    expect(page).toContain('homework: { nameLabel: "作業名稱"');
    expect(page).toContain('daily: { nameLabel: "平時成績名稱"');
    expect(page).toContain("label={typeLabels.nameLabel}");
    expect(page).toContain("label={typeLabels.dateLabel}");
    expect(page).toContain("label={typeLabels.scopeLabel}");
  });

  it("goal scores are labelled as percentages (server compares percentage)", () => {
    expect(page).toContain("目標百分比");
    expect(page).toContain("目前百分比");
  });
});

describe("pk: room fields the API enforces, grade default from the user", () => {
  const page = read("src/app/(app)/pk/page.tsx");

  it("visibility, password and late-join are real form fields sent in the payload", () => {
    expect(page).toContain("roomVisibility");
    expect(page).toContain("visibility: roomVisibility");
    expect(page).toContain("password: roomPassword");
    expect(page).toContain("allowLateJoin,");
    expect(page).toContain("私人房間請設定房間密碼");
    expect(page).toContain("允許開始後加入");
  });

  it("stored-but-unenforced toggles are not exposed as fake switches", () => {
    // allowSpectators/showRanking are only persisted server-side; no spectator
    // join or ranking display reads them, so they stay fixed, not toggles.
    expect(page).toContain("allowSpectators: false, showRanking: true");
    expect(page).not.toContain("setAllowSpectators");
    expect(page).not.toContain("setShowRanking");
  });

  it("grade level defaults from the signed-in user's school level", () => {
    expect(page).toContain("settings?: { schoolLevel?: string | null }");
    expect(page).toContain('me.data?.settings?.schoolLevel === "senior" ? "SENIOR_HIGH" : "JUNIOR_HIGH"');
    expect(page).toContain("gradeLevelChoice ??");
  });
});

describe("onboarding: english level filtered by school level, grade labels", () => {
  const page = read("src/app/(app)/onboarding/page.tsx");

  it("junior options have no GSAT/C1, senior options have no junior labels", () => {
    expect(page).toContain("ENGLISH_LEVEL_OPTIONS");
    expect(page).toContain('{ value: "B1", label: "B1 進階（會考程度）" }');
    expect(page).toContain('{ value: "B2", label: "B2 高階（學測程度）" }');
    expect(page).not.toContain("B1 進階（會考／高中）");
    expect(page).not.toContain("A2 基礎（國中）\"");
  });

  it("switching school level clamps an out-of-range english level", () => {
    expect(page).toContain("englishLevelForSchoolLevel(schoolLevel, form.englishLevel)");
  });

  it("grade options read 國一-國三 / 高一-高三, not a bare 一年級", () => {
    expect(page).toContain('junior: ["國一", "國二", "國三"]');
    expect(page).toContain('senior: ["高一", "高二", "高三"]');
    expect(page).not.toContain(">一年級<");
  });
});

describe("support: suggestion hides severity, description label per category", () => {
  const page = read("src/app/(public)/support/page.tsx");

  it("severity field is hidden for suggestions and sent as low", () => {
    expect(page).toContain('form.category !== "suggestion" && (');
    expect(page).toContain('severity: form.category === "suggestion" ? "low" : form.severity');
  });

  it("description label follows the category", () => {
    expect(page).toContain("DESCRIPTION_LABELS");
    expect(page).toContain('suggestion: "功能建議內容"');
    expect(page).toContain('bug: "詳細描述與重現步驟"');
    expect(page).toContain("label={DESCRIPTION_LABELS[form.category] ?? DESCRIPTION_LABELS.other}");
    expect(page).not.toContain('<Field label="詳細描述與重現步驟"');
  });
});
