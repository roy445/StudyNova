import { existsSync, readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

describe("remove achievement badges + dashboard chips + exam disclosure (2026-12-12, Wei)", () => {
  it("dashboard renders no achievement badge UI", () => {
    const src = read("src/app/(app)/dashboard/page.tsx");
    expect(src).not.toContain("AchievementBadges");
    expect(src).not.toContain("成就徽章");
    expect(src).not.toContain("全部徽章");
  });

  it("profile renders no achievement badge UI", () => {
    const src = read("src/app/(app)/profile/page.tsx");
    expect(src).not.toContain("AchievementBadges");
    expect(src).not.toContain("成就徽章");
  });

  it("the AchievementBadges component is gone", () => {
    expect(existsSync(resolve(root, "src/components/AchievementBadges.tsx"))).toBe(false);
  });

  it("dashboard renders none of the three status chips", () => {
    const src = read("src/app/(app)/dashboard/page.tsx");
    expect(src).not.toContain("今日狀態");
    expect(src).not.toContain("game-pill");
    expect(src).not.toContain("連勝");
    expect(src).not.toContain("Novi Lv.");
    expect(src).not.toContain("◆ {data.nova}");
  });

  it("dashboard hero CTAs survive, map is gone (Wei 2026-12-13: map removed, no over-deletion of the component)", () => {
    const src = read("src/app/(app)/dashboard/page.tsx");
    expect(src).toContain("開始刷題");
    expect(src).toContain("背單字");
    // The learning progress map was removed from the dashboard (it took
    // up too much space); the map component itself still exists for the
    // question bank, so this is not an over-deletion.
    expect(src).not.toContain("<LevelMap");
    expect(src).not.toContain("學習進度地圖");
    expect(existsSync(resolve(root, "src/components/LevelMap.tsx"))).toBe(true);
  });

  it("exam hub no longer shows the recording disclosure", () => {
    const src = read("src/app/(app)/exam-hubs/[id]/page.tsx");
    expect(src).not.toContain("正式題目會計時");
    expect(src).not.toContain("作答者和成績會記錄到管理員分析");
    expect(src).toContain("開始限時段考");
    // The abandon-exam confirm keeps its own consequence text ("ending
    // now means no record") — that is functional UX copy, not the removed
    // recording disclosure.
    expect(src).toContain("現在結束，這次測驗不會被記錄");
  });

  it("privacy policy carries the timed-exam recording disclosure", () => {
    const src = read("src/features/support/LegalDocument.tsx");
    expect(src).toContain("限時段考紀錄");
    expect(src).toContain("限時段考會記錄你的開始與完成時間、作答者與成績，僅供管理員分析學習情形使用");
  });

  it("seeded long-form privacy policy carries the same disclosure", () => {
    const src = read("src/server/seed.ts");
    expect(src).toContain("限時段考會記錄開始與完成時間、作答者與成績，僅供管理員分析學習情形使用");
  });

  it("functional Nova balance displays are kept", () => {
    // Header pill (AppShell) is the persistent balance display; the
    // profile stats row is the account overview. Neither is one of the
    // removed dashboard chips.
    const shell = read("src/components/AppShell.tsx");
    expect(shell).toContain('href="/profile?tab=nova"');
    const profile = read("src/app/(app)/profile/page.tsx");
    expect(profile).toContain('label="Nova"');
  });
});

describe("remove Novi level system (2026-12-12, Wei)", () => {
  it("no Novi level/XP renders on student surfaces", () => {
    const profile = read("src/app/(app)/profile/page.tsx");
    expect(profile).not.toContain("Lv.${");
    expect(profile).not.toContain('label="XP"');
    expect(profile).not.toContain("XP 紀錄");
    expect(profile).not.toContain("雙倍 Nova 與 XP");
    const shell = read("src/components/AppShell.tsx");
    expect(shell).not.toContain("Lv.{level}");
    expect(shell).not.toContain("Lv.");
    const pub = read("src/app/(public)/nova/[novaId]/page.tsx");
    expect(pub).not.toContain("Novi 等級");
    expect(pub).not.toContain('label="XP"');
    expect(pub).not.toContain("Lv.${");
    const challenge = read("src/app/(app)/challenge/page.tsx");
    expect(challenge).not.toContain("XP 排行");
    expect(challenge).not.toContain("Lv.{");
    expect(challenge).not.toContain("+{a.rewardXp}");
    const report = read("src/app/(app)/report/page.tsx");
    expect(report).not.toContain("Nova / XP");
    const weekly = read("src/app/(app)/weekly/page.tsx");
    expect(weekly).not.toContain("與 XP");
    expect(weekly).not.toContain("+XP");
  });

  it("reward toasts show Nova only", () => {
    expect(read("src/features/study/panels-b.tsx")).not.toContain("reward.xp");
    expect(read("src/features/study/panels-c.tsx")).not.toContain("reward.xp");
  });

  it("learning rewards no longer grant XP and never level up", () => {
    const eco = read("src/server/economy.ts");
    expect(eco).not.toContain("xp: number");
    expect(eco).not.toContain("levelUp");
    expect(eco).not.toContain("Novi 升級到");
    expect(eco).toContain("XP is no longer granted");
  });

  it("no level gate on shop purchases and no upgrade endpoint", () => {
    const routes = read("src/server/routes/economy-routes.ts");
    expect(routes).not.toContain("NOVA_ITEM_LEVEL");
    expect(routes).not.toContain("/novi/upgrade");
    expect(routes).not.toContain("NOVA_MAX_LEVEL");
    expect(routes).not.toContain("NOVA_XP_NOT_ENOUGH");
  });

  it("no grantLearningReward call site passes xp", () => {
    const files = [
      "src/server/economy.ts",
      "src/server/routes/chemistry-routes.ts",
      "src/server/routes/content-routes.ts",
      "src/server/routes/exam-vocabulary-routes.ts",
      "src/server/routes/learning-routes.ts",
      "src/server/routes/pk-routes.ts",
      "src/server/routes/quiz-routes.ts",
      "src/server/routes/social-routes.ts",
      "src/server/routes/weekly-routes.ts",
      "src/server/speaking.ts",
      "src/server/zone-pk.ts",
    ];
    for (const f of files) {
      const src = read(f);
      const chunks = src.split("grantLearningReward(").slice(1);
      for (const c of chunks) {
        if (c.trimStart().startsWith("params:")) continue; // the definition itself
        const end = c.indexOf("});");
        const call = end === -1 ? c : c.slice(0, end);
        // No xp argument in either form: `xp: 10` or shorthand `xp,`.
        expect(call).not.toMatch(/\bxp\s*[:,}]/);
      }
    }
  });

  it("admin level/XP displays are gone", () => {
    expect(read("src/app/admin/page.tsx")).not.toContain("Lv/XP");
    expect(read("src/app/admin/page.tsx")).not.toContain("基本 XP");
    expect(read("src/app/admin/ops/page.tsx")).not.toContain("Lv.${");
    expect(read("src/app/admin/ops/page.tsx")).not.toContain("XP 獎勵");
  });

  it("public profile API no longer returns level/xp", () => {
    const routes = read("src/server/routes/auth-routes.ts");
    const pub = routes.slice(routes.indexOf('"/users/:novaId/public"'), routes.indexOf('"/users/:novaId/public"') + 1500);
    expect(pub).not.toContain("assistantProfiles.level");
    expect(pub).not.toContain("assistantProfiles.xp");
  });
});

describe("rename 段考單字總複習 -> 單字總匯三明治 (2026-12-12, Wei)", () => {
  it("the old name appears nowhere user-facing", () => {
    expect(read("src/app/(app)/dashboard/page.tsx")).not.toContain("段考單字總複習");
    expect(read("src/features/study/exam-vocabulary-review-section.tsx")).not.toContain("段考單字總複習");
    expect(read("src/lib/exam-vocabulary-review.ts")).not.toContain("段考單字總複習");
  });

  it("the new name renders as the section heading", () => {
    const section = read("src/features/study/exam-vocabulary-review-section.tsx");
    expect(section).toContain("單字總匯三明治");
    expect(section).toContain('aria-label="單字總匯三明治"');
  });

  it("the nav bar lists vocab again (restored 2026-12-12, Wei: 單字總匯要留著）", () => {
    const shell = read("src/components/AppShell.tsx");
    expect(shell).toContain('label: "單字總匯三明治"');
    expect(shell).toContain('href: "/exam-vocabulary"');
    expect(shell).not.toContain("段考總單字");
  });

  it("the /exam-vocabulary page titles itself with the new name", () => {
    const page = read("src/app/(app)/exam-vocabulary/page.tsx");
    expect(page).toContain('title="單字總匯三明治"');
    expect(page).toContain('title="單字總匯三明治尚在準備中"');
    expect(page).not.toContain("英文段考總單字");
  });

  it("no student-facing surface still uses the old names", () => {
    for (const rel of [
      "src/app/(app)/vocabulary-overview/page.tsx",
      "src/features/study/exam-vocabulary-review-section.tsx",
      "src/lib/review-cards.ts",
    ]) {
      expect(read(rel)).not.toContain("英文段考總單字");
      expect(read(rel)).not.toContain("段考總單字");
    }
    expect(read("src/app/(app)/vocabulary-overview/page.tsx")).toContain("單字總匯三明治");
    expect(read("src/lib/review-cards.ts")).toContain("單字總匯三明治");
  });

  it("the bottom-nav label wraps instead of truncating (390px, long labels)", () => {
    const shell = read("src/components/AppShell.tsx");
    expect(shell).not.toContain('<span className="max-w-full truncate">{item.label}</span>');
    expect(shell).toContain("break-words text-center leading-[1.25]");
  });
});

describe("question-bank hub 題庫大雜燴 (2026-12-12, Wei)", () => {
  it("the hub page lists real practice entries with working links", () => {
    const page = read("src/app/(app)/question-bank/page.tsx");
    expect(page).toContain("/exam-hubs/available");
    expect(page).toContain("/exam-prep/available");
    // Vocab hidden 2026-12-12 (Wei: 單字也是，先隱藏）: no vocab fetch,
    // no vocab section, no vocab links in the question bank.
    expect(page).not.toContain("/exam-vocabulary/catalog");
    expect(page).toContain("段考試卷");
    expect(page).not.toContain("段考專區");
    expect(page).toContain("段考衝刺");
    expect(page).not.toContain("單字模擬考");
    expect(page).toContain("`/exam-hubs/${hub.id}`");
    expect(page).toContain("`/exam-prep/${activity.id}`");
    expect(page).not.toContain("`/exam-vocabulary?set=${set.id}`");
    expect(page).toContain("questionCount");
    // No invented content: counts come from the APIs, never hardcoded.
    // IELTS/TOEIC zones are named only in the exclusion comment — the hub
    // links to no zone page.
    expect(page).not.toContain('"/ielts');
    expect(page).not.toContain('"/toeic');
    expect(page).not.toContain("/ielts/");
    expect(page).not.toContain("/toeic/");
  });

  it("the nav has 題庫大雜燴 in the shared list (sidebar + bottom nav)", () => {
    const shell = read("src/components/AppShell.tsx");
    expect(shell).toContain('href: "/question-bank"');
    expect(shell).toContain("題庫大雜燴");
    expect(shell).toContain('icon: "archive"');
  });

  it("the bottom nav is a floating scrollable dock at 390px (Wei 2026-12-14)", () => {
    const shell = read("src/components/AppShell.tsx");
    // Supersedes the old fit-seven-items bar: 62px items intentionally do
    // not all fit at 390px, so the next item peeks at the right edge and
    // fade/chevron/progress hints show there is more to scroll.
    expect(shell).toContain("floating-bottom-nav fixed inset-x-3");
    expect(shell).toContain("w-[62px] shrink-0 snap-start");
    expect(shell).toContain("overflow-x-auto");
    expect(shell).toContain("text-[10px]");
    expect(shell).toContain("mobile-nav-hint-right");
    // Tap targets stay 52px tall (smaller dock, Wei 2026-12-14).
    expect(shell).toContain("min-h-[52px]");
  });
});

describe("hide 線上學習 again (pivot 2026-12-12, Wei — reversal of the reconnect)", () => {
  it("the nav has no 線上學習 entry in the shared list (sidebar + bottom nav)", () => {
    const shell = read("src/components/AppShell.tsx");
    expect(shell).not.toContain('href: "/learning"');
    expect(shell).not.toContain('{ href: "/learning", label: "線上學習"');
  });

  it("the /learning route itself is untouched (hidden, not deleted)", () => {
    // The page has no admin/role gate and no center-control check; the
    // video routes are auth:"user", not admin. Only the entry points were removed.
    const page = read("src/app/(app)/learning/page.tsx");
    expect(page).not.toContain("isAdmin");
    expect(page).not.toContain("center-control");
    const videoRoutes = read("src/server/routes/video-learning-routes.ts");
    expect(videoRoutes).toContain('path: "/learning/videos", auth: "user"');
    expect(videoRoutes).toContain('path: "/learning/videos/:id/access", auth: "user"');
    expect(videoRoutes).toContain('path: "/learning/videos/:id/stream", auth: "user"');
    // Admin management stays admin-only.
    expect(videoRoutes).toContain('path: "/admin/learning/videos", auth: "admin"');
  });

  it("功能總覽 and the guest landing no longer list 線上學習", () => {
    const features = read("src/app/(app)/features/page.tsx");
    expect(features).not.toContain('href: "/learning"');
    expect(features).not.toContain("線上學習");
    const landing = read("src/app/LandingPageClient.tsx");
    expect(landing).not.toContain('id: "online-learning"');
    expect(landing).not.toContain("線上學習");
    expect(landing).not.toContain("/login?next=%2Flearning");
    // The guest heading counts three features again (vocab restored 2026-12-12).
    expect(landing).toContain("先專注這三件事");
  });
});

describe("learning videos stay but hidden (2026-12-12, Wei)", () => {
  it("the /learning video section is behind a flag, not deleted", () => {
    const page = read("src/app/(app)/learning/page.tsx");
    expect(page).toContain("const SHOW_LEARNING_VIDEOS = false");
    expect(page).toContain("SHOW_LEARNING_VIDEOS && (");
    expect(page).toContain("SHOW_LEARNING_VIDEOS && selected");
    // The video data, redeem flow and player code are all still there.
    expect(page).toContain("/learning/videos");
    expect(page).toContain("兌換並觀看");
    expect(page).toContain("段考限時重點整理講解影片");
    // The video section renders only inside the hidden conditional block.
    expect(page.indexOf("段考限時重點整理講解影片")).toBeGreaterThan(page.indexOf("SHOW_LEARNING_VIDEOS && ("));
    expect(page.indexOf("Video Learning")).toBeGreaterThan(page.indexOf("SHOW_LEARNING_VIDEOS && ("));
  });

  it("no student surface advertises videos", () => {
    expect(read("src/app/(app)/features/page.tsx")).not.toContain("影片");
    const landing = read("src/app/LandingPageClient.tsx");
    expect(landing).not.toContain("影片課程");
    expect(landing).not.toContain("試看碼免費看");
    // The video APIs and admin management are untouched.
    const videoRoutes = read("src/server/routes/video-learning-routes.ts");
    expect(videoRoutes).toContain('path: "/learning/videos/:id/redeem"');
    expect(videoRoutes).toContain('path: "/admin/learning/videos"');
  });
});
