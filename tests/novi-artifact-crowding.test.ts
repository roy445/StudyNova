import { readFileSync } from "node:fs";
import { describe, expect, it } from "vitest";
import { assessArtifactCrowding, enforceNoviOutputIntent } from "@/lib/novi-output-intent";
import { renderNoteImagesFromBody } from "@/server/ai-artifact-render";

const many = ["## WordBank 單字區", ...Array.from({length:30},(_,i)=>`· word${i+1}：中文意思${i+1}，這是比較長的說明文字用來測試擁擠（例句：This is example sentence number ${i+1} for the word.）`)].join("\n");

describe("Novi artifact crowding consent", () => {
  it("asks with split/original options when one image would be crowded", () => {
    const c = assessArtifactCrowding({ body: many, kind: "handwritten_note", requestedCount: 1 });
    expect(c?.suggestedCount).toBeGreaterThan(1);
    expect(c?.options.map(o=>o.id)).toEqual(["split","original"]);
    const out = enforceNoviOutputIntent({ userText: "把這些單字做成一張圖片", reply: "x", action: { type: "create_artifact", payload: { kind: "handwritten_note", title: "t", body: many }, preview: "生成" } });
    expect((out.action?.payload as any)?.crowding?.options).toHaveLength(2);
    expect(out.reply).toContain("太擠");
    expect(out.reply).toContain("維持原本張數");
  });
  it("does not ask when content fits or requested count already enough", () => {
    expect(assessArtifactCrowding({ body: "· a：甲\n· b：乙", kind: "handwritten_note", requestedCount: 1 })).toBeNull();
    expect(assessArtifactCrowding({ body: many, kind: "handwritten_note", requestedCount: 8 })).toBeNull();
  });
  it("original count layout fits all in 1 long image, nothing omitted", () => {
    const { images, omittedCount } = renderNoteImagesFromBody("30個單字", many, { maxPages: 1, fitAll: true });
    expect(images).toHaveLength(1);
    expect(omittedCount).toBe(0);
    const c = assessArtifactCrowding({ body: many, kind: "handwritten_note", requestedCount: 1 });
    const split = renderNoteImagesFromBody("30個單字", many, { maxPages: c!.suggestedCount });
    expect(split.images.length).toBeGreaterThan(1);
    expect(split.omittedCount).toBe(0);
  });
  it("clients show crowding options and server requires a choice", () => {
    for (const f of ["src/app/(app)/ai/page.tsx", "src/components/NoviFloatingChat.tsx"]) {
      const s = readFileSync(f, "utf8");
      expect(s).toContain("crowding?.options");
      expect(s).toContain("artifactChoice");
    }
    const routes = readFileSync("src/server/routes/ai-routes.ts", "utf8");
    expect(routes).toContain("AI_ARTIFACT_CHOICE_REQUIRED");
    expect(routes).toContain('fitAll: params.artifactChoice === "original"');
  });
});
