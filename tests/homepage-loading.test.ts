import { describe, expect, it } from "vitest";
import { existsSync, readFileSync } from "node:fs";
import { resolve } from "node:path";
import {
  isCatalogReady,
  summarizeSetProgress,
  type ExamVocabCatalog,
  type ExamVocabProgress,
} from "@/lib/exam-vocabulary-review";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

/**
 * Homepage loading fix (2026-12-11): the dashboard entry used to show a
 * whole-page grey skeleton gated on one slow DB call, then 3–4 more
 * skeleton waves, while the same endpoints were fetched 2–3 times and
 * the shell kept polling, heartbeating and popping modals at 0–120ms.
 * These tests pin the fixed shape: a trimmed /dashboard, one branded
 * LOGO loading moment, catalog+progress in one call, shell data shared
 * through context, and a quiet shell on entry.
 */
describe("GET /dashboard is trimmed to what the dashboard shows", () => {
  const source = read("src/server/routes/learning-routes.ts");
  const start = source.indexOf('path: "/dashboard",');
  const end = source.indexOf("/* ------------------------------------------------------- grades */", start);
  const handler = source.slice(start, end);

  it("no longer fetches the removed features (tasks, grades, exams, countdowns, plan, weekly, activities)", () => {
    expect(handler).not.toContain("ensureDailyTasks");
    expect(handler).not.toContain("buildPlan(");
    expect(handler).not.toContain("subjectStats(");
    expect(handler).not.toContain("buildNoviAdvice(");
    expect(handler).not.toContain("bumpAchievement");
    expect(handler).not.toContain("recentGrades");
    expect(handler).not.toContain("upcomingExams");
    expect(handler).not.toContain("countdowns");
    expect(handler).not.toContain("weeklyTask");
    expect(handler).not.toContain("openWeek");
    expect(handler).not.toContain("unreadCount");
  });

  it("parallelizes the remaining queries and returns only the shown fields", () => {
    expect(handler).toContain("Promise.all");
    expect(handler).toContain("streakDays(user.userId)");
    expect(handler).toContain("dueWrong");
    expect(handler).toContain("announcements: anns");
    expect(handler).toContain("nova:");
    expect(handler).toContain("novi:");
  });

  it("keeps the announcements query shape (pinned first, audience-filtered, fetch 50 then slice 20)", () => {
    expect(handler).toContain("const annRows = await db");
    expect(handler).toContain('eq(announcements.status, "published")');
    expect(handler).toContain("desc(announcements.pinned)");
    expect(handler).toContain(".limit(50)");
    expect(handler).toContain("filterAnnouncementsForViewer(annRows");
    expect(handler).not.toContain("showHome");
  });
});

describe("one branded loading moment, no grey skeleton grids on the dashboard", () => {
  it("loading.tsx is the LOGO moment, not a skeleton grid", () => {
    const loading = read("src/app/loading.tsx");
    expect(loading).toContain("LogoLoading");
    expect(loading).not.toContain("Skeleton");
  });

  it("the dashboard page shows the LOGO moment once, with no page-level skeleton gate", () => {
    const page = read("src/app/(app)/dashboard/page.tsx");
    expect(page).toContain("LogoLoading");
    expect(page).toContain("dashboard.loading && !data");
    expect(page).not.toContain("Skeleton");
    expect(page).not.toContain("setInterval");
    // The static hero and its real data are unchanged.
    expect(page).toContain('aria-label="今日主行動"');
    expect(page).toContain("topAnnouncements");
    expect(page).toContain('href="/question-bank"');
  });

  it("the vocab section loads in one state and never shows a per-set sync text", () => {
    const section = read("src/features/study/exam-vocabulary-review-section.tsx");
    expect(section).not.toContain("Skeleton");
    expect(section).not.toContain("/progress");
    expect(section).not.toContain("複習進度同步中");
    expect(section).toContain("set.progress");
  });

  it("WordsPanel no longer shows a full-card skeleton while daily words load", () => {
    const panels = read("src/features/study/panels-c.tsx");
    expect(panels).toContain("LogoLoading");
    expect(panels).not.toContain('<Card title="▤ 每日單字"><Skeleton');
  });
});

describe("vocab catalog carries per-set progress in one round-trip", () => {
  it("the catalog handler computes FSRS progress per set from reviewItems", () => {
    const routes = read("src/server/routes/exam-vocabulary-routes.ts");
    const start = routes.indexOf('path: "/exam-vocabulary/catalog"');
    const end = routes.indexOf('path: "/exam-vocabulary/:id"', start);
    const handler = routes.slice(start, end);
    expect(handler).toContain("reviewItems");
    expect(handler).toContain("summarizeSetProgress");
    expect(handler).toContain("inArray(reviewItems.contentId, ids)");
  });

  it("the per-set progress endpoint still exists for the vocab page and zones", () => {
    const routes = read("src/server/routes/exam-vocabulary-routes.ts");
    expect(routes).toContain('path: "/exam-vocabulary/:id/progress"');
  });

  it("catalog sets carry a progress summary the rows render directly", () => {
    const catalog: ExamVocabCatalog = {
      enabled: true,
      totalItems: 302,
      sets: [
        {
          id: "11111111-1111-1111-1111-111111111111",
          title: "高一一段英文單字（總）",
          description: "",
          examLabel: "高一一段",
          itemCount: 302,
          unitCount: 3,
          progress: { reviewed: 30, total: 302, due: 272, mistakes: 2, percent: 10 },
        },
      ],
    };
    expect(isCatalogReady(catalog)).toBe(true);
    expect(catalog.sets[0].progress?.percent).toBe(10);
  });

  it("the server-side summary math matches the client helper", () => {
    const progress: ExamVocabProgress = {
      progress: {
        a: { dueAt: null, state: "review", reps: 1, lapses: 0, lastRating: "good", lastReviewedAt: null },
        b: { dueAt: null, state: "review", reps: 2, lapses: 1, lastRating: "again", lastReviewedAt: null },
      },
      dueCount: 300,
    };
    expect(summarizeSetProgress(progress, 302)).toEqual({ reviewed: 2, total: 302, due: 300, mistakes: 1, percent: 1 });
  });
});

describe("shell data is fetched once and shared, not refetched per page", () => {
  it("AppShell provides its summary / exam-prep / catalog through context", () => {
    const shell = read("src/components/AppShell.tsx");
    expect(shell).toContain("ShellDataContext.Provider");
    expect(shell).toContain("const summary = useApi");
    expect(shell).toContain("summary.data?.nova");
    // dueWrong went with the Novi dock panel's 最近錯題 chip (Wei 2026-12-12);
    // the summary fetch stays for the header Nova pill.
    expect(shell).not.toContain("summary.data?.dueWrong");
  });

  it("the dashboard page reads the shared data with a fallback; the vocab section fetches its own catalog now", () => {
    const page = read("src/app/(app)/dashboard/page.tsx");
    expect(page).toContain("useShellData()");
    expect(page).toContain('shell ? null : "/dashboard"');
    expect(page).toContain('shell ? null : "/exam-prep/available"');
    // Vocab hidden 2026-12-12 (Wei: 單字也是，先隱藏）: the vocab catalog is
    // no longer shared through ShellData, so the review section fetches its
    // own catalog (it is still used by /review).
    const section = read("src/features/study/exam-vocabulary-review-section.tsx");
    expect(section).not.toContain("useShellData()");
    expect(section).toContain('useApi<ExamVocabCatalog>("/exam-vocabulary/catalog")');
  });

  it("WordsPanel fetches /quotas lazily on the AI-tip tap, not on entry", () => {
    const panels = read("src/features/study/panels-c.tsx");
    // Scope to WordsPanel (VoicePanel below still needs its own quotas
    // call for the speech feature — it is not on the dashboard).
    const start = panels.indexOf("export function WordsPanel");
    const end = panels.indexOf("export function MyVocabularyPanel", start);
    const wordsPanel = panels.slice(start, end);
    expect(wordsPanel).not.toContain('useApi<{ quotas: Array<{ feature: string; novaCost: number }> }>("/quotas")');
    expect(wordsPanel).toContain('apiGet<{ quotas: Array<{ feature: string; novaCost: number }> }>("/quotas")');
  });

  it("the GET cache + silent-refetch throttle keep entry data for 60s", () => {
    const api = read("src/lib/api.ts");
    expect(api).toContain("GET_CACHE_TTL_MS = 60_000");
    expect(api).toContain("60_000) return;");
    expect(api).toContain("() => load(false, true)");
  });
});

describe("the shell stays quiet on entry", () => {
  it("gift surfaces and the sync loop wait for idle / a later cadence (presence pill removed 2026-12-11)", () => {
    const shell = read("src/components/AppShell.tsx");
    expect(shell).toContain("{shellReady && <GiftRain />}");
    expect(shell).toContain("{shellReady && <GiftEventPopup />}");
    // The header presence pill was removed in fix batch 9 (nav redo), so the
    // shell no longer fetches the online-presence summary at all.
    expect(shell).not.toContain('"/pk/presence/summary"');
    expect(shell).toContain("setTimeout(sync, 120_000)");
    expect(shell).toContain("setTimeout(() => { started = true; heartbeat(); }, 10_000)");
  });

  it("install guide never pops at 0–120ms on first entry; the usage guide is gone (Wei 2026-12-13)", () => {
    const shell = read("src/components/AppShell.tsx");
    expect(shell).toContain("sn-visit-count");
    expect(shell).toContain("visits >= 2");
    expect(shell).toContain("window.setTimeout(() => setInstallGuideOpen(true), 5_000)");
    expect(shell).not.toContain("setInstallGuideOpen(true), 0)");
    // The usage-guide modal is gone entirely: no trigger, no chain from the
    // install guide, no modal. The install guide no longer opens it on close.
    expect(shell).not.toContain("setUsageGuideOpen");
    expect(shell).not.toContain("FEATURE_GUIDANCE");
    expect(shell).not.toContain("FEATURE_STEPS");
    expect(shell).not.toContain("sn-feature-guide-seen");
    expect(shell).not.toContain("sn-usage-guide-seen");
  });

  it("the service-worker update check waits for idle", () => {
    const shell = read("src/components/AppShell.tsx");
    expect(shell).toContain("onIdle(() => {");
    expect(shell).toContain("navigator.serviceWorker.register");
  });

  it("GiftRain and customization fetches wait for idle too (ThemeLayer is deleted)", () => {
    expect(read("src/components/GiftRain.tsx")).toContain("onIdle");
    expect(existsSync(resolve(root, "src", "components", "ThemeLayer.tsx"))).toBe(false);
    expect(read("src/components/CustomizationRuntime.tsx")).toContain("onIdle");
  });

  it("analytics, maintenance notice, gift popup and usage-rules modal are kept, only deferred", () => {
    const shell = read("src/components/AppShell.tsx");
    expect(shell).toContain('trackAnalytics("session_start"');
    expect(shell).toContain("<MaintenanceNotice state={maintenance} />");
    expect(shell).toContain("GiftEventPopup");
    expect(shell).toContain('"/auth/usage-rules"');
  });
});

describe("guest landing: no change needed to the session check", () => {
  it("getSession returns before any DB query when there is no session cookie", () => {
    const auth = read("src/server/auth.ts");
    const fn = auth.slice(auth.indexOf("export async function getSession()"));
    const earlyReturn = fn.indexOf("if (!token) return null;");
    const firstDb = fn.indexOf("await db");
    expect(earlyReturn).toBeGreaterThan(-1);
    expect(firstDb).toBeGreaterThan(-1);
    expect(earlyReturn).toBeLessThan(firstDb);
  });
});
