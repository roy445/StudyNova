import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

const shell = read("src/components/AppShell.tsx");
const aiPage = read("src/app/(app)/ai/page.tsx");
const aiRoutes = read("src/server/routes/ai-routes.ts");
const errors = read("src/server/errors.ts");
const css = read("src/app/globals.css");
const dashboard = read("src/app/(app)/dashboard/page.tsx");
const examVocab = read("src/app/(app)/exam-vocabulary/page.tsx");
const memoryCard = read("src/components/MemoryCard.tsx");

describe("Novi unified chat: no mode selection (Wei 2026-12-11 22:04)", () => {
  it("AppShell has no mode selector, no mode switching, no canned quick flows", () => {
    expect(shell).not.toContain("NOVI_MODES");
    expect(shell).not.toContain("novi-quick-mode");
    expect(shell).not.toContain("changeQuickMode");
    expect(shell).not.toContain("askQuick");
    expect(shell).not.toContain("/ai/quick");
    expect(shell).not.toContain("已切換至");
    // The "Novi 統一對話" label is gone (Wei 2026-12-12) — the behavior stays
    // (no mode selection, just ask), only the label and explanation go.
    expect(shell).not.toContain("Novi 統一對話");
    // The dock panel is gone too (Wei 2026-12-12): no inline quick chat,
    // no page prompts. /ai creates conversations with the one fixed mode.
    expect(shell).not.toContain("sendQuickChat");
    expect(shell).not.toContain("noviOpen");
    expect(aiPage).toContain('mode: "teacher", allowContext: []');
  });

  it("chips open the real-time chat with the topic as the opener", () => {
    // The dock panel's three chips are gone (Wei 2026-12-12) — the FAB now
    // goes straight to /ai. /ai itself still accepts a ?say= opener.
    expect(shell).not.toContain('encodeURIComponent("幫我分析我的弱點")');
    expect(shell).not.toContain('encodeURIComponent("幫我看一下最近的錯題，告訴我該補強什麼")');
    expect(shell).not.toContain("弱點分析");
    expect(shell).not.toContain("最近錯題");
    expect(aiPage).toContain('searchParams.get("say")');
    expect(aiPage).toContain("sayPending");
  });

  it("the usage-guide modal is gone, so its guidance text is gone too (Wei 2026-12-13)", () => {
    expect(shell).not.toContain("切換模式後請查看用途說明");
    expect(shell).not.toContain("FEATURE_GUIDANCE");
    expect(shell).not.toContain("直接提問即可，不用選模式");
    expect(shell).not.toContain("帳號與 Nova 使用提醒");
  });

  it("/ai page has no mode selector, no usage bar, and no unified-chat badge", () => {
    expect(aiPage).not.toContain("const MODES");
    expect(aiPage).not.toContain("activeMode");
    expect(aiPage).not.toContain("八種模式");
    expect(aiPage).not.toContain("的用途：");
    expect(aiPage).not.toContain("Novi 統一對話");
    expect(aiPage).not.toContain("Novi 是一個統一對話，不用選模式，直接問就好");
    expect(aiPage).toContain('mode: "teacher", allowContext: []');
  });

  it("every new conversation starts with Novi introducing itself (server-side)", () => {
    expect(aiRoutes).toContain("NOVI_SELF_INTRO");
    expect(aiRoutes).toContain("嗨，我是 Novi，你的專屬 AI 學習夥伴");
    expect(aiRoutes).toContain('role: "assistant", content: NOVI_SELF_INTRO');
  });

  it("old conversations keep their stored mode; the server still accepts mode", () => {
    expect(aiRoutes).toContain('mode: z.enum(["teacher", "solve", "hint", "exam", "note", "wrong", "review", "quick"])');
  });
});

describe("Novi data scope + consent (Wei 2026-12-11 22:07)", () => {
  it("new conversations authorize no data by default", () => {
    expect(aiPage).toContain('mode: "teacher", allowContext: []');
  });

  it("enabling a source or picking a material asks for consent first", () => {
    expect(aiPage).toContain("CONTEXT_CONSENT");
    expect(aiPage).toContain("consentRequest");
    expect(aiPage).toContain("授權 Novi 讀取站內資料");
    expect(aiPage).toContain("同意，讓 Novi 讀取");
    // Consent is stored on the conversation (allowContext / contextMaterialId).
    expect(aiPage).toContain("contextMaterialId: request.materialId");
  });

  it("server buildContext only reads the enabled scopes (onboarding profile is always on, Wei 2026-12-13)", () => {
    // The onboarding profile (name/grade/English level/learning style) is
    // always loaded: the user consented at onboarding for Novi to use it
    // for AI suggestions, so it is no longer behind the "settings" toggle.
    expect(aiRoutes).not.toContain('allow.includes("settings")');
    expect(aiRoutes).toContain("formatProfileBlock");
    // The heavier scopes still need the per-conversation toggle.
    for (const key of ["grades", "wrong", "plan", "tasks", "materials"]) {
      expect(aiRoutes).toContain(`allow.includes("${key}")`);
    }
  });

  it("server refuses to rewrite the plan when the plan source is not enabled", () => {
    expect(aiRoutes).toContain("AI_ACTION_SCOPE_REQUIRED");
    expect(aiRoutes).toContain('!conv.allowContext.includes("plan")');
    expect(errors).toContain('AI_ACTION_SCOPE_REQUIRED: def("SN-AI-6021"');
  });

  it("data writes wait for the user's 執行 confirmation; only file generation auto-runs", () => {
    expect(aiPage).toContain('res.message.action?.type === "create_artifact"');
    expect(aiPage).not.toContain("if (res.message.action) await executeAction");
    expect(aiRoutes).toContain("等學生點「執行」確認後才真正寫入");
    expect(aiRoutes).toContain("只有生成檔案（create_artifact）會立即執行");
  });
});

describe("Novi reply disclaimer + generation animation (Wei 2026-12-11 22:06)", () => {
  it("no per-reply disclaimer is appended server-side; the /ai footer keeps it", () => {
    expect(aiRoutes).not.toContain("moderationFooter");
    expect(aiPage).toContain("AI 回覆請雙重確認；請遵守");
  });

  it("file/image generation shows a flowing-gradient shimmer card; text replies keep the dots", () => {
    expect(aiPage).toContain("novi-gen-shimmer");
    expect(aiPage).toContain('actionStage?.type === "create_artifact"');
    expect(aiPage).toContain("正在把內容做成檔案");
    expect(aiPage).toContain("novi-typing-dot");
    expect(css).toContain(".novi-gen-shimmer");
    expect(css).toContain("@keyframes novi-gen-flow");
    expect(css).toContain("@media (prefers-reduced-motion: reduce) { .novi-gen-shimmer { animation: none; } }");
  });
});

describe("Dashboard hero: Novi still, 背單字 restored (vocab restored 2026-12-12, Wei)", () => {
  it("hero Novi has no bob animation; other surfaces keep theirs", () => {
    expect(dashboard).not.toContain("novi-hero-bob");
    expect(examVocab).toContain("novi-hero-bob");
    expect(memoryCard).toContain("novi-hero-bob");
  });

  it("hero 背單字 button is back (gold); 開始刷題 stays", () => {
    expect(dashboard).toContain('variant="game-gold"');
    expect(dashboard).toContain("背單字 →");
    expect(dashboard).toContain("開始刷題 →");
  });
});

describe("Novi floating chat: FAB opens a chat directly (Wei 2026-12-13 13:14; reverses the 2026-12-12 removal)", () => {
  it("no canned page-prompt text renders anywhere", () => {
    expect(shell).not.toContain("PAGE_PROMPTS");
    expect(shell).not.toContain("pagePrompt");
    expect(shell).not.toContain("首頁提供學習紀錄、錯題、單字與公告");
    expect(shell).not.toContain("需要我協助你完成目前這一步嗎？");
  });

  it("the old inline quick-chat logic stays gone from AppShell (the panel lives in its own component)", () => {
    expect(shell).not.toContain("noviOpen");
    expect(shell).not.toContain("quickChat");
    expect(shell).not.toContain("sendQuickChat");
    expect(shell).not.toContain("touchNovi");
    expect(shell).not.toContain("novi-mobile-panel");
    expect(shell).not.toContain("直接問 Novi…");
    expect(shell).not.toContain("嗨！點下面的輸入框就能直接和我聊天");
  });

  it("the FAB opens the floating chat panel, not /ai; the minimize control stays", () => {
    expect(shell).not.toContain('router.push("/ai")');
    expect(shell).toContain("NoviFloatingChat");
    expect(shell).toContain("noviMinimized");
    expect(shell).toContain('aria-label="縮小 Novi"');
    expect(shell).toContain('aria-label="展開 Novi"');
  });

  it("the dock hides on the /ai page itself (the full chatroom is there)", () => {
    expect(shell).toContain('pathname !== "/ai"');
  });

  it("new conversations still start with Novi's self-intro (server-side), now asking today's question", () => {
    expect(aiRoutes).toContain("NOVI_SELF_INTRO");
    expect(aiRoutes).toContain('role: "assistant", content: NOVI_SELF_INTRO');
    expect(aiRoutes).toContain("今天需要我幫你什麼？");
  });
});
