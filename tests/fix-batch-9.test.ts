import { describe, expect, it } from "vitest";
import { existsSync, readFileSync, readdirSync } from "node:fs";
import { join } from "node:path";

const root = process.cwd();
const read = (rel: string) => readFileSync(join(root, rel), "utf8");
const exists = (rel: string) => existsSync(join(root, rel));

/**
 * Fix batch 9 (2026-12-11, Wei approved 14:41): homepage declutter, whole
 * festival theme system deleted, nav redo, avatar menu fix + upload wiring,
 * distinct 記憶卡 style, Novi on memory surfaces, teal PDFs, gamified motion.
 * String-assertion style, like the other batch tests in this repo.
 */

describe("theme system deleted (item 2)", () => {
  it("theme files are gone", () => {
    for (const rel of [
      "src/server/festival.ts",
      "src/components/ThemeLayer.tsx",
      "src/components/FestivalBanner.tsx",
      "src/components/ChristmasEventLayer.tsx",
      "src/lib/festival-client.ts",
      "src/lib/snowflakes.ts",
      "src/app/admin/themes/page.tsx",
    ]) {
      expect(exists(rel), rel).toBe(false);
    }
  });

  it("no theme code path remains reachable", () => {
    expect(read("src/app/providers.tsx")).not.toContain("ThemeLayer");
    expect(read("src/components/AppShell.tsx")).not.toContain("FestivalBanner");
    expect(read("src/app/admin/nav-sections.ts")).not.toContain("/admin/themes");
    expect(read("src/server/routes/system-routes.ts")).not.toContain("/theme/active");
    expect(read("src/server/routes/system-routes.ts")).not.toContain("/theme/christmas");
    expect(read("src/server/routes/economy-routes.ts")).not.toContain("christmas/reindeer");
    expect(read("src/app/admin/preview/page.tsx")).not.toContain("previewFestival");
    expect(read("src/lib/preview-presets.ts")).not.toContain("previewFestival");
  });

  it("globals.css has no festival selectors or Christmas CSS left", () => {
    const css = read("src/app/globals.css");
    expect(css).not.toContain("data-festival");
    expect(css.toLowerCase()).not.toContain("christmas");
    expect(css).not.toContain("snowflake");
    expect(css).not.toContain("festival-banner");
    // The original style is the only style: no festival token overrides.
    expect(css).not.toContain("--festival-primary");
  });

  it("gift events are untouched by the theme deletion", () => {
    expect(exists("src/server/giftbox.ts")).toBe(true);
    expect(exists("src/components/GiftEventPopup.tsx")).toBe(true);
    expect(exists("src/components/GiftRain.tsx")).toBe(true);
    expect(exists("src/app/admin/giftbox/page.tsx")).toBe(true);
    expect(read("src/components/AppShell.tsx")).toContain("GiftEventPopup");
    expect(read("src/components/AppShell.tsx")).toContain("GiftRain");
  });
});

describe("account menu regression (item 4)", () => {
  it("no unguarded position rule targets .glass anywhere in globals.css", () => {
    // Root cause of the 2026-12-05 and 2026-12-11 menu breaks: an unlayered
    // `position:` rule on `.glass` beats Tailwind's `absolute` on the menu.
    // The theme deletion removed the offending rule; this locks the invariant.
    const css = read("src/app/globals.css");
    for (const match of css.matchAll(/([^\n{}]*\.glass[^\n{]*)\{([^}]*)\}/g)) {
      const declarations = match[2];
      if (/position\s*:/.test(declarations)) {
        expect(match[1]).toContain(":not(.absolute)");
      }
    }
    expect(css).not.toContain("position: static");
  });

  it("the menu keeps its absolute positioning inside a relative wrapper", () => {
    const shell = read("src/components/AppShell.tsx");
    expect(shell).toContain('className="glass anim-pop absolute right-0');
    expect(shell).toContain('ref={accountMenuRef}');
  });

  it("the menu closes on outside click and on Escape", () => {
    const shell = read("src/components/AppShell.tsx");
    expect(shell).toContain('document.addEventListener("mousedown", onPointerDown)');
    expect(shell).toContain('document.addEventListener("keydown", onKeyDown)');
    expect(shell).toContain('event.key === "Escape"');
    expect(shell).toContain("accountMenuRef.current.contains(event.target as Node)");
  });
});

describe("avatar upload wiring (item 5)", () => {
  it("the header trigger renders the uploaded avatar via UserAvatar", () => {
    const shell = read("src/components/AppShell.tsx");
    expect(shell).toContain("UserAvatar");
    expect(shell).toContain("avatarSeed={user.avatarSeed}");
    expect(shell).toContain('size={24}');
  });

  it("the account menu has a 更換頭像 entry that uploads and refreshes the shell", () => {
    const shell = read("src/components/AppShell.tsx");
    expect(shell).toContain("更換頭像");
    expect(shell).toContain('apiPost("/account/avatar", form)');
    expect(shell).toContain("router.refresh()");
    expect(shell).toContain("prepareAvatarImage");
    // The profile page shares the same helper — one implementation, two entries.
    expect(read("src/lib/avatar-upload.ts")).toContain("prepareAvatarImage");
    expect(read("src/app/(app)/profile/page.tsx")).toContain('from "@/lib/avatar-upload"');
  });

  it("no new avatar endpoint or migration was introduced", () => {
    expect(read("src/server/routes/auth-routes.ts")).toContain('"/account/avatar"');
    // The shell reuses the existing endpoint; it does not define its own.
    expect(read("src/components/AppShell.tsx")).not.toContain("/account/avatar/:");
  });
});

describe("nav redo (item 3)", () => {
  it("sidebar and mobile nav share one builder with only the visible items", () => {
    const shell = read("src/components/AppShell.tsx");
    expect(shell).toContain("buildStudentNav");
    expect(shell.match(/buildStudentNav\(/g)?.length).toBeGreaterThanOrEqual(2);
    expect(shell).not.toContain("ROTATING_NEW_FEATURES");
    expect(shell).not.toContain("rotatingFeatureIndex");
    expect(shell).not.toContain("SIDE_NAV");
    expect(shell).not.toContain("isPk");
    expect(shell).not.toContain("isEnglishReader");
    // Dead nav branches only: the routes still exist in the reserved area
    // (FEATURE_BY_PATH may still name them), but no nav
    // item or branch renders them any more.
    expect(shell).not.toContain('item.href === "/pk"');
    expect(shell).not.toContain('item.href === "/english-reader"');
    expect(shell).not.toContain("pk-nav-item");
    expect(shell).not.toContain("english-reader-nav-item");
  });

  it("nav items use one icon treatment and a clear active state", () => {
    const shell = read("src/components/AppShell.tsx");
    expect(shell).not.toContain("exam-prep-icon.png");
    expect(shell).not.toContain("exam-vocabulary-icon.png");
    expect(shell).toContain('aria-current={active ? "page" : undefined}');
    // The presence pill is gone from the mobile header.
    expect(shell).not.toContain("人在線");
    expect(shell).not.toContain("/pk/presence/summary");
  });
});

describe("dashboard declutter (item 1)", () => {
  it("the 公民 hub is presented nowhere on the dashboard (pivot 2026-12-12: civics hidden)", () => {
    const dashboard = read("src/app/(app)/dashboard/page.tsx");
    expect(dashboard).not.toContain('aria-label="科目複習"');
    expect(dashboard).not.toContain('aria-label="今日推薦練習"');
    expect(dashboard).not.toContain("grid-cols-3");
    expect(dashboard).not.toContain("lg:grid-cols-2");
    // Wei 2026-12-13 removed the progress map from the dashboard entirely,
    // so the dashboard no longer renders LevelMap at all.
    expect(dashboard).not.toContain("LevelMap");
    // Pivot 2026-12-12 (Wei: 全心全力做英文): the recommendation line is
    // gone and the dashboard never looks up the civics hub.
    expect(dashboard).not.toContain("今天不如來刷點");
    expect(dashboard).not.toContain("formalScope.subject");
    expect(dashboard).not.toContain("civicsHub");
  });

  it("there is only one Novi banner on the dashboard", () => {
    const dashboard = read("src/app/(app)/dashboard/page.tsx");
    expect(dashboard.match(/game-novi-banner/g)?.length).toBe(1);
    expect(dashboard).not.toContain("Novi 助理");
    // The single LOGO loading moment is kept.
    expect(dashboard).toContain("LogoLoading");
  });

  it("the per-page guidance banner and the usage-guide modal are both gone (Wei 2026-12-13)", () => {
    const shell = read("src/components/AppShell.tsx");
    expect(shell).not.toContain("FEATURE_GUIDANCE[featureKey].title}：");
    expect(shell).not.toContain("FEATURE_GUIDANCE");
    expect(shell).not.toContain("FEATURE_STEPS");
    expect(shell).not.toContain("usageGuideOpen");
    expect(shell).not.toContain("sn-feature-guide-seen");
  });
});

describe("memory card vs vocab card (items 6 + 7)", () => {
  it("the flashcard has a variant prop and the two variants differ decoratively", () => {
    const card = read("src/components/ExamVocabularyFlashcard.tsx");
    expect(card).toContain('variant?: "vocab" | "memory"');
    expect(card).toContain("data-variant={variant}");
    expect(card).toContain("flashcard-memory-sticker");
    expect(card).toContain("flashcard-memory-novi");
    // Flip wiring is identical for both variants.
    expect(card).toContain("rotateY(180deg)");
    expect(card).toContain("preserve-3d");
    expect(card).toContain("onFlip");
  });

  it("Novi helps on memory surfaces: exam-vocab memory mode and MemoryCard", () => {
    const page = read("src/app/(app)/exam-vocabulary/page.tsx");
    expect(page).toContain("Novi 在這裡");
    expect(page).toContain("問 Novi");
    const memory = read("src/components/MemoryCard.tsx");
    expect(memory).toContain("NoviAvatar");
    expect(memory).toContain("Novi 在這裡");
    expect(memory).toContain('href="/ai"');
  });
});

describe("PDF style is clean teal (item 8)", () => {
  it("AI artifact PDF uses teal headings and a teal title rule", () => {
    const render = read("src/server/ai-artifact-render.ts");
    expect(render).toContain("rgb(0.043, 0.478, 0.42)");
    expect(render).toContain("rgb(0.055, 0.624, 0.541)");
    // The yellow highlighter is the documented standard — it stays.
    expect(render).toContain("rgb(1, 0.953, 0.651)");
  });

  it("exam-vocab table PDF uses a teal header and mint zebra rows", () => {
    const routes = read("src/server/routes/exam-vocabulary-routes.ts");
    expect(routes).toContain("rgb(0.055, 0.624, 0.541)");
    expect(routes).toContain("rgb(0.96, 0.99, 0.98)");
    expect(routes).not.toContain("rgb(0.08, 0.25, 0.42)");
  });

  it("export PDF uses a teal title and mint row cards", () => {
    const routes = read("src/server/routes/export-routes.ts");
    expect(routes).toContain("rgb(0.043, 0.478, 0.42)");
    expect(routes).toContain("rgb(0.79, 0.88, 0.86)");
  });

  it("speaking print styles and cards use teal", () => {
    const css = read("src/app/globals.css");
    expect(css).toContain(".learning-handout .handout-cover { border-bottom: 3px solid #0e9f8a;");
    expect(css).toContain(".learning-handout th { background: #d9f2ee; color: #0b7a6b; }");
    const speaking = read("src/components/SpeakingPractice.tsx");
    expect(speaking).toContain('border-t-[#0e9f8a]');
  });
});

describe("animations (item 9)", () => {
  it("new motion exists: stickers, Novi bob, level nodes, streak flame, nav press (dashboard hero Novi is static — Wei 2026-12-11 22:00)", () => {
    const css = read("src/app/globals.css");
    for (const needle of [
      "flashcard-sticker-wiggle",
      "novi-peek-bob",
      "novi-hero-bob",
      "level-node-pop",
      "streak-flame-flicker",
      ".flashcard-memory-sticker",
      ".level-node",
      ".app-nav-link",
      ".game-card:hover",
    ]) {
      expect(css, needle).toContain(needle);
    }
    expect(read("src/components/LevelMap.tsx")).toContain("level-node");
    // Dashboard hero Novi no longer bobs (Wei 2026-12-11 22:00: homepage Novi stays still);
    // the bob keyframes stay for the surfaces that still use them.
    expect(read("src/app/(app)/dashboard/page.tsx")).not.toContain("novi-hero-bob");
    expect(read("src/app/(app)/exam-vocabulary/page.tsx")).toContain("novi-hero-bob");
    expect(read("src/components/MemoryCard.tsx")).toContain("novi-hero-bob");
    // The dashboard streak chip (with its flame) is gone (Wei 2026-12-12);
    // the streak-flame keyframes/class stay in CSS for when a streak
    // display returns.
    expect(read("src/app/(app)/dashboard/page.tsx")).not.toContain("streak-flame");
    expect(css).toContain(".streak-flame");
  });

  it("new animations respect prefers-reduced-motion", () => {
    const css = read("src/app/globals.css");
    // The global kill-switch (unchanged) plus an explicit block for the new classes.
    expect(css).toContain("@media (prefers-reduced-motion: reduce)");
    expect(css).toContain(".flashcard-memory-sticker, .flashcard-memory-novi, .novi-hero-bob,");
    expect(css).toContain("animation-duration: 0.001ms !important");
  });

  it("the entry intro and the single LOGO loading moment are untouched", () => {
    expect(read("src/components/ZoneIntro.tsx")).toContain("950");
    expect(read("src/app/(app)/dashboard/page.tsx")).toContain("LogoLoading");
    // Dashboard still has no grey skeleton wave of its own (the shared
    // .skeleton class still exists for modals/search — that is not this page).
    const dashboard = read("src/app/(app)/dashboard/page.tsx");
    expect(dashboard).not.toContain("Skeleton");
  });
});
