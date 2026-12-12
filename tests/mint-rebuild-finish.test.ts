import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

// 清新薄荷 rebuild finish: sidebar labels, closed-badge tone, zone active
// classes, and the Christmas server tokens must all be teal, not the old
// cyan/violet/amber identity colours.
describe("mint rebuild finish: sidebar labels", () => {
  it("desktop and mobile nav render labels for exam-prep items (vocab nav entry removed 2026-12-12)", () => {
    const shell = read("src/components/AppShell.tsx");
    expect(shell).not.toContain("isExamPrep || isExamVocabulary ? null");
    expect(shell).toContain('<span className="truncate">{item.label}</span>');
    // Nav-rename fix 2026-12-12: the mobile bottom-nav label wraps instead of
    // truncating (long labels like 今天想來點刷刷題 must render in full at 390px).
    expect(shell).toContain('<span className="max-w-full break-words text-center leading-[1.25]">{item.label}</span>');
    expect(shell).not.toContain('<span className="max-w-full truncate">{item.label}</span>');
    // Vocab hidden 2026-12-12 (Wei: 單字也是，先隱藏）: no vocab nav entry.
    expect(shell).not.toContain('label: "單字總匯三明治"');
    expect(shell).not.toContain('href: "/exam-vocabulary"');
  });

  it("PK is not a nav item any more (dead branch removed, fix batch 9)", () => {
    // The /pk + /english-reader nav branches were dead code (the routes were
    // never in the nav lists); fix batch 9 deleted them instead of reviving
    // them. PK rooms are still reachable from the exam-prep detail page.
    const shell = read("src/components/AppShell.tsx");
    expect(shell).not.toContain("pk-icon-beta.webp");
    expect(shell).not.toContain('name="duel"');
    expect(shell).not.toContain('item.href === "/pk"');
  });
});

describe("mint rebuild finish: closed badge tone", () => {
  it("exam-prep list marks closed activities muted, not rose", () => {
    const page = read("src/app/(app)/exam-prep/page.tsx");
    expect(page).toContain('closed: { label: "已關閉", tone: "muted" }');
  });

  it("exam-prep detail marks a closed activity muted, not rose", () => {
    const page = read("src/app/(app)/exam-prep/[id]/page.tsx");
    expect(page).toContain('activity.effectiveStatus === "closed" ? "muted" : "gold"');
    expect(page).not.toContain('"closed" ? "rose"');
  });
});

describe("mint rebuild finish: zone active classes are teal", () => {
  const TEAL_ACTIVE = "border-[#0e9f8a] bg-[#d9f2ee] text-[#0b7a6b]";
  const files = [
    "src/components/ZoneCategoryTabs.tsx",
    "src/components/ZoneBottomNav.tsx",
    "src/components/ZoneNotReady.tsx",
    "src/components/ReadingSection.tsx",
  ];

  it("every shared zone component uses the single teal active class", () => {
    for (const file of files) {
      const src = read(file);
      expect(src, file).toContain("d9f2ee");
      expect(src, file).not.toContain("#7cc7e8");
      expect(src, file).not.toContain("#ede9fe");
      expect(src, file).not.toContain("#8b5cf6");
      expect(src, file).not.toContain("#1cb0f6");
      expect(src, file).not.toContain("#6d28d9");
    }
    expect(read("src/components/ZoneCategoryTabs.tsx")).toContain(TEAL_ACTIVE);
    expect(read("src/components/ZoneNotReady.tsx")).toContain(TEAL_ACTIVE);
    expect(read("src/components/ZoneBottomNav.tsx")).toContain("rounded-full bg-[#d9f2ee] text-[#0b7a6b]");
    // ZoneAssistant no longer has a teal chip fallback: its avatar is the robot
    // NoviAvatar now (whole-site unify to assistant A); covered by
    // tests/novi-unify.test.ts.
    expect(read("src/components/ReadingSection.tsx")).toContain('const selectedRing = "border-[#0e9f8a] bg-[#d9f2ee]";');
  });

  it("zone pages use teal for the current-question card and picked options", () => {
    for (const file of ["src/app/(zones)/ielts/page.tsx", "src/app/(zones)/toeic/page.tsx"]) {
      const src = read(file);
      expect(src, file).toContain('border-[#0e9f8a] bg-[#d9f2ee] ring-2 ring-[#0e9f8a]');
      expect(src, file).toContain('border-[#0b7a6b] bg-[#0b7a6b] text-white');
      expect(src, file).toContain('<Badge tone="teal">播放中</Badge>');
      expect(src, file).not.toContain("#7cc7e8");
      expect(src, file).not.toContain("#ede9fe");
      expect(src, file).not.toContain("#8b5cf6");
      expect(src, file).not.toContain("#1cb0f6");
    }
  });
});
