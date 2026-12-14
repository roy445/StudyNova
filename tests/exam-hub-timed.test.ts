import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

const hubPage = read("src/app/(app)/exam-hubs/[id]/page.tsx");
const prepPage = read("src/app/(app)/exam-prep/[id]/page.tsx");
const hubRoutes = read("src/server/routes/exam-hub-routes.ts");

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

  it("tapping a number jumps to that question and records nothing", () => {
    expect(hubPage).toContain("onClick={() => goToQuestion(index)}");
    expect(hubPage).toContain("function goToQuestion(index: number)");
    // Visiting a question must never mark it skipped (Wei 2026-12-12).
    expect(hubPage).not.toContain("visited");
    expect(hubPage).not.toContain("setVisited");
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
    expect(hubPage).toContain("if (timed && remaining === 0 && !confirmEnd)");
    expect(hubPage).toContain("時間到會自動提交");
  });

  it("keeps the exact image rendering the civics test expects (no currentQuestion alias)", () => {
    expect(hubPage).toContain("timedQuestions[timedIndex].images");
    expect(hubPage).toContain("images?: Array<{ src: string; alt: string }>");
    // Images now render through the shared contained ExamQuestionImage
    // (object-contain + max-height, Wei 2026-12-14); a missing file
    // still hides silently inside that component.
    expect(hubPage).toContain("<ExamQuestionImage key={img.src} src={img.src} alt={img.alt} />");
    expect(hubPage).toContain("whitespace-pre-wrap");
    expect(hubPage).not.toContain("currentQuestion");
  });
});

describe("Hub timed exam: explicit skip only (Wei 2026-12-12)", () => {
  it("a 跳過 button sits in the question-card button row on every question", () => {
    expect(hubPage).toContain("跳過");
    expect(hubPage).toContain("function skipQuestion()");
    // Non-last row: 上一題 / 下一題 / 跳過 / 提早交卷； last row: 跳過 / 提交限時段考.
    expect(hubPage).toContain('onClick={() => skipQuestion()}');
    expect(hubPage).toContain('>跳過</Button>');
  });

  it("pressing 跳過 marks the question skipped and advances (stays on the last question)", () => {
    expect(hubPage).toContain("setSkipped((prev) => {");
    expect(hubPage).toContain("next.add(timedIndex);");
    expect(hubPage).toContain("if (timedIndex < timedQuestions.length - 1) setTimedIndex(timedIndex + 1);");
    // Palette reads the explicit skipped set, not visits.
    expect(hubPage).toContain("if (skipped.has(index)) return \"skipped\";");
    expect(hubPage).toContain("const [skipped, setSkipped] = useState<ReadonlySet<number>>(new Set());");
  });

  it("the 跳過 button is disabled once the question has an answer (never un-answers)", () => {
    expect(hubPage).toContain("if (!question || hasAnswer(question)) return;");
    expect(hubPage).toContain("disabled={hasAnswer(timedQuestions[timedIndex])}");
  });

  it("answering a skipped question clears the skipped state", () => {
    expect(hubPage).toContain("function answerCurrent(value: string | string[])");
    expect(hubPage).toContain("next.delete(timedIndex);");
    // All answer paths (single tap, multi toggle, fill input, translation
    // textarea) go through answerCurrent via QuestionStem's onText prop.
    expect(hubPage).toContain("onText={(value) => answerCurrent(value)}");
    expect(hubPage).toContain("onClick={() => onText(option)}");
    expect(hubPage).toContain("onChange={(event) => onText(event.target.value)}");
  });

  it("skipped questions still count as unanswered for the early-submit confirm", () => {
    // answeredCount counts only real answers; skipped is not answered.
    expect(hubPage).toContain("const answeredCount = timedQuestions.filter(hasAnswer).length;");
    expect(hubPage).toContain("const unansweredCount = timedQuestions.length - answeredCount;");
    // Scoring path unchanged: the same submitTimed sends only timedAnswers.
    expect(hubPage).toContain("answers: timedAnswers");
  });
});

describe("Hub timed exam: end early without recording (Wei 2026-12-12)", () => {
  it("a distinct 結束測驗 button sits in the question-card button row", () => {
    expect(hubPage).toContain("結束測驗");
    expect(hubPage).toContain("onClick={() => setConfirmEnd(true)}");
    // Outline — visually different from the ghost 提早交卷 and the
    // game-gold submit, so the two ways out are never confused.
    expect(hubPage).toContain('<Button variant="outline" disabled={submitting} onClick={() => setConfirmEnd(true)}>結束測驗</Button>');
    expect(hubPage).toContain('<Button variant="ghost" disabled={submitting} onClick={() => setConfirmEarlySubmit(true)}>提早交卷</Button>');
  });

  it("the end dialog states plainly that nothing is recorded", () => {
    expect(hubPage).toContain('title="結束測驗？"');
    expect(hubPage).toContain("現在結束，這次測驗不會被記錄");
    expect(hubPage).toContain("管理員分析不會有這次的分數");
    expect(hubPage).toContain("你的學習紀錄也不會留下這次作答");
    // Custom buttons — Confirm's labels are fixed 取消 / 確認， so the
    // dialog uses Modal directly: 繼續作答 / 確定結束.
    expect(hubPage).toContain(">繼續作答</Button>");
    expect(hubPage).toContain('"確定結束"');
    expect(hubPage).toContain('"結束中…"');
  });

  it("confirming ends without calling submitTimed and navigates back to the hubs list", () => {
    expect(hubPage).toContain("async function endTimed()");
    expect(hubPage).toContain("`/exam-hubs/${params.id}/timed-abandon`");
    expect(hubPage).toContain('router.push("/question-bank")');
    expect(hubPage).toContain("setTimed(null);");
    // endTimed itself never submits and never writes a result.
    const endFn = hubPage.slice(hubPage.indexOf("async function endTimed()"), hubPage.indexOf("useEffect(() => { if (!timed || remaining <= 0 || confirmEnd)"));
    expect(endFn).not.toContain("submitTimed()");
    expect(endFn).not.toContain("timed-attempt");
    expect(endFn).not.toContain("setTimedResult");
  });

  it("the timer freezes while the end dialog is open, so auto-submit cannot fire mid-decision", () => {
    expect(hubPage).toContain("if (!timed || remaining <= 0 || confirmEnd) return;");
    expect(hubPage).toContain("if (timed && remaining === 0 && !confirmEnd)");
  });

  it("the server discards the started row so the attempt never surfaces", () => {
    expect(hubRoutes).toContain('path: "/exam-hubs/:id/timed-abandon"');
    expect(hubRoutes).toContain("db.delete(examHubUsageLogs)");
    // Only a still-started row is deleted; a completed row is never erased.
    expect(hubRoutes).toContain('eq(examHubUsageLogs.action, "started")');
    expect(hubRoutes).toContain("eq(examHubUsageLogs.sessionId, body.sessionId)");
    expect(hubRoutes).toContain("eq(examHubUsageLogs.userId, user.userId)");
    // The recording path is untouched: timed-attempt still completes the row.
    expect(hubRoutes).toContain('action: "completed"');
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

  it("exam-prep skip is already explicit (same definition — no change needed)", () => {
    // Its own 略過 button + skipQuestion set the flag; palette taps only move.
    expect(prepPage).toContain("function skipQuestion(questionId: string)");
    expect(prepPage).toContain(">略過</button>");
    expect(prepPage).toContain("setSkippedQuestionIds((current) => ({ ...current, [questionId]: true }))");
    // Answering clears skipped there too.
    expect(prepPage).toContain("function updateResponse(questionId: string, response: string[])");
    // No visited-based auto-skip anywhere in exam-prep.
    expect(prepPage).not.toContain("visited");
  });
});
