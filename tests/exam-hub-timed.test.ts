import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

const hubPage = read("src/app/(app)/exam-hubs/[id]/page.tsx");
const prepPage = read("src/app/(app)/exam-prep/[id]/page.tsx");

describe("Hub timed exam: start feedback (Wei 2026-12-11 22:00)", () => {
  it("start button shows a loading state immediately and cannot be double-clicked", () => {
    expect(hubPage).toContain("const [starting, setStarting] = useState(false)");
    expect(hubPage).toContain('loading={starting}');
    expect(hubPage).toContain("disabled={Boolean(timed) || starting}");
    expect(hubPage).toContain("正在準備題目…");
    // Guard inside the handler too, not only the disabled prop.
    expect(hubPage).toContain("if (starting || timed) return;");
    expect(hubPage).toContain("setStarting(true)");
  });

  it("a visible progress indicator + step text shows while starting", () => {
    expect(hubPage).toContain("animate-pulse");
    expect(hubPage).toContain("正在建立考試並載入題目，請稍候…");
    expect(hubPage).toContain('aria-live="polite"');
  });

  it("the two start calls run in parallel (questions do not need the session)", () => {
    expect(hubPage).toContain("Promise.all([");
    expect(hubPage).toContain("`/exam-hubs/${params.id}/timed-start`");
    expect(hubPage).toContain("`/exam-hubs/${params.id}/questions`");
    // No sequential await of timed-start before the questions fetch.
    expect(hubPage).not.toMatch(/const session = await apiPost[\s\S]*?const data = await apiGet/);
  });

  it("start errors still surface through the existing toast", () => {
    expect(hubPage).toContain("無法開始限時段考");
    expect(hubPage).toContain("目前尚未發布段考題目");
  });
});

describe("Hub timed exam: early submit (Wei 2026-12-11 22:01)", () => {
  it("a 提早交卷 button is available before the last question", () => {
    expect(hubPage).toContain("提早交卷");
    expect(hubPage).toContain("setConfirmEarlySubmit(true)");
  });

  it("early submit confirms with the real answered/unanswered counts", () => {
    expect(hubPage).toContain('title="提早交卷？"');
    expect(hubPage).toContain("已作答 ${answeredCount} / ${timedQuestions.length} 題");
    expect(hubPage).toContain("還有 ${unansweredCount} 題未作答");
    expect(hubPage).toContain("未作答的題目會以未作答計分");
  });

  it("early submit reuses the same submitTimed path (no forked scoring)", () => {
    expect(hubPage).toContain("onConfirm={() => { setConfirmEarlySubmit(false); void submitTimed(); }}");
    // One submit function only; the last-question button uses it too.
    expect(hubPage.match(/async function submitTimed\(\)/g)?.length).toBe(1);
    expect(hubPage).toContain("`/exam-hubs/${params.id}/timed-attempt`");
  });

  it("submit has a submitting guard so auto-submit cannot double-fire", () => {
    expect(hubPage).toContain("const [submitting, setSubmitting] = useState(false)");
    expect(hubPage).toContain("if (!timed || submitting) return;");
    expect(hubPage).toContain('loading={submitting}');
  });
});

describe("Hub timed exam: question-number palette (Wei 2026-12-11 22:01)", () => {
  it("a complete palette above the question card lists every question number", () => {
    expect(hubPage).toContain('title="題號總覽"');
    expect(hubPage).toContain('aria-label="題號總覽"');
    expect(hubPage).toContain("timedQuestions.map((question, index) =>");
    expect(hubPage).toContain("{index + 1}");
    expect(hubPage).toContain("已作答 ${answeredCount} / ${timedQuestions.length} 題");
  });

  it("tapping a number jumps to that question and records it visited", () => {
    expect(hubPage).toContain("onClick={() => goToQuestion(index)}");
    expect(hubPage).toContain("function goToQuestion(index: number)");
    expect(hubPage).toContain("setVisited");
    // Jumping must not touch the timer.
    expect(hubPage).not.toMatch(/function goToQuestion[\s\S]{0,400}setRemaining/);
  });

  it("four color states: current teal, answered green, skipped amber, unanswered neutral", () => {
    expect(hubPage).toContain('type PaletteState = "current" | "answered" | "skipped" | "unanswered"');
    expect(hubPage).toContain("bg-[var(--mint-teal-dark)] text-white");
    expect(hubPage).toContain("bg-emerald-400/25");
    expect(hubPage).toContain("bg-amber-400/25");
    expect(hubPage).toContain("bg-white text-[var(--mint-muted)]");
    // Legend explains every color.
    expect(hubPage).toContain("目前題目");
    expect(hubPage).toContain("已作答");
    expect(hubPage).toContain("已跳過");
    expect(hubPage).toContain("未作答");
  });

  it("the remaining time stays visible in the palette while answering", () => {
    expect(hubPage).toContain("剩餘 {formatRemaining(remaining)}");
  });

  it("existing navigation and auto-submit are preserved", () => {
    expect(hubPage).toContain("下一題");
    expect(hubPage).toContain("上一題");
    expect(hubPage).toContain("if (timed && remaining === 0) void submitTimed();");
    expect(hubPage).toContain("時間到會自動提交");
  });

  it("keeps the exact image rendering the civics test expects (no currentQuestion alias)", () => {
    expect(hubPage).toContain("timedQuestions[timedIndex].images");
    expect(hubPage).toContain("images?: Array<{ src: string; alt: string }>");
    expect(hubPage).toContain('onError={(event) => { (event.currentTarget as HTMLImageElement).style.display = "none"; }}');
    expect(hubPage).toContain("whitespace-pre-wrap");
    expect(hubPage).not.toContain("currentQuestion");
  });
});

describe("Exam-prep already has the same pieces (no change needed)", () => {
  it("exam-prep start already has loading feedback", () => {
    expect(prepPage).toContain("loading={busy}");
    expect(prepPage).toContain("開始段考衝刺測驗");
  });

  it("exam-prep already has a question palette with the same four states", () => {
    expect(prepPage).toContain('aria-label="題目進度"');
    expect(prepPage).toContain("已略過");
    expect(prepPage).toContain("bg-amber-400/25");
  });
});
