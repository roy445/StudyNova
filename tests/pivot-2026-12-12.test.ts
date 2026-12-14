import { existsSync, readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import { AI_QUOTA_FEATURES, isAiQuotaFeature } from "@/lib/plan-limit-text";
import {
  activityGradeMatchesOrUngraded,
  activityMatchesGrade,
  activityMatchesSemester,
  activitySemesterValue,
  hubGradeMatchesOrUngraded,
  hubGradeValue,
  hubMatchesGrade,
  hubMatchesSemester,
  hubSemesterValue,
  isCivicsOnlyActivity,
  parseGradeParam,
  parseSemesterParam,
  parseSemesterText,
  semesterLabel,
  visibleActivitySubjects,
} from "@/lib/question-bank";
import { NAV_GROUPS } from "@/app/admin/nav-sections";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

describe("Item 1 — onboarding asks neither deleted question (2026-12-12, Wei: 都刪除)", () => {
  it("the subject picker is gone", () => {
    const src = read("src/app/(app)/onboarding/page.tsx");
    expect(src).not.toContain("偏好／想加強的科目");
    expect(src).not.toContain("favoriteSubjects");
    expect(src).not.toContain("SUBJECTS");
    expect(src).not.toContain("toggleSubject");
  });

  it("the reminder fields are gone", () => {
    const src = read("src/app/(app)/onboarding/page.tsx");
    expect(src).not.toContain("提醒時間");
    expect(src).not.toContain("AI 主動提醒頻率");
    expect(src).not.toContain("允許 Novi 根據學習紀錄主動提醒");
    expect(src).not.toContain("reminderTime");
    expect(src).not.toContain("aiReminderFrequency");
    expect(src).not.toContain("proactiveAiReminders");
  });

  it("the rest of the flow still works", () => {
    const src = read("src/app/(app)/onboarding/page.tsx");
    expect(src).toContain("1／3");
    expect(src).toContain("2／3");
    expect(src).toContain("3／3");
    expect(src).toContain('apiPatch("/account/settings"');
    expect(src).toContain("每日學習目標");
    expect(src).toContain("英文程度");
    expect(src).toContain("完成設定，開始學習");
  });

  it("profile/settings still has 提醒時間 (report only — Wei did not ask to delete it there)", () => {
    expect(read("src/app/(app)/profile/page.tsx")).toContain("提醒時間");
  });
});

describe("Item 2 — civics appears on no student surface (2026-12-12, Wei: 全心全力做英文)", () => {
  it("the student hub list filters to Wei's English papers server-side", () => {
    const src = read("src/server/routes/exam-hub-routes.ts");
    expect(src).toContain("visibleHubs");
    expect(src).toContain("isWeisPaperHub(hub)");
    // English-only (Wei 2026-12-12: whole site is English now) replaces the
    // old civics-only exclusion — no subject-based exclusion is left here.
    expect(src).not.toContain('!== "公民"');
  });

  it("the dashboard never recommends civics", () => {
    const src = read("src/app/(app)/dashboard/page.tsx");
    expect(src).not.toContain("civicsHub");
    expect(src).not.toContain("今天不如來刷點");
  });

  it("the level map empty state no longer names civics/geography/history", () => {
    const src = read("src/components/LevelMap.tsx");
    expect(src).not.toContain("公民、地理、歷史");
    expect(src).toContain("段考題目準備好後");
  });

  it("the question bank has no prep activities at all (段考衝刺 removed 2026-12-14)", () => {
    const src = read("src/app/(app)/question-bank/page.tsx");
    expect(src).not.toContain("isCivicsOnlyActivity");
    expect(src).not.toContain("/exam-prep");
  });

  it("the guest landing no longer names civics", () => {
    expect(read("src/app/LandingPageClient.tsx")).not.toContain("公民");
  });
});

describe("Item 3 — past papers have no student entry points (2026-12-12, Wei: 歷屆都砍掉隱藏)", () => {
  // Interpretation call: 「一段」 could not be mapped to a subset from the code
  // (collections are by year + examType), so the whole 歷屆學測刷題專區 is hidden.
  it("the /study page no longer links to /previous-exams", () => {
    const src = read("src/app/(app)/study/page.tsx");
    expect(src).not.toContain("/previous-exams");
    expect(src).not.toContain("歷屆學測刷題專區");
    expect(src).not.toContain("previousExams");
  });

  it("the routes still exist (hidden, not deleted)", () => {
    expect(existsSync(resolve(root, "src/app/(app)/previous-exams/page.tsx"))).toBe(true);
    expect(existsSync(resolve(root, "src/app/admin/previous-exams/page.tsx"))).toBe(true);
  });
});

describe("Item 4 — /learning has no student entry points (pivot reversal)", () => {
  it("nav, 功能總覽 and guest landing no longer list it", () => {
    expect(read("src/components/AppShell.tsx")).not.toContain('href: "/learning"');
    const features = read("src/app/(app)/features/page.tsx");
    expect(features).not.toContain('href: "/learning"');
    expect(features).not.toContain("線上學習");
    expect(read("src/app/LandingPageClient.tsx")).not.toContain("線上學習");
  });

  it("the route file still exists (hidden, not deleted)", () => {
    expect(existsSync(resolve(root, "src/app/(app)/learning/page.tsx"))).toBe(true);
  });
});

describe("Items 5+6 — homepage hero is 開始刷題 with no daily words", () => {
  it("the hero primary CTA is 開始刷題 → /question-bank; 背單字 stays, 分享 moved to header (2026-12-14)", () => {
    const src = read("src/app/(app)/dashboard/page.tsx");
    expect(src).toContain("開始刷題");
    expect(src).toContain('href="/question-bank"');
    expect(src).toContain("背單字");
    expect(src).not.toContain("ShareInviteButton");
    expect(src).not.toContain("開始模考 →");
    expect(src).not.toContain("firstHub");
    expect(src).not.toContain("mockHref");
  });

  it("the dashboard has no daily-words section", () => {
    const src = read("src/app/(app)/dashboard/page.tsx");
    expect(src).not.toContain('aria-label="每日單字"');
    expect(src).not.toContain("WordsPanel");
  });
});

describe("Item 7 — only the ask-AI quota still enforces (2026-12-12, Wei)", () => {
  it("exactly ai_solution + ai_solution_upload keep a quota", () => {
    expect([...AI_QUOTA_FEATURES].sort()).toEqual(["ai_solution", "ai_solution_upload"]);
    expect(isAiQuotaFeature("ai_solution")).toBe(true);
    expect(isAiQuotaFeature("ai_solution_upload")).toBe(true);
    expect(isAiQuotaFeature("essay_grading")).toBe(false);
    expect(isAiQuotaFeature("ai_context")).toBe(false);
    expect(isAiQuotaFeature("ai_practice")).toBe(false);
    expect(isAiQuotaFeature("learning_ai_chat")).toBe(false);
    expect(isAiQuotaFeature("")).toBe(false);
  });

  it("featureState gates limits on the AI quota only", () => {
    const src = read("src/server/economy.ts");
    expect(src).toContain("isAiQuotaFeature(feature) &&");
    expect(src).toContain("用量機制只留詢問 AI");
  });

  it("Pro gating and Nova charging are untouched", () => {
    const src = read("src/server/economy.ts");
    expect(src).toContain("QUOTA_PRO_REQUIRED");
    expect(src).toContain("QUOTA_FEATURE_DISABLED");
    expect(src).toContain("shouldChargeNova");
  });

  it("quota-policy.ts and the tables stay (switched off, not deleted)", () => {
    expect(existsSync(resolve(root, "src/server/quota-policy.ts"))).toBe(true);
    expect(read("src/server/economy.ts")).toContain("featurePermissions");
    expect(read("src/server/economy.ts")).toContain("featureUsage");
  });

  it("quota displays show the AI quota only", () => {
    const shell = read("src/components/AppShell.tsx");
    expect(shell).toContain("isAiQuotaFeature(q.feature)");
    expect(shell).toContain("詢問 AI 額度");
    expect(shell).not.toContain("方案額度");
    const profile = read("src/app/(app)/profile/page.tsx");
    expect(profile).toContain("aiQuotas");
    expect(profile).toContain("詢問 AI 的額度");
    const invite = read("src/app/(app)/invite/page.tsx");
    expect(invite).toContain("isAiQuotaFeature(q.feature)");
    expect(invite).toContain("你今天詢問 AI 的用量");
  });
});

describe("Item 8 — admin nav keeps only what the current frontend needs", () => {
  it("contains exactly the kept items, in order", () => {
    const hrefs = NAV_GROUPS.flatMap((group) => group.items.map((item) => item.href));
    // 2026-12-14 後台重做（Wei）：只留現行產品，段考衝刺與舊題庫管理刪除，
    // 題庫分析在 PINNED_NAV。
    expect(hrefs).toEqual([
      "/admin", "/admin/analytics",
      "/admin/exam-hubs", "/admin/exam-vocabulary", "/admin/exam-vocab-generation",
      "/admin/members", "/admin/mailing", "/admin/announcements", "/admin/support", "/admin/pro-renewals", "/admin/moderation",
      "/admin/ai-usage",
      "/admin/giftbox", "/admin/referrals",
      "/admin/system", "/admin/error-logs", "/admin/features", "/admin/performance", "/admin/audit", "/admin/releases",
    ]);
    expect(NAV_GROUPS.length).toBe(6);
  });

  it("hides every hidden-feature admin section", () => {
    const hrefs = NAV_GROUPS.flatMap((group) => group.items.map((item) => item.href));
    for (const hidden of [
      "/admin/ielts-toeic",
      "/admin/ielts-toeic-assistant",
      "/admin/speaking-tickets",
      "/admin/online-learning",
      "/admin/content",
      "/admin/chemistry",
      "/admin/challenges",
      "/admin/online-pk",
      "/admin/previous-exams",
      "/admin/weekly",
      "/admin/study-plans",
      "/admin/exam-prep/analytics",
      "/admin/economy",
      "/admin/customization",
      "/admin/ops",
      "/admin/preview",
      "/admin/testers",
      "/admin/ai-models",
      "/admin/ai-jobs",
      "/admin/ai-question-converter",
      "/admin/ai-quiz",
      "/admin/reference-materials",
      "/admin/exam-countdowns",
      "/admin/exam-appeals",
      "/admin/exam-prep",
      "/admin/question-banks",
    ]) {
      expect(hrefs).not.toContain(hidden);
    }
  });
});

describe("grade-first question bank (2026-12-12, Wei: 題庫都先整合)", () => {
  it("parses ?grade= strictly", () => {
    expect(parseGradeParam("1")).toBe(1);
    expect(parseGradeParam("2")).toBe(2);
    expect(parseGradeParam("3")).toBe(3);
    expect(parseGradeParam(null)).toBeNull();
    expect(parseGradeParam("")).toBeNull();
    expect(parseGradeParam("0")).toBeNull();
    expect(parseGradeParam("4")).toBeNull();
    expect(parseGradeParam("a")).toBeNull();
  });

  it("hubs match by real grade (DB grade, then formalScope.grade)", () => {
    expect(hubGradeValue({ grade: 2, formalScope: null })).toBe(2);
    expect(hubGradeValue({ formalScope: { grade: 3 } })).toBe(3);
    expect(hubGradeValue({ formalScope: null })).toBeNull();
    expect(hubMatchesGrade({ grade: 1, formalScope: null }, 1)).toBe(true);
    expect(hubMatchesGrade({ grade: 1, formalScope: null }, 2)).toBe(false);
    expect(hubMatchesGrade({ formalScope: null }, 1)).toBe(false);
  });

  it("prep activities match by grade, senior only", () => {
    const senior1 = { educationLevel: "senior", grade: 1, subjects: [] };
    expect(activityMatchesGrade(senior1, 1)).toBe(true);
    expect(activityMatchesGrade(senior1, 2)).toBe(false);
    expect(activityMatchesGrade({ educationLevel: "junior", grade: 1, subjects: [] }, 1)).toBe(false);
    // Junior / out-of-range grades show under every senior grade (no invented grade).
    expect(activityGradeMatchesOrUngraded({ educationLevel: "junior", grade: 1, subjects: [] }, 3)).toBe(true);
    expect(activityGradeMatchesOrUngraded({ educationLevel: "senior", grade: 5, subjects: [] }, 1)).toBe(true);
    expect(hubGradeMatchesOrUngraded({ formalScope: null }, 2)).toBe(true);
  });

  it("civics-only activities hide; mixed activities lose only the civics chip", () => {
    expect(isCivicsOnlyActivity({ subjects: [{ subject: "公民" }] })).toBe(true);
    expect(isCivicsOnlyActivity({ subjects: [{ subject: "公民" }, { subject: "英文" }] })).toBe(false);
    expect(isCivicsOnlyActivity({ subjects: [] })).toBe(false);
    expect(isCivicsOnlyActivity({ subjects: [{ subject: "英文" }] })).toBe(false);
    expect(visibleActivitySubjects([{ subject: "公民" }, { subject: "英文" }])).toEqual([{ subject: "英文" }]);
  });

  it("the hub opens on grade selection with a shareable ?grade= link", () => {
    const src = read("src/app/(app)/question-bank/page.tsx");
    expect(src).toContain("useSearchParams");
    expect(src).toContain("parseGradeParam");
    expect(src).toContain("question-bank?grade=${g}");
    expect(src).toContain("GRADE_CHOICES");
    expect(src).toContain("選擇年級");
  });

  it("hidden entries appear under no grade", () => {
    const src = read("src/app/(app)/question-bank/page.tsx");
    expect(src).not.toContain('"/previous-exams"');
    expect(src).not.toContain('"/ielts');
    expect(src).not.toContain('"/toeic');
    expect(src).not.toContain('"/weekly');
    expect(src).not.toContain('"/challenge');
    expect(src).not.toContain('"/online-pk');
    expect(src).not.toContain('href="/learning"');
  });

  it("empty grade+semester views show honest empty states", () => {
    const src = read("src/app/(app)/question-bank/page.tsx");
    expect(src).toContain("目前還沒有題目");
    expect(src).toContain("這個學期目前沒有開放的段考試卷");
    expect(src).not.toContain("段考衝刺活動");
  });
});

describe("semester split in the question bank (2026-12-12, Wei: 還要分上下學期)", () => {
  it("parses ?semester= strictly and labels semesters", () => {
    expect(parseSemesterParam("1")).toBe(1);
    expect(parseSemesterParam("2")).toBe(2);
    expect(parseSemesterParam(null)).toBeNull();
    expect(parseSemesterParam("3")).toBeNull();
    expect(parseSemesterParam("上學期")).toBeNull();
    expect(semesterLabel(1)).toBe("上學期");
    expect(semesterLabel(2)).toBe("下學期");
  });

  it("normalizes free-text activity semesters, unknown text means no semester", () => {
    expect(parseSemesterText("上學期")).toBe(1);
    expect(parseSemesterText("下學期")).toBe(2);
    expect(parseSemesterText("第一學期")).toBe(1);
    expect(parseSemesterText("第二學期")).toBe(2);
    expect(parseSemesterText("第1學期")).toBe(1);
    expect(parseSemesterText("第2學期")).toBe(2);
    expect(parseSemesterText("113-1")).toBe(1);
    expect(parseSemesterText("113-2")).toBe(2);
    expect(parseSemesterText("113上")).toBe(1);
    expect(parseSemesterText("113下")).toBe(2);
    expect(parseSemesterText("1")).toBe(1);
    expect(parseSemesterText("2")).toBe(2);
    expect(parseSemesterText("")).toBeNull();
    expect(parseSemesterText(null)).toBeNull();
    expect(parseSemesterText("寒假特訓")).toBeNull();
    expect(activitySemesterValue({ semester: "上學期" })).toBe(1);
    expect(activityMatchesSemester({ semester: "下學期" }, 2)).toBe(true);
    expect(activityMatchesSemester({ semester: "上學期" }, 2)).toBe(false);
    expect(activityMatchesSemester({ semester: "" }, 1)).toBe(false);
  });

  it("hubs read formalScope.semester when present (none do yet — see lib comment)", () => {
    expect(hubSemesterValue({ formalScope: { semester: 1 } })).toBe(1);
    expect(hubSemesterValue({ formalScope: { semester: 2 } })).toBe(2);
    expect(hubSemesterValue({ formalScope: { semester: "上學期" } })).toBe(1);
    expect(hubSemesterValue({ formalScope: { semester: 3 } })).toBeNull();
    expect(hubSemesterValue({ formalScope: null })).toBeNull();
    expect(hubSemesterValue({ formalScope: {} })).toBeNull();
    expect(hubMatchesSemester({ formalScope: { semester: 1 } }, 1)).toBe(true);
    expect(hubMatchesSemester({ formalScope: null }, 1)).toBe(false);
  });

  it("the hub flows grade → semester → entries with shareable params", () => {
    const src = read("src/app/(app)/question-bank/page.tsx");
    expect(src).toContain("先選年級、再選學期、再挑題目");
    expect(src).toContain("parseSemesterParam");
    expect(src).toContain("SEMESTER_CHOICES");
    expect(src).toContain("question-bank?grade=${grade}&semester=${s}");
    expect(src).toContain("選擇學期");
    expect(src).toContain("選擇年級");
    expect(src).toContain('aria-label="不分學期"');
    expect(src).toContain("沒有學期資料");
    expect(src).toContain("尚未標示學期");
  });

  it("semester views show honest empty states", () => {
    const src = read("src/app/(app)/question-bank/page.tsx");
    expect(src).toContain("這個學期目前沒有開放的段考試卷");
    expect(src).not.toContain("段考衝刺活動");
    expect(src).toContain("目前沒有不分學期的練習");
  });
});
