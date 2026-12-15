import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import {
  examExitPathForHub,
  examKindForHub,
  formatExamClock,
  GSAT_ENGLISH_TIME_LIMIT_SECONDS,
  isImageOption,
  LISTENING_EXIT_PATH,
  LISTENING_FINISH_GRACE_SECONDS,
  resolveExamDurationSeconds,
  SCHOOL_EXAM_TIME_LIMIT_SECONDS,
} from "@/lib/exam-mode";

const read = (rel: string) => readFileSync(resolve(process.cwd(), rel), "utf8");
const hubPage = read("src/app/(app)/exam-hubs/[id]/page.tsx");
const listeningPage = read("src/app/(app)/gsat/listening/[id]/page.tsx");
const shell = read("src/components/AppShell.tsx");
const examMode = read("src/components/exam-mode.tsx");
const hubRoutes = read("src/server/routes/exam-hub-routes.ts");

describe("exam durations (Wei 2026-12-14)", () => {
  it("GSAT English is the official 100 minutes already stored on the hubs", () => {
    expect(GSAT_ENGLISH_TIME_LIMIT_SECONDS).toBe(6000);
    expect(resolveExamDurationSeconds({ kind: "gsat", timeLimitSeconds: 6000 }, "學測")).toBe(6000);
    expect(resolveExamDurationSeconds({ kind: "gsat" }, "學測")).toBe(6000);
    expect(examKindForHub(null, "學測")).toBe("gsat");
  });

  it("段考 defaults to 60 minutes, not the old silent 30", () => {
    expect(SCHOOL_EXAM_TIME_LIMIT_SECONDS).toBe(3600);
    expect(resolveExamDurationSeconds(null, "第三次段考")).toBe(3600);
    expect(resolveExamDurationSeconds({}, "第三次段考")).toBe(3600);
    expect(hubRoutes).toContain("resolveExamDurationSeconds(hub.formalScope");
    expect(hubRoutes).not.toContain("?? 1800");
  });

  it("an explicitly stored limit still wins", () => {
    expect(resolveExamDurationSeconds({ kind: "school", timeLimitSeconds: 2700 }, "段考")).toBe(2700);
  });

  it("clock reads 1:40:00 for GSAT and 59:59 under an hour", () => {
    expect(formatExamClock(6000)).toBe("1:40:00");
    expect(formatExamClock(3600)).toBe("1:00:00");
    expect(formatExamClock(3599)).toBe("59:59");
    expect(formatExamClock(-5)).toBe("00:00");
  });

  it("listening grace is stated, not hidden", () => {
    expect(LISTENING_FINISH_GRACE_SECONDS).toBe(60);
    expect(examMode).toContain("音檔播完後有");
  });
});

describe("注意事項 gate before every exam", () => {
  it("hub exams open the notice instead of starting directly", () => {
    expect(hubPage).toContain("onClick={() => setShowNotice(true)}");
    expect(hubPage).toContain("<ExamNotice");
    expect(hubPage).toContain("onStart={() => void startTimed()}");
  });

  it("listening shows the same notice with listening rules", () => {
    expect(listeningPage).toContain('kind="listening"');
    expect(listeningPage).toContain("onStart={startPractice}");
  });

  it("notice states Novi hidden for fairness, ask after submitting", () => {
    expect(examMode).toContain("考試期間 Novi AI 會隱藏");
    expect(examMode).toContain("交卷之後就可以再問 Novi");
    expect(examMode).toContain("計時開始後不會暫停");
    expect(examMode).toContain("時間到系統會自動交卷");
    expect(examMode).toContain("不能暫停、快轉、倒退或下載");
    expect(examMode).toContain("答過不能回頭改");
  });
});

describe("exam mode hides nav + Novi, minimal header replaces them", () => {
  it("pages announce exam mode and the shell hides chrome", () => {
    expect(hubPage).toContain("useExamMode(showNotice || Boolean(timed))");
    expect(listeningPage).toContain('useExamMode(phase === "practice")');
    expect(shell).toContain("useExamModeFlag()");
    expect(shell).toContain("!examMode && pathname !== \"/ai\"");
    // sidebar, header, bottom nav, footer all gated on !examMode
    expect(shell.match(/\{!examMode && \(/g)?.length).toBeGreaterThanOrEqual(4);
  });

  it("exam header carries timer, progress and a confirm-backed exit", () => {
    expect(examMode).toContain('role="timer"');
    expect(examMode).toContain("作答進度");
    expect(hubPage).toContain("onExit={() => setConfirmEnd(true)}");
    expect(listeningPage).toContain("onExit={() => setConfirmExit(true)}");
    expect(listeningPage).toContain('title="離開聽力考試？"');
  });
});

describe("question images contained, option images in a grid", () => {
  it("question figures use object-contain with a max-height", () => {
    expect(examMode).toContain("max-h-[300px] w-auto max-w-full object-contain sm:max-h-[420px]");
    expect(hubPage).toContain("<ExamQuestionImage");
    expect(listeningPage).toContain("<ExamQuestionImage");
    expect(listeningPage).not.toContain('className="h-auto w-full"');
  });

  it("A–D picture options render as a 2-column grid on both surfaces", () => {
    expect(listeningPage).toContain('hasImageOptions ? "grid-cols-2 sm:gap-3"');
    expect(hubPage).toContain("question.options.some(isImageOption)");
    expect(examMode).toContain("max-h-36 w-auto max-w-full object-contain sm:max-h-44");
    expect(isImageOption("/gsat/listening/q1-a.png")).toBe(true);
    expect(isImageOption("(A) shampoo")).toBe(false);
  });
});

describe("listening autoplay, no controls, timer auto-submits", () => {
  it("player autoplays on mount and has no play/pause toggle", () => {
    expect(listeningPage).toContain("tryPlay();");
    expect(listeningPage).not.toContain("const toggle =");
    expect(listeningPage).not.toContain('aria-label={playing ? "暫停" : "播放"}');
    expect(listeningPage).toContain("播放中");
    expect(listeningPage).toContain("音檔被中斷，點此繼續播放");
  });

  it("seek attempts still revert and progress is display-only", () => {
    expect(listeningPage).toContain('addEventListener("seeking"');
    expect(listeningPage).toContain("audio.currentTime = lastPlayedRef.current");
    expect(listeningPage).toContain('role="progressbar"');
  });

  it("countdown runs from the start click and timeout auto-submits once", () => {
    expect(listeningPage).toContain("set.audioDurationSec + LISTENING_FINISH_GRACE_SECONDS");
    expect(listeningPage).toContain("autoSubmittedRef.current = true");
    expect(listeningPage).toContain("時間已到，正在自動交卷");
    expect(hubPage).toContain("時間到，正在自動交卷");
  });
});

describe("question number status colors (Wei 2026-12-14)", () => {
  it("palette states have distinct colors plus non-color markers and labels", () => {
    for (const label of ["目前題目", "已作答", "未作答", "已跳過", "已鎖定"]) expect(examMode).toContain(label);
    for (const marker of ['marker: "●"', 'marker: "✓"', 'marker: "○"', 'marker: "↷"', 'marker: "🔒"']) expect(examMode).toContain(marker);
    expect(examMode).toContain("題號顏色說明（顏色加符號，不只靠顏色）");
    expect(examMode).toContain('aria-current={state === "current"');
  });
  it("hub and listening use shared palette with legend; listening distinguishes locked vs skipped", () => {
    expect(hubPage).toContain("<QuestionNumberButton");
    expect(hubPage).toContain('<QuestionNumberLegend states={["current", "answered", "skipped", "unanswered"]}');
    expect(listeningPage).toContain("<QuestionNumberButton");
    expect(listeningPage).toContain('skipped.has(i) ? "skipped" : isLocked(i) ? "locked"');
    expect(listeningPage).toContain('<QuestionNumberLegend states={["current", "locked", "skipped", "unanswered"]}');
  });
});

describe("leave-exam destinations are real pages (Wei 2026-12-15: 404)", () => {
  it("listening leaves to /gsat — /gsat/listening has no index page", () => {
    expect(LISTENING_EXIT_PATH).toBe("/gsat");
    expect(listeningPage).not.toContain('router.push("/gsat/listening")');
    expect(listeningPage).toContain("router.push(LISTENING_EXIT_PATH)");
    // The destination page exists; the old one never did.
    expect(read("src/app/(app)/gsat/page.tsx")).toContain("聽力");
    expect(() => read("src/app/(app)/gsat/listening/page.tsx")).toThrow();
  });

  it("each hub type returns to its own list", () => {
    expect(examExitPathForHub({ kind: "gsat" }, "學測")).toBe("/gsat");
    expect(examExitPathForHub(null, "學測")).toBe("/gsat");
    expect(examExitPathForHub({ kind: "mock" }, "模擬考")).toBe("/question-bank?mock=1");
    expect(examExitPathForHub(null, "第三次段考")).toBe("/question-bank");
    expect(hubPage).toContain("examExitPathForHub(api.data?.hub.formalScope");
  });
});
