import { describe, expect, it } from "vitest";
import {
  appendModuleSummary,
  coveredSummaryForModule,
  generateWithRetries,
  learningPathModuleContentSchema,
  learningPathPlanSchema,
  linearModuleSequence,
  nextModule,
  type ModuleLike,
} from "../src/server/learning-paths";

function moduleRow(overrides: Partial<ModuleLike> & { id: string }): ModuleLike {
  return {
    parentModuleId: null,
    orderIndex: 0,
    title: overrides.id,
    summary: "",
    status: "locked",
    createdAt: new Date("2026-12-06T00:00:00Z"),
    ...overrides,
  };
}

describe("linearModuleSequence", () => {
  it("orders top-level modules by orderIndex", () => {
    const modules = [moduleRow({ id: "b", orderIndex: 1 }), moduleRow({ id: "a", orderIndex: 0 }), moduleRow({ id: "c", orderIndex: 2 })];
    expect(linearModuleSequence(modules).map((m) => m.id)).toEqual(["a", "b", "c"]);
  });

  it("places deep-dive children immediately after their parent, oldest first", () => {
    const modules = [
      moduleRow({ id: "a", orderIndex: 0 }),
      moduleRow({ id: "b", orderIndex: 1 }),
      moduleRow({ id: "d1", parentModuleId: "a", orderIndex: 0, createdAt: new Date("2026-12-06T01:00:00Z") }),
      moduleRow({ id: "d2", parentModuleId: "a", orderIndex: 0, createdAt: new Date("2026-12-06T02:00:00Z") }),
      moduleRow({ id: "d1-child", parentModuleId: "d1", orderIndex: 0 }),
    ];
    expect(linearModuleSequence(modules).map((m) => m.id)).toEqual(["a", "d1", "d1-child", "d2", "b"]);
  });
});

describe("coveredSummaryForModule", () => {
  const modules = [
    moduleRow({ id: "a", orderIndex: 0, summary: "Covered A." }),
    moduleRow({ id: "b", orderIndex: 1, summary: "Covered B." }),
    moduleRow({ id: "c", orderIndex: 2, summary: "Covered C." }),
    moduleRow({ id: "dive", parentModuleId: "b", orderIndex: 1, summary: "Dove into B." }),
  ];

  it("gives a top-level module the summaries of all earlier modules", () => {
    expect(coveredSummaryForModule(modules, "c")).toBe("Covered A.\nCovered B.\nDove into B.");
    expect(coveredSummaryForModule(modules, "b")).toBe("Covered A.");
  });

  it("gives the first module an empty covered summary", () => {
    expect(coveredSummaryForModule(modules, "a")).toBe("");
  });

  it("slices the summary to the ancestor chain for a deep-dive module", () => {
    // The dive into B sees only B's summary — not A or C — so the AI stays
    // on B's topic instead of rehashing the whole path.
    expect(coveredSummaryForModule(modules, "dive")).toBe("Covered B.");
  });

  it("returns empty for an unknown module", () => {
    expect(coveredSummaryForModule(modules, "nope")).toBe("");
  });
});

describe("appendModuleSummary", () => {
  it("starts the running summary from the first module", () => {
    expect(appendModuleSummary("", "First topic.")).toBe("First topic.");
  });

  it("appends later modules on new lines", () => {
    expect(appendModuleSummary("First topic.", "Second topic.")).toBe("First topic.\nSecond topic.");
  });

  it("ignores an empty module summary", () => {
    expect(appendModuleSummary("First topic.", "   ")).toBe("First topic.");
  });
});

describe("nextModule", () => {
  it("returns the first non-done module in linear order", () => {
    const modules = [
      moduleRow({ id: "a", orderIndex: 0, status: "done" }),
      moduleRow({ id: "b", orderIndex: 1, status: "current" }),
      moduleRow({ id: "c", orderIndex: 2, status: "locked" }),
    ];
    expect(nextModule(modules)?.id).toBe("b");
  });

  it("returns null when every module is done", () => {
    const modules = [moduleRow({ id: "a", orderIndex: 0, status: "done" })];
    expect(nextModule(modules)).toBeNull();
  });

  it("prefers a deep-dive child over the next top-level module", () => {
    const modules = [
      moduleRow({ id: "a", orderIndex: 0, status: "done" }),
      moduleRow({ id: "dive", parentModuleId: "a", orderIndex: 0, status: "current" }),
      moduleRow({ id: "b", orderIndex: 1, status: "locked" }),
    ];
    expect(nextModule(modules)?.id).toBe("dive");
  });
});

describe("learningPathPlanSchema", () => {
  it("accepts a progressive plan of 3-12 modules", () => {
    const result = learningPathPlanSchema.safeParse({
      modules: [
        { title: "基礎", objective: "學會基礎", keyPoints: ["a"], estimatedMinutes: 20 },
        { title: "進階", objective: "學會進階", keyPoints: ["b"], estimatedMinutes: 25 },
        { title: "應用", objective: "學會應用", keyPoints: ["c"], estimatedMinutes: 30 },
      ],
    });
    expect(result.success).toBe(true);
  });

  it("rejects a plan with fewer than 3 modules", () => {
    const result = learningPathPlanSchema.safeParse({
      modules: [{ title: "只有一個", objective: "太少", keyPoints: [], estimatedMinutes: 20 }],
    });
    expect(result.success).toBe(false);
  });

  it("rejects a module without a title", () => {
    const result = learningPathPlanSchema.safeParse({
      modules: [
        { title: "A", objective: "x", keyPoints: [], estimatedMinutes: 20 },
        { title: "", objective: "x", keyPoints: [], estimatedMinutes: 20 },
        { title: "C", objective: "x", keyPoints: [], estimatedMinutes: 20 },
      ],
    });
    expect(result.success).toBe(false);
  });
});

describe("learningPathModuleContentSchema", () => {
  const valid = {
    lesson: "這是單元講解。",
    summary: "教了基礎概念。",
    keyPoints: ["概念一", "概念二"],
    flashcards: [{ front: "問題", back: "答案" }],
    questionTopics: ["概念一的應用"],
  };

  it("accepts complete module content", () => {
    expect(learningPathModuleContentSchema.safeParse(valid).success).toBe(true);
  });

  it("rejects content with an empty lesson", () => {
    expect(learningPathModuleContentSchema.safeParse({ ...valid, lesson: "  " }).success).toBe(false);
  });

  it("rejects content without flashcards", () => {
    expect(learningPathModuleContentSchema.safeParse({ ...valid, flashcards: [] }).success).toBe(false);
  });
});

describe("generateWithRetries", () => {
  it("succeeds on the first valid reply", async () => {
    let calls = 0;
    const result = await generateWithRetries(learningPathPlanSchema, async () => {
      calls += 1;
      return { modules: [
        { title: "A", objective: "x", keyPoints: [], estimatedMinutes: 20 },
        { title: "B", objective: "x", keyPoints: [], estimatedMinutes: 20 },
        { title: "C", objective: "x", keyPoints: [], estimatedMinutes: 20 },
      ] };
    });
    expect(result.ok).toBe(true);
    expect(calls).toBe(1);
  });

  it("retries after a schema failure and feeds the field errors back", async () => {
    const feedbacks: string[] = [];
    let calls = 0;
    const result = await generateWithRetries(learningPathPlanSchema, async (feedback) => {
      feedbacks.push(feedback);
      calls += 1;
      if (calls === 1) return { modules: [{ title: "", objective: "x" }] };
      return { modules: [
        { title: "A", objective: "x", keyPoints: [], estimatedMinutes: 20 },
        { title: "B", objective: "x", keyPoints: [], estimatedMinutes: 20 },
        { title: "C", objective: "x", keyPoints: [], estimatedMinutes: 20 },
      ] };
    });
    expect(result.ok).toBe(true);
    expect(calls).toBe(2);
    // Second attempt received the first attempt's field errors.
    expect(feedbacks[1]).toContain("title");
  });

  it("gives up after 3 attempts and reports the last field errors", async () => {
    let calls = 0;
    const result = await generateWithRetries(learningPathPlanSchema, async () => {
      calls += 1;
      return { modules: [] };
    });
    expect(result.ok).toBe(false);
    expect(calls).toBe(3);
    if (!result.ok) expect(result.errors).toContain("modules");
  });
});
