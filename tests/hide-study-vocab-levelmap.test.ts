import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import { groupTracks, levelState, type LevelHub } from "@/lib/level-map";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

/**
 * Hide batch 2 (2026-12-12, Wei: 「兩個都藏，面板藏、節點也拿掉」).
 * - The /study personal vocabulary panels are hidden: 每日單字 (WordsPanel),
 *   字詞百科 (WordLibraryPanel), 我的單字 (MyVocabularyPanel). A direct
 *   ?tab=words / ?tab=word-library / ?tab=my-vocabulary URL falls back to
 *   the materials tab instead of an empty panel.
 * - The LevelMap 公民 / 地理 / 歷史 "coming soon" nodes are removed
 *   entirely: groupTracks only ever yields 英文 tracks.
 * Hide, not delete: the three panel components stay defined in
 * features/study/panels-c.tsx, the /my-vocabulary API and data stay, the
 * /study route stays a full learning center, and /review still loads vocab
 * detail for past vocab-quiz mistakes. QuickMemoryPanel （快速背） stays —
 * it is a general Q→A flashcard tool, not a vocabulary panel.
 */

function hub(over: Partial<LevelHub> & { subject?: string }): LevelHub {
  return {
    id: over.id ?? "hub-1",
    name: over.name ?? "高一 英文 練習題1",
    examNumber: over.examNumber ?? "第一次段考",
    closeAt: null,
    grade: over.grade,
    formalScope: { subject: over.subject ?? "英文", chapters: [], units: [] },
    questionCount: over.questionCount ?? 50,
    targetScore: over.targetScore ?? 60,
    myProgress: over.myProgress ?? null,
  };
}

describe("hide study vocab: /study renders no personal-vocab panel", () => {
  const study = read("src/app/(app)/study/page.tsx");

  it("no vocab panel is rendered for any tab", () => {
    expect(study).not.toContain("WordsPanel");
    expect(study).not.toContain("WordLibraryPanel");
    expect(study).not.toContain("MyVocabularyPanel");
    expect(study).not.toContain('tab === "words"');
    expect(study).not.toContain('tab === "word-library"');
    expect(study).not.toContain('tab === "my-vocabulary"');
  });

  it("a bookmarked vocab tab falls back to materials instead of an empty panel", () => {
    expect(study).toContain('requestedTab === "words"');
    expect(study).toContain('requestedTab === "word-library"');
    expect(study).toContain('requestedTab === "my-vocabulary"');
    expect(study).toContain('? "materials" : requestedTab');
  });

  it("no vocab wording left in the header or the tool grid", () => {
    expect(study).not.toContain("練習與單字");
    expect(study).toContain("線上課程、教材、OCR、測驗、錯題、句子、錄音與專注計時");
  });

  it("the rest of the learning center is intact", () => {
    expect(study).toContain("QuizPanel");
    expect(study).toContain("QuickMemoryPanel");
    expect(study).toContain("SentencesPanel");
    expect(study).toContain("MaterialsPanel");
    expect(study).toContain("VisualNotesPanel");
    expect(study).toContain("WrongPanel");
    expect(study).toContain("OcrPanel");
  });
});

describe("hide study vocab: no entry point leads to a hidden vocab tab", () => {
  it("the account menu has no 我的單字 link (the data export stays)", () => {
    const shell = read("src/components/AppShell.tsx");
    expect(shell).not.toContain('href="/study?tab=my-vocabulary"');
    expect(shell).not.toContain("<span>我的單字</span>");
    expect(shell).toContain('href="/export?dataset=vocabulary"');
  });

  it("the learning workspace has no vocabulary action", () => {
    const panels = read("src/features/study/panels-a.tsx");
    // Scope to WORKSPACE_ACTIONS: the AI package pipeline below still has
    // a "vocabulary" build step (it writes the user's data, it is not a
    // panel), and the OCR transform still has a vocabulary action — only
    // the workspace action grid must lose its 單字 entry.
    const start = panels.indexOf("const WORKSPACE_ACTIONS");
    const end = panels.indexOf("];", start);
    const actions = panels.slice(start, end);
    expect(actions).not.toContain('key: "vocabulary"');
    expect(actions).toContain('key: "quiz"');
    expect(actions).toContain('key: "review"');
    expect(panels).not.toContain("my-vocabulary");
  });

  it("no file links to a hidden /study vocab tab", () => {
    for (const rel of [
      "src/app/(app)/study/page.tsx",
      "src/components/AppShell.tsx",
      "src/features/study/panels-a.tsx",
      "src/app/(app)/learning-workspace/page.tsx",
    ]) {
      const src = read(rel);
      expect(src).not.toContain("/study?tab=words");
      expect(src).not.toContain("/study?tab=word-library");
      expect(src).not.toContain("/study?tab=my-vocabulary");
    }
  });
});

describe("hide LevelMap nodes: no 公民 / 地理 / 歷史 node on any student surface", () => {
  it("groupTracks drops every non-English hub, whatever its question count", () => {
    const tracks = groupTracks([
      hub({ id: "c", subject: "公民", name: "公民段考", questionCount: 50 }),
      hub({ id: "g", subject: "地理", name: "地理段考", questionCount: 0 }),
      hub({ id: "h", subject: "歷史", name: "歷史段考", questionCount: 0 }),
      hub({ id: "m", subject: "數學", questionCount: 10 }),
      hub({ id: "e1", subject: "英文", name: "高一 英文 練習題1" }),
      hub({ id: "e2", subject: "英文", name: "高一 英文 練習題2", questionCount: 0 }),
    ], "progress");
    expect(tracks.map((t) => t.subject)).toEqual(["英文"]);
    expect(tracks[0].levels.map((l) => l.hub.id)).toEqual(["e1", "e2"]);
    // The dropped civics hub had questions — it is not a coming-soon node,
    // it is simply absent. The 英文 hub with no questions is still
    // coming-soon (an English node, kept).
    expect(tracks[0].levels[1].state).toBe("coming-soon");
    expect(levelState(hub({ subject: "公民", questionCount: 50 }), "progress")).toBe("available");
  });

  it("the lib has no per-subject ordering or fallback track left", () => {
    const lib = read("src/lib/level-map.ts");
    expect(lib).not.toContain("LEVEL_SUBJECT_ORDER");
    expect(lib).not.toContain("FALLBACK_TRACK_SUBJECT");
    expect(lib).toContain('=== "英文"');
  });

  it("the map component renders only what groupTracks yields", () => {
    const component = read("src/components/LevelMap.tsx");
    expect(component).toContain("groupTracks");
    expect(component).not.toContain("LEVEL_SUBJECT_ORDER");
  });
});
