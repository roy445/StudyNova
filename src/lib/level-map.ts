// Direction B level map (plan §3): pure helpers, no fetching here.
// Levels = exam hubs from GET /exam-hubs/available. Order: 公民 → 地理 →
// 歷史, then examNumber ascending within a subject. Grey nodes mean
// 「題目準備中」 — there is NO sequential gating rule in the product,
// so a grey node is never labelled as a lock to unlock.

export type HubProgress = {
  timedCompleted: boolean;
  bestScore: number | null;
  bestTotal: number | null;
  started: boolean;
  wordProgress: boolean;
};

export type LevelHub = {
  id: string;
  name: string;
  examNumber: string;
  closeAt: string | null;
  formalScope: { subject?: string; chapters?: string[]; units?: string[] } | null;
  questionCount: number;
  targetScore?: number;
  myProgress?: HubProgress | null;
};

export type LevelMode = "availability" | "progress";
export type LevelState = "done" | "in-progress" | "available" | "coming-soon";

export const LEVEL_SUBJECT_ORDER = ["公民", "地理", "歷史"];

export function orderLevels(hubs: LevelHub[]): LevelHub[] {
  return [...hubs].sort((a, b) => {
    const sa = a.formalScope?.subject ?? "";
    const sb = b.formalScope?.subject ?? "";
    const ia = LEVEL_SUBJECT_ORDER.indexOf(sa);
    const ib = LEVEL_SUBJECT_ORDER.indexOf(sb);
    const ra = ia === -1 ? LEVEL_SUBJECT_ORDER.length : ia;
    const rb = ib === -1 ? LEVEL_SUBJECT_ORDER.length : ib;
    if (ra !== rb) return ra - rb;
    if (sa !== sb) return sa.localeCompare(sb, "zh-TW");
    return String(a.examNumber ?? "").localeCompare(String(b.examNumber ?? ""), "zh-TW");
  });
}

/** Honest level state. Done = completed timed attempt at/above the hub's
 *  own targetScore (never an invented pass mark). In availability mode
 *  no completion is ever implied — only available vs coming-soon. */
export function levelState(hub: LevelHub, mode: LevelMode): LevelState {
  if (hub.questionCount <= 0) return "coming-soon";
  if (mode === "availability") return "available";
  const p = hub.myProgress;
  if (!p) return "available";
  const target = hub.targetScore ?? 60;
  if (p.timedCompleted && p.bestScore != null && p.bestTotal != null && p.bestTotal > 0 && (p.bestScore / p.bestTotal) * 100 >= target) return "done";
  if (p.started || p.wordProgress || p.timedCompleted) return "in-progress";
  return "available";
}

export type Level = { hub: LevelHub; index: number; state: LevelState; label: string };

export function buildLevels(hubs: LevelHub[], mode: LevelMode): Level[] {
  return orderLevels(hubs).map((hub, i) => ({
    hub,
    index: i + 1,
    state: levelState(hub, mode),
    label: `Level ${i + 1}・${hub.formalScope?.subject ?? "段考"}`,
  }));
}
