import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

/**
 * Novi + cute flashcards + rename (Wei 2026-12-10):
 * - 段考衝刺專區 is displayed as 「今天想來點刷刷題」 everywhere
 *   student-facing; routes (/exam-prep, /exam-hubs) unchanged.
 * - Dashboard 今日推薦練習 showed 「今天不如來刷點{subject}，範圍 {scope}」
 *   from real hub data only (formalScope.subject + units/chapters) — removed
 *   by the 2026-12-12 pivot (civics hidden; the dashboard never names a hub).
 * - Novi is the little-robot mascot (style A) at /brand/novi-stellar-avatar.png;
 *   the chat room (/ai) and floating panel are teal-redesigned, AI logic untouched.
 * - ExamVocabularyFlashcard is variant-split (fix batch 9, 2026-12-11):
 *   `memory` is the cute style-B card (mint, peeking Novi, stickers, pill
 *   hints); `vocab` is clean and simple (white/mint, no stickers, no Novi).
 *   Flip behavior and data wiring unchanged.
 */
describe("rename: 段考衝刺專區 -> 今天想來點刷刷題 (display only)", () => {
  it("student-facing surfaces show the new name", () => {
    expect(read("src/app/(app)/exam-prep/page.tsx")).toContain("今天想來點刷刷題");
    expect(read("src/components/AppShell.tsx")).toContain("今天想來點刷刷題");
    expect(read("src/app/(app)/exam-prep/[id]/page.tsx")).toContain("今天想來點刷刷題");
    expect(read("src/app/(app)/exam-hubs/[id]/page.tsx")).toContain("今天想來點刷刷題");
  });

  it("the old zone name is gone from student-facing surfaces", () => {
    for (const rel of [
      "src/app/(app)/exam-prep/page.tsx",
      "src/components/AppShell.tsx",
      "src/app/(app)/dashboard/page.tsx",
      "src/app/(app)/features/page.tsx",
    ]) {
      expect(read(rel)).not.toContain("段考衝刺中心");
      expect(read(rel)).not.toContain("段考衝刺專區");
    }
  });

  it("routes are unchanged", () => {
    expect(read("src/components/AppShell.tsx")).toContain('"/exam-prep"');
    // The /exam-hubs route still exists and is still used by the question
    // bank (Wei 2026-12-13 removed the progress map from the dashboard, so
    // the dashboard no longer fetches /exam-hubs/available itself — the
    // route is unchanged, only the dashboard stopped calling it).
    expect(read("src/app/(app)/question-bank/page.tsx")).toContain("/exam-hubs/available");
    expect(read("src/app/(app)/question-bank/page.tsx")).toContain("`/exam-hubs/${hub.id}`");
  });
});

describe("dashboard recommendation: removed by the 2026-12-12 pivot", () => {
  it("the dashboard has no recommendation line and never looks up a hub's scope", () => {
    const dashboard = read("src/app/(app)/dashboard/page.tsx");
    expect(dashboard).not.toContain("今天不如來刷點");
    expect(dashboard).not.toContain("formalScope.subject");
    expect(dashboard).not.toContain("formalScope.units");
    expect(dashboard).not.toContain("formalScope.chapters");
    expect(dashboard).not.toContain("compressScope");
    expect(dashboard).not.toContain("civicsHub");
  });

  it("never hardcodes a subject or scope as a fallback", () => {
    const dashboard = read("src/app/(app)/dashboard/page.tsx");
    expect(dashboard).not.toContain("今天不如來刷點公民，範圍 B1L2、L5、L6、L7");
  });
});

describe("Novi style A: mascot + teal chat room (UI only)", () => {
  it("NoviAvatar resolves to the single public avatar path", () => {
    expect(read("src/components/brand.tsx")).toContain("/brand/novi-stellar-avatar.png");
  });

  it("chat room has quick suggestions and a real typing indicator", () => {
    const aiPage = read("src/app/(app)/ai/page.tsx");
    expect(aiPage).toContain("QUICK_SUGGESTIONS");
    expect(aiPage).toContain("正在回覆");
    expect(aiPage).toContain("novi-typing-dot");
  });

  it("floating panel uses the Novi fab styling", () => {
    expect(read("src/app/globals.css")).toContain(".novi-fab");
    // The FAB moved into its own component (Wei 2026-12-13 13:14: the button
    // opens the floating chat directly); AppShell renders that component.
    expect(read("src/components/NoviFloatingChat.tsx")).toContain("novi-fab");
    expect(read("src/components/AppShell.tsx")).toContain("NoviFloatingChat");
  });
});

describe("cute flashcard style B (memory variant only): visual only, flip intact", () => {
  it("memory variant shows the peeking Novi mascot and keeps its flip API", () => {
    const card = read("src/components/ExamVocabularyFlashcard.tsx");
    expect(card).toContain('variant?: "vocab" | "memory"');
    expect(card).toContain("/brand/novi-stellar-avatar.png");
    expect(card).toContain("flipped");
    expect(card).toContain("onFlip");
    expect(card).toContain("rotateY(180deg)");
    expect(card).toContain("preserve-3d");
  });

  it("vocab variant is clean: no stickers, no Novi — the two modes look different", () => {
    const card = read("src/components/ExamVocabularyFlashcard.tsx");
    // Stickers + Novi render only behind the isMemory branch.
    expect(card).toContain("isMemory");
    expect(card).toContain("flashcard-memory-sticker");
    expect(card).toContain("flashcard-memory-novi");
    // The exam-vocab page passes the variant from the mode.
    const page = read("src/app/(app)/exam-vocabulary/page.tsx");
    expect(page).toContain('variant={mode === "memory" ? "memory" : "vocab"}');
  });

  it("grading buttons are rounded pills", () => {
    const page = read("src/app/(app)/exam-vocabulary/page.tsx");
    expect(page).toContain("!rounded-full");
  });
});
