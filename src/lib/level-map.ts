// Per-subject tracks (Wei 2026-12-11): grade, subject and scope all differ,
// so hubs from different subjects must NOT share one learning map. Each
// subject gets its own track/path; subjects are parallel — no path connects
// them, no implied order or total between subjects. Grey nodes mean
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
  /** DB exam_hubs.grade (1–3). GET /exam-hubs/available already spreads the
   *  whole row, so the column is exposed with no migration and no route change. */
  grade?: number;
  /** DB exam_hubs.question_bank_id (the whole row is spread by the endpoint,
   *  so this is present at runtime). The question bank uses it to tell which
   *  prep activities are built from one of Wei's English paper banks. */
  questionBankId?: string | null;
  formalScope: { subject?: string; chapters?: string[]; units?: string[]; grade?: number; semester?: number | string } | null;
  questionCount: number;
  targetScore?: number;
  myProgress?: HubProgress | null;
};

export type LevelMode = "availability" | "progress";
export type LevelState = "done" | "in-progress" | "available" | "coming-soon";

export const LEVEL_SUBJECT_ORDER = ["公民", "地理", "歷史"];
/** Hubs with no subject fall back to this track — a neutral label, never an invented subject name. */
export const FALLBACK_TRACK_SUBJECT = "段考";

/** The hub's grade: the DB column first, the formal scope as fallback. */
export function hubGrade(hub: LevelHub): number | null {
  const g = hub.grade ?? hub.formalScope?.grade;
  return typeof g === "number" && Number.isFinite(g) ? g : null;
}

/** Grade number → Taiwanese school label. Anything else renders nothing — never invented. */
export function gradeLabel(grade: number | null | undefined): string | null {
  if (grade === 1) return "高一";
  if (grade === 2) return "高二";
  if (grade === 3) return "高三";
  return null;
}

/** Explicit exam order — never localeCompare for 期末考: 第一次段考 →
 *  第二次段考 → 第三次段考 → 期末考, anything else last (then localeCompare
 *  as the tiebreak inside groupTracks). */
export function examRank(examNumber: string | undefined | null): number {
  const name = String(examNumber ?? "").trim();
  if (name === "第一次段考") return 1;
  if (name === "第二次段考") return 2;
  if (name === "第三次段考") return 3;
  if (name === "期末考") return 4;
  return 5;
}

function compareHubsInTrack(a: LevelHub, b: LevelHub): number {
  const ga = hubGrade(a) ?? Number.POSITIVE_INFINITY;
  const gb = hubGrade(b) ?? Number.POSITIVE_INFINITY;
  if (ga !== gb) return ga - gb;
  const ea = examRank(a.examNumber);
  const eb = examRank(b.examNumber);
  if (ea !== eb) return ea - eb;
  const byExam = String(a.examNumber ?? "").localeCompare(String(b.examNumber ?? ""), "zh-TW");
  if (byExam !== 0) return byExam;
  return a.name.localeCompare(b.name, "zh-TW");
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

/** One level inside its own subject track. `index` is the per-track number (1-based). */
export type Level = { hub: LevelHub; index: number; state: LevelState; label: string };

/** One subject's track: its own path, its own numbering, no link to other subjects. */
export type Track = { subject: string; levels: Level[] };

/** Group hubs into per-subject tracks. Track order: 公民 → 地理 → 歷史,
 *  unknown subjects after (sorted by name, zh-TW). Within a track hubs are
 *  ordered by grade, then exam number （一段 → 二段 → 三段 → 期末考）. */
export function groupTracks(hubs: LevelHub[], mode: LevelMode): Track[] {
  const bySubject = new Map<string, LevelHub[]>();
  for (const hub of hubs) {
    const subject = (hub.formalScope?.subject ?? "").trim() || FALLBACK_TRACK_SUBJECT;
    const list = bySubject.get(subject);
    if (list) list.push(hub);
    else bySubject.set(subject, [hub]);
  }
  const subjects = [...bySubject.keys()].sort((a, b) => {
    const ia = LEVEL_SUBJECT_ORDER.indexOf(a);
    const ib = LEVEL_SUBJECT_ORDER.indexOf(b);
    const ra = ia === -1 ? LEVEL_SUBJECT_ORDER.length : ia;
    const rb = ib === -1 ? LEVEL_SUBJECT_ORDER.length : ib;
    if (ra !== rb) return ra - rb;
    return a.localeCompare(b, "zh-TW");
  });
  return subjects.map((subject) => ({
    subject,
    levels: [...(bySubject.get(subject) ?? [])].sort(compareHubsInTrack).map((hub, i) => ({
      hub,
      index: i + 1,
      state: levelState(hub, mode),
      label: `第 ${i + 1} 關`,
    })),
  }));
}

/** A hub's real scope items (units first, else chapters), trimmed, never invented. */
export function hubScopeItems(hub: LevelHub): string[] {
  const scope = hub.formalScope;
  if (!scope) return [];
  const items = (scope.units?.length ? scope.units : scope.chapters ?? []).map((item) => item.trim()).filter(Boolean);
  return items;
}

// 把正式範圍的章節 / 單元清單壓成一行顯示，例如
// ["B1L2", "B1L5", "B1L6", "B1L7"] → "B1L2、5、6、7"。
// 只去掉所有項目共有的前綴，其餘原樣以「、」連接；沒有共用前綴
// 或任一項目去掉前綴後為空時，直接原樣連接，絕不改寫原始文字。
export function compressScope(items: string[]): string {
  if (items.length <= 1) return items.join("、");
  let prefix = items[0];
  for (const item of items.slice(1)) {
    let i = 0;
    while (i < prefix.length && i < item.length && prefix[i] === item[i]) i++;
    prefix = prefix.slice(0, i);
    if (!prefix) break;
  }
  if (!prefix) return items.join("、");
  const rest = items.map((item) => item.slice(prefix.length));
  if (rest.some((part) => !part)) return items.join("、");
  return [items[0], ...rest.slice(1)].join("、");
}
