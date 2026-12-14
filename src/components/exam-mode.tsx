"use client";

/**
 * Shared exam-mode chrome (Wei 2026-12-14, preview first):
 *
 * 1. 注意事項 screen before every exam (GSAT writing, 段考， listening):
 *    Novi AI is hidden during the exam for fairness and can be asked
 *    after submitting; the timer never pauses; timeout auto-submits;
 *    listening audio cannot be paused / seeked / downloaded and answered
 *    listening questions cannot be changed.
 * 2. During the exam the app shell hides the top header, desktop
 *    sidebar, mobile bottom nav and the bottom-right Novi FAB. Pages
 *    announce exam mode through useExamMode(); AppShell listens for
 *    EXAM_MODE_EVENT. Everything comes back when the exam ends.
 * 3. A minimal exam header replaces the nav: timer, progress, exit
 *    (with the page's own confirm dialog behind it).
 * 4. Question images are contained (object-contain + max-height) so a
 *    tall figure (e.g. the listening shampoo bottle) can never blow out
 *    the card; A–D option images render as a clean 2×2 grid.
 */
import { useEffect, useState, useSyncExternalStore, type ReactNode } from "react";
import { Button } from "@/components/ui";
import { formatExamClock, LISTENING_FINISH_GRACE_SECONDS, type ExamKind } from "@/lib/exam-mode";

export const EXAM_MODE_EVENT = "studynova:exam-mode";

type ExamModeWindow = Window & { __studynovaExamMode?: boolean };

function announceExamMode(active: boolean) {
  if (typeof window === "undefined") return;
  (window as ExamModeWindow).__studynovaExamMode = active;
  window.dispatchEvent(new CustomEvent(EXAM_MODE_EVENT, { detail: { active } }));
}

/**
 * Tell the app shell an exam is running (hide nav + Novi) or finished
 * (restore them). Safe when the page mounts already-active: the flag on
 * window is read by AppShell when it subscribes, so a child effect that
 * fires before the parent's listener exists is not lost.
 */
export function useExamMode(active: boolean) {
  useEffect(() => {
    announceExamMode(active);
    return () => announceExamMode(false);
  }, [active]);
}

/** AppShell side: current exam-mode flag, kept in sync with the event.
 *  useSyncExternalStore reads the window flag directly, so a page that
 *  announced exam mode before the shell subscribed is not missed. */
export function useExamModeFlag(): boolean {
  return useSyncExternalStore(
    (onStoreChange) => {
      window.addEventListener(EXAM_MODE_EVENT, onStoreChange);
      return () => window.removeEventListener(EXAM_MODE_EVENT, onStoreChange);
    },
    () => Boolean((window as ExamModeWindow).__studynovaExamMode),
    () => false,
  );
}

/* ------------------------------------------------------------ 注意事項 */

const KIND_LABEL: Record<ExamKind, string> = {
  gsat: "學測英文",
  school: "段考英文",
  listening: "學測英文聽力",
};

export function ExamNotice({
  kind,
  title,
  questionCount,
  durationLabel,
  extraRules = [],
  starting = false,
  startLabel = "我已閱讀，開始考試",
  onStart,
  onCancel,
}: {
  kind: ExamKind;
  title: string;
  questionCount?: number;
  /** e.g. 「100 分鐘」/「60 分鐘」/「依音檔長度」 */
  durationLabel: string;
  extraRules?: string[];
  starting?: boolean;
  startLabel?: string;
  onStart: () => void;
  onCancel?: () => void;
}) {
  const [agreed, setAgreed] = useState(false);
  const rules: Array<{ strong?: string; text: string }> = [
    {
      strong: "考試期間 Novi AI 會隱藏",
      text: "為了公平，作答時右下角的 Novi 按鈕會消失，也不能問 AI；交卷之後就可以再問 Novi 檢討題目。",
    },
    {
      strong: "計時開始後不會暫停",
      text: `本場考試時間 ${durationLabel}，按下開始就開始倒數；時間到系統會自動交卷，未作答的題目以未作答計分。`,
    },
    {
      strong: "考試畫面只留計時與進度",
      text: "作答期間上方與下方導覽列會隱藏，只留下計時器、作答進度和離開按鈕；離開前會再跟你確認。",
    },
    ...(kind === "listening"
      ? [
          {
            strong: "音檔自動播放，不能控制",
            text: `按下開始後音檔會自動播放，不能暫停、快轉、倒退或下載，進度條只能看；音檔播完後有 ${LISTENING_FINISH_GRACE_SECONDS} 秒完成最後一題，時間到自動交卷。請先確認音量與耳機。`,
          },
          {
            strong: "答過不能回頭改",
            text: "聽力題按「確認」或「跳過」後就鎖定，不能回頭修改或補答，請跟著音檔一題一題作答。",
          },
        ]
      : [
          {
            strong: "可以跳題，跳過要按「跳過」",
            text: "可以用題號盤跳到任何一題；只是看過不算跳過，要按下「跳過」才會標記。交卷前都可以回來改答案。",
          },
        ]),
    ...extraRules.map((text) => ({ text })),
  ];

  return (
    <section
      aria-labelledby="exam-notice-title"
      className="mx-auto w-full max-w-2xl overflow-hidden rounded-3xl border-[3px] border-[#1e293b] bg-white shadow-[0_5px_0_#1e293b]"
    >
      <div className="border-b-2 border-[#1e293b] bg-[#fef3c7] px-5 py-4 sm:px-7">
        <p className="text-xs font-black tracking-[0.2em] text-[#92400e]">{KIND_LABEL[kind]}・考試注意事項</p>
        <h2 id="exam-notice-title" className="mt-1 text-xl font-black leading-8 text-[#1e293b] sm:text-2xl">
          {title}
        </h2>
        <div className="mt-3 flex flex-wrap gap-2 text-xs font-black">
          {typeof questionCount === "number" && questionCount > 0 && (
            <span className="rounded-full border-2 border-[#1e293b] bg-white px-3 py-1">共 {questionCount} 題</span>
          )}
          <span className="rounded-full border-2 border-[#1e293b] bg-white px-3 py-1">考試時間 {durationLabel}</span>
          <span className="rounded-full border-2 border-[#1e293b] bg-[#0e9f8a] px-3 py-1 text-white">考試期間 Novi 隱藏</span>
        </div>
      </div>

      <ol className="space-y-3 px-5 py-5 sm:px-7">
        {rules.map((rule, index) => (
          <li key={index} className="flex gap-3 text-sm leading-7 text-[#334155]">
            <span
              aria-hidden="true"
              className="mt-0.5 grid h-6 w-6 shrink-0 place-items-center rounded-full border-2 border-[#1e293b] bg-[#e6f7f4] text-xs font-black text-[#0b6e5d]"
            >
              {index + 1}
            </span>
            <span>
              {rule.strong && <strong className="font-black text-[#1e293b]">{rule.strong}：</strong>}
              {rule.text}
            </span>
          </li>
        ))}
      </ol>

      <div className="border-t border-[#e2e8f0] px-5 py-4 sm:px-7">
        <p className="mb-2 text-xs font-black tracking-wide text-[#475569]">題號顏色說明（顏色加符號，不只靠顏色）</p>
        <QuestionNumberLegend states={kind === "listening" ? ["current", "locked", "skipped", "unanswered"] : ["current", "answered", "skipped", "unanswered"]} />
      </div>
      <div className="border-t border-[#e2e8f0] bg-[#f8fafc] px-5 py-5 sm:px-7">
        <label className="flex cursor-pointer items-start gap-3 text-sm font-semibold leading-6 text-[#1e293b]">
          <input
            type="checkbox"
            checked={agreed}
            onChange={(event) => setAgreed(event.target.checked)}
            className="mt-1 h-5 w-5 shrink-0 accent-[#0e9f8a]"
          />
          <span>我已閱讀注意事項，了解考試期間 Novi 會隱藏、計時不會暫停{kind === "listening" ? "、音檔不能暫停或倒退" : ""}。</span>
        </label>
        <div className="mt-4 flex flex-col-reverse gap-2 sm:flex-row sm:justify-end">
          {onCancel && (
            <Button variant="ghost" disabled={starting} onClick={onCancel}>
              先不要開始
            </Button>
          )}
          <Button variant="game-gold" loading={starting} disabled={!agreed || starting} onClick={onStart}>
            {starting ? "正在準備題目…" : startLabel}
          </Button>
        </div>
        {!agreed && <p className="mt-2 text-right text-xs text-muted">勾選上方確認後即可開始。</p>}
      </div>
    </section>
  );
}

/* ---------------------------------------------------------- exam header */

export function ExamHeader({
  title,
  remainingSeconds,
  progressLabel,
  progressFraction,
  onExit,
  exitLabel = "離開考試",
  children,
}: {
  title: string;
  /** null while the total is still unknown (listening metadata loading). */
  remainingSeconds: number | null;
  progressLabel: string;
  /** 0–1 */
  progressFraction: number;
  onExit: () => void;
  exitLabel?: string;
  children?: ReactNode;
}) {
  const urgent = remainingSeconds !== null && remainingSeconds <= 5 * 60;
  const warning = remainingSeconds !== null && remainingSeconds > 5 * 60 && remainingSeconds <= 10 * 60;
  const pct = Math.min(100, Math.max(0, Math.round(progressFraction * 100)));
  return (
    <div className="sticky top-0 z-30 -mx-3 border-b-2 border-[#1e293b] bg-white/95 px-3 pb-2 pt-2 backdrop-blur sm:-mx-5 sm:px-5">
      <div className="mx-auto flex max-w-4xl items-center gap-2 sm:gap-3">
        <span className="hidden shrink-0 rounded-full bg-[#0e9f8a] px-2.5 py-1 text-[11px] font-black text-white min-[420px]:inline-block">
          考試中
        </span>
        <p className="min-w-0 flex-1 truncate text-sm font-black text-[#1e293b]">{title}</p>
        <span className="shrink-0 text-xs font-bold tabular-nums text-muted">{progressLabel}</span>
        <span
          role="timer"
          aria-label={remainingSeconds === null ? "計時中" : `剩餘時間 ${formatExamClock(remainingSeconds)}`}
          className={`shrink-0 rounded-full border-2 border-[#1e293b] px-3 py-1 text-sm font-black tabular-nums shadow-[0_2px_0_#1e293b] ${
            urgent
              ? "animate-pulse bg-[#fee2e2] text-[#b91c1c]"
              : warning
                ? "bg-[#fef3c7] text-[#92400e]"
                : "bg-[#e6f7f4] text-[#0b6e5d]"
          }`}
        >
          ⏱ {remainingSeconds === null ? "--:--" : formatExamClock(remainingSeconds)}
        </span>
        <button
          type="button"
          onClick={onExit}
          className="focus-ring shrink-0 rounded-full border-2 border-[#1e293b] bg-white px-3 py-1 text-xs font-black text-[#334155] shadow-[0_2px_0_#1e293b] transition hover:bg-[#f1f5f9]"
        >
          {exitLabel}
        </button>
      </div>
      <div
        className="mx-auto mt-2 h-1.5 max-w-4xl overflow-hidden rounded-full bg-[#e2e8f0]"
        role="progressbar"
        aria-label="作答進度"
        aria-valuemin={0}
        aria-valuemax={100}
        aria-valuenow={pct}
      >
        <div className="h-full rounded-full bg-[#0e9f8a] transition-[width] duration-300" style={{ width: `${pct}%` }} />
      </div>
      {children}
    </div>
  );
}


/* -------------------------------------------------- question number palette */

export type QuestionNumberState = "current" | "answered" | "unanswered" | "skipped" | "locked";

export const QUESTION_NUMBER_STATE_META: Record<QuestionNumberState, { label: string; marker: string; className: string; swatch: string }> = {
  current: { label: "目前題目", marker: "●", className: "border-[#1e293b] bg-[#facc15] text-[#1e293b] ring-2 ring-[#1e293b] ring-offset-1 scale-110", swatch: "bg-[#facc15] border-[#1e293b]" },
  answered: { label: "已作答", marker: "✓", className: "border-[#047857] bg-[#10b981] text-white", swatch: "bg-[#10b981] border-[#047857]" },
  unanswered: { label: "未作答", marker: "○", className: "border-[#cbd5e1] bg-white text-[#64748b]", swatch: "bg-white border-[#cbd5e1]" },
  skipped: { label: "已跳過", marker: "↷", className: "border-[#b45309] bg-[#f59e0b] text-white", swatch: "bg-[#f59e0b] border-[#b45309]" },
  locked: { label: "已鎖定", marker: "🔒", className: "border-[#4338ca] bg-[#4338ca] text-white", swatch: "bg-[#4338ca] border-[#4338ca]" },
};

export function QuestionNumberLegend({ states }: { states: QuestionNumberState[] }) {
  return (
    <ul className="flex flex-wrap gap-x-4 gap-y-2 text-xs font-bold text-[#475569]" aria-label="題號顏色說明">
      {states.map((state) => {
        const meta = QUESTION_NUMBER_STATE_META[state];
        return (
          <li key={state} className="flex items-center gap-1.5">
            <span aria-hidden="true" className={`grid h-5 w-5 place-items-center rounded-md border-2 text-[10px] font-black ${meta.swatch} ${state === "unanswered" || state === "current" ? "text-[#1e293b]" : "text-white"}`}>{meta.marker}</span>
            {meta.label}
          </li>
        );
      })}
    </ul>
  );
}

export function QuestionNumberButton({ number, state, onClick }: { number: number; state: QuestionNumberState; onClick?: () => void }) {
  const meta = QUESTION_NUMBER_STATE_META[state];
  const content = (<><span>{number}</span><span aria-hidden="true" className="absolute -right-1 -top-1 grid h-3.5 min-w-3.5 place-items-center rounded-full bg-white px-0.5 text-[8px] font-black leading-none text-[#1e293b] shadow">{meta.marker}</span></>);
  const cls = `relative flex h-9 w-9 items-center justify-center rounded-lg border-2 text-xs font-black transition ${meta.className}`;
  const label = `第 ${number} 題：${meta.label}`;
  return onClick ? (
    <button type="button" onClick={onClick} aria-label={label} aria-current={state === "current" ? "true" : undefined} title={label} className={`${cls} focus:outline-none focus:ring-2 focus:ring-[#0e9f8a] focus:ring-offset-1`}>{content}</button>
  ) : (
    <span role="img" aria-label={label} title={label} className={cls}>{content}</span>
  );
}

/* --------------------------------------------------------- question art */

/**
 * A question figure, contained: tall images shrink to the max-height
 * instead of overflowing the card (Wei's shampoo-bottle screenshot),
 * wide images shrink to the card width. Aspect ratio is preserved.
 */
export function ExamQuestionImage({ src, alt }: { src: string; alt: string }) {
  const [hidden, setHidden] = useState(false);
  if (hidden) return null;
  return (
    <figure className="flex justify-center overflow-hidden rounded-2xl border border-[#e2e8f0] bg-white p-2">
      {/* eslint-disable-next-line @next/next/no-img-element -- 題目圖片是原卷圖檔（Wei 上傳的靜態圖），不需要 next/image 的最佳化管線 */}
      <img
        src={src}
        alt={alt}
        loading="lazy"
        decoding="async"
        onError={() => setHidden(true)}
        className="mx-auto max-h-[300px] w-auto max-w-full object-contain sm:max-h-[420px]"
      />
    </figure>
  );
}

/** One A–D option picture inside the 2×2 option grid. */
export function ExamOptionImage({ src, alt }: { src: string; alt: string }) {
  const [hidden, setHidden] = useState(false);
  if (hidden) return <span className="text-xs text-muted">（圖片載入失敗）</span>;
  return (
    // eslint-disable-next-line @next/next/no-img-element -- 選項圖片是原卷圖檔，不需要 next/image 的最佳化管線
    <img
      src={src}
      alt={alt}
      loading="lazy"
      decoding="async"
      onError={() => setHidden(true)}
      className="mx-auto max-h-36 w-auto max-w-full object-contain sm:max-h-44"
    />
  );
}
