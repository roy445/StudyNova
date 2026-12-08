import { beforeEach, describe, expect, it, vi } from "vitest";

const { dbSelect, dbInsert, runAiJson, aiConfigured, consumeFeature } = vi.hoisted(() => ({
  dbSelect: vi.fn(),
  dbInsert: vi.fn(),
  runAiJson: vi.fn(),
  aiConfigured: vi.fn(),
  consumeFeature: vi.fn(),
}));

vi.mock("@/db", () => ({ db: { select: dbSelect, insert: dbInsert } }));
vi.mock("@/server/ai", () => ({ aiConfigured, runAiJson }));
vi.mock("@/server/economy", () => ({ consumeFeature }));

import {
  buildZoneAssistantSystemPrompt,
  DEFAULT_ZONE_ASSISTANT_SETTINGS,
  getZoneAssistantSettings,
  IELTS_ASSISTANT_PROMPT,
  TOEIC_ASSISTANT_PROMPT,
  updateZoneAssistantSettings,
  ZONE_ASSISTANT_HONESTY_RULE,
} from "@/server/zone-assistant";
import { routes } from "@/server/routes/zone-assistant-routes";

let selectRows: Array<{ value: Record<string, unknown> }> = [];

function mockDb() {
  dbSelect.mockImplementation(() => ({
    from: () => ({
      where: () => ({ limit: () => Promise.resolve(selectRows) }),
    }),
  }));
  dbInsert.mockImplementation(() => ({
    values: vi.fn(() => ({ onConflictDoUpdate: () => Promise.resolve([]) })),
  }));
}

describe("IELTS system prompt", () => {
  it("contains the four writing/speaking Band criteria", () => {
    for (const criterion of ["Task Achievement", "Task Response", "Coherence and Cohesion", "Lexical Resource", "Grammatical Range and Accuracy", "Fluency and Coherence", "Pronunciation"]) {
      expect(IELTS_ASSISTANT_PROMPT).toContain(criterion);
    }
  });

  it("explains listening/reading raw-score-to-Band conversion", () => {
    expect(IELTS_ASSISTANT_PROMPT).toContain("raw score");
    expect(IELTS_ASSISTANT_PROMPT).toContain("Band");
    expect(IELTS_ASSISTANT_PROMPT).toMatch(/30 分約 Band 7/);
  });

  it("covers Listening Part 1–4 strategies and keyword-catching", () => {
    expect(IELTS_ASSISTANT_PROMPT).toContain("Part 1");
    expect(IELTS_ASSISTANT_PROMPT).toContain("Part 4");
    expect(IELTS_ASSISTANT_PROMPT).toContain("關鍵字");
    expect(IELTS_ASSISTANT_PROMPT).toContain("同義替換");
    expect(IELTS_ASSISTANT_PROMPT).toContain("轉折詞");
  });

  it("covers common-error analysis with concrete fix actions", () => {
    expect(IELTS_ASSISTANT_PROMPT).toContain("常見錯誤分析");
    expect(IELTS_ASSISTANT_PROMPT).toContain("改正方法");
  });
});

describe("TOEIC system prompt", () => {
  it("covers Part 1–4 strategies and business vocabulary", () => {
    for (const part of ["Part 1", "Part 2", "Part 3", "Part 4"]) {
      expect(TOEIC_ASSISTANT_PROMPT).toContain(part);
    }
    expect(TOEIC_ASSISTANT_PROMPT).toContain("商務");
    expect(TOEIC_ASSISTANT_PROMPT).toContain("invoice");
    expect(TOEIC_ASSISTANT_PROMPT).toContain("schedule");
  });

  it("labels scores as estimates, never official", () => {
    expect(TOEIC_ASSISTANT_PROMPT).toContain("估計分數");
    expect(TOEIC_ASSISTANT_PROMPT).toContain("僅供參考");
    expect(TOEIC_ASSISTANT_PROMPT).toContain("不是官方成績");
    expect(TOEIC_ASSISTANT_PROMPT).toContain("官方成績單為準");
  });
});

describe("shared honesty rules", () => {
  it("both prompts require citing the question/transcript and saying 'I don't know'", () => {
    for (const prompt of [IELTS_ASSISTANT_PROMPT, TOEIC_ASSISTANT_PROMPT]) {
      expect(prompt).toContain("引用");
      expect(prompt).toContain("我不知道");
      expect(prompt).toContain("這個我不確定");
      expect(prompt).toContain("不可以編造");
    }
    expect(ZONE_ASSISTANT_HONESTY_RULE).toContain("我不知道");
  });

  it("both prompts default explanations to Traditional Chinese (zh-TW)", () => {
    for (const prompt of [IELTS_ASSISTANT_PROMPT, TOEIC_ASSISTANT_PROMPT]) {
      expect(prompt).toContain("繁體中文");
      expect(prompt).toContain("zh-TW");
    }
  });

  it("buildZoneAssistantSystemPrompt reflects tone, language, strictness and evidence settings", () => {
    const strict = buildZoneAssistantSystemPrompt("ielts", { ...DEFAULT_ZONE_ASSISTANT_SETTINGS, language: "en", strictness: "strict", showEvidence: true });
    expect(strict).toContain("English only");
    expect(strict).toContain("嚴格");
    expect(strict).toContain("引用依據");
    const lenient = buildZoneAssistantSystemPrompt("toeic", { ...DEFAULT_ZONE_ASSISTANT_SETTINGS, language: "zh-TW", strictness: "lenient", showEvidence: false });
    expect(lenient).toContain("不需要特別附上「引用依據」段落");
    expect(lenient).toContain("寬鬆");
  });
});

describe("zone assistant settings helpers", () => {
  beforeEach(() => {
    selectRows = [];
    dbSelect.mockReset();
    dbInsert.mockReset();
    mockDb();
  });

  it("returns defaults when no settings row exists", async () => {
    await expect(getZoneAssistantSettings("ielts")).resolves.toEqual(DEFAULT_ZONE_ASSISTANT_SETTINGS);
    await expect(getZoneAssistantSettings("toeic")).resolves.toEqual(DEFAULT_ZONE_ASSISTANT_SETTINGS);
  });

  it("merges a stored partial row over the defaults", async () => {
    selectRows = [{ value: { tone: "encouraging", showEvidence: false } }];
    await expect(getZoneAssistantSettings("toeic")).resolves.toEqual({
      ...DEFAULT_ZONE_ASSISTANT_SETTINGS,
      tone: "encouraging",
      showEvidence: false,
    });
  });

  it("ignores invalid stored values and falls back to defaults", async () => {
    selectRows = [{ value: { tone: "silly", language: "fr", strictness: "extreme", showEvidence: "yes" } }];
    await expect(getZoneAssistantSettings("ielts")).resolves.toEqual(DEFAULT_ZONE_ASSISTANT_SETTINGS);
  });

  it("update merges the patch over current settings and upserts by zone key", async () => {
    selectRows = [{ value: { tone: "encouraging" } }];
    const updated = await updateZoneAssistantSettings("ielts", { language: "bilingual" });
    expect(updated).toEqual({ ...DEFAULT_ZONE_ASSISTANT_SETTINGS, tone: "encouraging", language: "bilingual" });
    expect(dbInsert).toHaveBeenCalled();
    const valuesArg = (dbInsert.mock.results[0].value.values as ReturnType<typeof vi.fn>).mock.calls[0][0];
    expect(valuesArg.key).toBe("ielts_assistant_settings");
    expect(valuesArg.value).toEqual(updated);
  });
});

describe("POST /zones/assistant/chat", () => {
  const chatRoute = routes.find((item) => item.path === "/zones/assistant/chat" && item.method === "POST") as unknown as {
    handler: (ctx: unknown) => Promise<{ reply: string; citedEvidence?: string }>;
  };

  beforeEach(() => {
    selectRows = [];
    dbSelect.mockReset();
    dbInsert.mockReset();
    runAiJson.mockReset();
    aiConfigured.mockReset();
    consumeFeature.mockReset();
    mockDb();
    aiConfigured.mockReturnValue(true);
    consumeFeature.mockResolvedValue({});
    runAiJson.mockResolvedValue({
      data: { reply: "這題選 B，因為題目說了……", citedEvidence: "題目原文：……" },
      meta: { text: "", provider: "gemini_1", model: "test", inputTokens: 10, outputTokens: 20, latencyMs: 5, fallbackFrom: "", truncated: false },
    });
  });

  it("charges learning_ai_chat quota, passes question context, and returns reply + cited evidence", async () => {
    const body = {
      zone: "ielts",
      message: "請講解這題",
      context: { setId: "set-1", questionIndex: 2, question: "What is the main idea?", script: "The lecture discusses…" },
    };
    const response = await chatRoute.handler({
      requireUser: () => ({ userId: "user-1" }),
      json: async (schema: { parse: (value: unknown) => unknown }) => schema.parse(body),
    });
    expect(response).toEqual({ reply: "這題選 B，因為題目說了……", citedEvidence: "題目原文：……" });
    expect(consumeFeature).toHaveBeenCalledWith("user-1", "learning_ai_chat");
    const aiCall = runAiJson.mock.calls[0][0] as { feature: string; system: string; parts: Array<{ text: string }> };
    expect(aiCall.feature).toBe("learning_ai_chat");
    expect(aiCall.system).toContain("IELTS");
    expect(aiCall.parts[0].text).toContain("What is the main idea?");
    expect(aiCall.parts[0].text).toContain("The lecture discusses…");
  });
});
