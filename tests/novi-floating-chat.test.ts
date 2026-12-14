import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import {
  cleanPageText,
  collectPageText,
  readFloatingConversationId,
  readPageConsent,
  writeFloatingConversationId,
  writePageConsent,
} from "@/lib/novi-page-context";
import {
  PAGE_CONTEXT_MAX_CHARS,
  PAGE_CONTEXT_OFF_HINT,
  PAGE_CONTEXT_RULE,
  PAGE_NAV_LINKS,
  pageContextPart,
} from "@/server/ai-chat-rules";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

const shell = read("src/components/AppShell.tsx");
const panel = read("src/components/NoviFloatingChat.tsx");
const aiRoutes = read("src/server/routes/ai-routes.ts");
const pageContextLib = read("src/lib/novi-page-context.ts");
const globals = read("src/app/globals.css");

describe("floating Novi: page text cleaning", () => {
  it("collapses whitespace, drops blank lines, keeps real lines", () => {
    expect(cleanPageText("  題庫大雜燴  \n\n\n高一 英文 練習題1   79 題\n\t\n")).toBe("題庫大雜燴\n高一 英文 練習題1 79 題");
  });

  it("returns empty string for blank input", () => {
    expect(cleanPageText("   \n \t\n")).toBe("");
  });

  it("caps long pages at a whole line and says so", () => {
    const raw = Array.from({ length: 200 }, (_, i) => `第 ${i + 1} 行內容`).join("\n");
    const cleaned = cleanPageText(raw, 100);
    expect(cleaned.length).toBeLessThanOrEqual(120);
    expect(cleaned).toContain("只取前面");
    expect(cleaned.endsWith("…（頁面文字過長，只取前面")).toBe(false);
  });
});

describe("floating Novi: page consent is remembered, defaults to not asked", () => {
  it("starts unset in a fresh environment and round-trips granted/declined", () => {
    // node test env has no localStorage: the helper falls back to memory.
    // The key must not be pre-set by other tests in this file.
    expect(readPageConsent()).not.toBe("granted");
    writePageConsent("granted");
    expect(readPageConsent()).toBe("granted");
    writePageConsent("declined");
    expect(readPageConsent()).toBe("declined");
  });

  it("the floating conversation id round-trips too", () => {
    writeFloatingConversationId("00000000-0000-0000-0000-000000000000");
    expect(readFloatingConversationId()).toBe("00000000-0000-0000-0000-000000000000");
  });

  it("collectPageText returns null without a document (server / node)", () => {
    expect(collectPageText()).toBeNull();
  });
});

describe("floating Novi: server only uses page text when the conversation allows it", () => {
  const page = { url: "/question-bank", title: "題庫大雜燴", text: "高一 英文 練習題1 79 題" };

  it("returns the page part when 'page' is allowed and text is present", () => {
    const part = pageContextPart(["settings", "page"], page);
    expect(part).toContain("【目前頁面】");
    expect(part).toContain("題庫大雜燴");
    expect(part).toContain("/question-bank");
    expect(part).toContain("79 題");
  });

  it("returns null when 'page' is not allowed, even if the client sent text", () => {
    expect(pageContextPart([], page)).toBeNull();
    expect(pageContextPart(["settings", "grades"], page)).toBeNull();
  });

  it("returns null when allowed but there is no usable text", () => {
    expect(pageContextPart(["page"], undefined)).toBeNull();
    expect(pageContextPart(["page"], { url: "/dashboard", title: "首頁", text: "   " })).toBeNull();
  });

  it("caps the page text so one page cannot flood the prompt", () => {
    const long = pageContextPart(["page"], { url: "/x", title: "t", text: "a".repeat(PAGE_CONTEXT_MAX_CHARS + 500) });
    expect(long).not.toBeNull();
    expect(long!.length).toBeLessThanOrEqual(PAGE_CONTEXT_MAX_CHARS + 120);
  });

  it("the page rule tells Novi to guide, link real pages only, and never operate for the student", () => {
    expect(PAGE_CONTEXT_RULE).toContain("只根據這段文字回答");
    expect(PAGE_CONTEXT_RULE).toContain("[文字](/路徑)");
    expect(PAGE_CONTEXT_RULE).toContain("不能代替學生點按鈕、送出表單");
    for (const link of PAGE_NAV_LINKS) {
      expect(PAGE_CONTEXT_RULE).toContain(link.path);
    }
    expect(PAGE_NAV_LINKS.map((link) => link.path)).toContain("/question-bank");
    expect(PAGE_NAV_LINKS.map((link) => link.path)).toContain("/dashboard");
  });

  it("the off-hint tells Novi to ask for permission instead of guessing the page", () => {
    expect(PAGE_CONTEXT_OFF_HINT).toContain("讓 Novi 看本頁");
    expect(PAGE_CONTEXT_OFF_HINT).toContain("不要猜頁面上有什麼");
  });
});

describe("floating Novi: wiring (Wei 2026-12-13 13:14)", () => {
  it("the server accepts an ephemeral pageContext and gates it on allowContext", () => {
    expect(aiRoutes).toContain('const CONTEXT_KEYS = ["grades", "wrong", "materials", "plan", "tasks", "settings", "page"]');
    expect(aiRoutes).toContain("pageContext: z.object({ url: z.string().max(500), title: z.string().max(200), text: z.string().max(8000) }).optional()");
    expect(aiRoutes).toContain("pageContextPart(conv.allowContext, body.pageContext)");
    // Page text is only for this one reply: never written into the message row.
    expect(aiRoutes).not.toContain("pageContext: body.pageContext");
  });

  it("every new conversation still starts with the self-intro, now ending with today's question", () => {
    expect(aiRoutes).toContain("NOVI_SELF_INTRO");
    expect(aiRoutes).toContain("今天需要我幫你什麼？");
    expect(aiRoutes).toContain('role: "assistant", content: NOVI_SELF_INTRO');
  });

  it("AppShell renders the floating chat in the dock and never navigates it to /ai", () => {
    expect(shell).toContain("NoviFloatingChat");
    expect(shell).not.toContain('router.push("/ai")');
    expect(shell).toContain('pathname !== "/ai"');
    // Minimize control stays.
    expect(shell).toContain("noviMinimized");
    expect(shell).toContain('aria-label="縮小 Novi"');
    expect(shell).toContain('aria-label="展開 Novi"');
  });

  it("the panel is a real chat on the same /ai backend, with consent-first page reading", () => {
    expect(panel).toContain('apiPost<{ conversation: PanelConversation }>("/ai/conversations"');
    expect(panel).toContain('`/ai/conversations/${conv.id}/messages`');
    expect(panel).toContain("pageContext");
    expect(panel).toContain("讓 Novi 看到這個頁面嗎？");
    expect(panel).toContain("不會存起來");
    expect(panel).not.toContain('router.push("/ai")');
    expect(panel).not.toContain("noviOpen");
    expect(panel).not.toContain("sendQuickChat");
  });


  it("the bottom-right Novi button is smaller, with panel offsets to match (Wei 2026-12-14)", () => {
    expect(panel).toContain("<NoviAvatar size={52}");
    expect(panel).not.toContain("size={64}");
    expect(panel).toContain("novi-fab-close");
    expect(panel).not.toContain("h-16 w-16");
    expect(globals).toContain("--novi-fab-size: 48px");
    expect(globals).toContain("@media (min-width: 1024px) { .novi-fab { --novi-fab-size: 52px; } }");
    // Mobile panel sits 8px above the 48px button; desktop 10px above the 52px button.
    expect(globals).toContain("bottom: calc(104px + env(safe-area-inset-bottom, 0px) + 56px)");
    expect(globals).toContain(".novi-floating-panel { bottom: 5.5rem; }");
    expect(globals).not.toContain("env(safe-area-inset-bottom, 0px) + 72px");
    // Minimize / expand controls stay comfortably tappable.
    expect(shell).toContain("min-h-10");
    expect(shell).toContain("h-9 w-9");
  });

  it("the panel reads the page from <main> only, so it never reads its own text", () => {
    expect(pageContextLib).toContain('document.querySelector("main")');
    expect(pageContextLib).toContain("innerText");
  });
});
