import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

/**
 * Whole-site unify to assistant A (Wei 2026-12-10: 「整個網站都要A」):
 * the round robot Novi is the ONE mascot/assistant everywhere.
 * Zone coaches Ivy/Victor keep their names, hints, and server prompts —
 * only their face changes to the robot Novi.
 * Live user-visible 星旅 copy is NOT in src anymore. (The seeded
 * 「新版 Novi 星旅正式登場」 announcement was removed from seed.ts by
 * Wei's 2026-12-13 21:14 announcement cleanup — only the share-rewards
 * and redesign announcements are kept — so no 星旅 copy remains at all.)
 */
describe("unify: zone coaches show the robot Novi, not coach photos", () => {
  const assistant = () => read("src/components/ZoneAssistant.tsx");

  it("CoachAvatar renders the shared NoviAvatar (robot)", () => {
    expect(assistant()).toContain('from "@/components/brand"');
    expect(assistant()).toContain("NoviAvatar");
    expect(assistant()).toContain("<NoviAvatar size={size} />");
    expect(assistant()).toContain("<NoviAvatar size={44} />");
  });

  it("no coach webp avatar remains in the zone assistant", () => {
    expect(assistant()).not.toContain("ielts-coach-avatar");
    expect(assistant()).not.toContain("toeic-coach-avatar");
    expect(assistant()).not.toContain("IELTS_COACH_AVATAR");
    expect(assistant()).not.toContain("TOEIC_COACH_AVATAR");
    expect(assistant()).not.toContain("待上傳");
  });

  it("Ivy/Victor names, hints, and greetings are intact", () => {
    expect(assistant()).toContain("ZONE_ASSISTANT_NAMES");
    expect(assistant()).toContain("問雅思聽力、閱讀、寫作、口說");
    expect(assistant()).toContain("問多益聽力、閱讀");
    expect(assistant()).toContain("你好，我是{name}");
  });

  it("server prompts for Ivy/Victor are untouched", () => {
    const server = read("src/server/zone-assistant.ts");
    expect(server).toContain("IELTS_ASSISTANT_PROMPT");
    expect(server).toContain("TOEIC_ASSISTANT_PROMPT");
  });
});

describe("unify: no live user-visible 星旅/Stellar copy in src", () => {
  it("no 星旅 / Stellar / astronaut copy outside the announcement seed", () => {
    const files = [
      "src/components/ZoneAssistant.tsx",
      "src/components/brand.tsx",
      "src/components/NoviStickers.tsx",
      "src/app/(app)/ai/page.tsx",
      "src/components/AppShell.tsx",
      "src/components/ExamVocabularyFlashcard.tsx",
    ];
    for (const file of files) {
      // The robot avatar filename keeps "stellar" — it is a path, never UI
      // copy, so strip it before checking for live copy.
      const src = read(file).replaceAll("/brand/novi-stellar-avatar.png", "");
      expect(src, file).not.toContain("星旅");
      expect(src, file).not.toContain("Stellar");
      expect(src, file).not.toContain("stellar");
      expect(src, file).not.toContain("astronaut");
    }
    expect(read("src/components/brand.tsx")).toContain("/brand/novi-stellar-avatar.png");
  });
});
