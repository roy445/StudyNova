"use client";

import Link from "next/link";
import { gradeLabel, groupTracks, hubGrade, type Level, type LevelHub, type LevelMode } from "@/lib/level-map";
import { NoviAvatar } from "@/components/brand";

/**
 * Grade-scoped map (Wei 2026-12-12: 考卷的範圍和年級都不一樣，一張地圖
 * 沒辦法鎖定受眾）。There is no single shared route any more: this map
 * shows ONE grade's papers only. The server already filters
 * /exam-hubs/available to the student's own profile grade, and the
 * component groups whatever it receives by grade, so papers from different
 * grades (and their different scopes) are never mixed into one list —
 * each grade gets its own section, and the recommendation + progress below
 * are always computed from that grade alone. A student with no profile
 * grade yet sees a prompt to set it instead of a generic empty map.
 *
 * Layout (no horizontal swipe row any more — the swipeable map was boring
 * and hid papers off-screen): a "next paper" recommendation card on top,
 * a real done-vs-not-done progress bar + real study streak, then the
 * grade's papers as a vertical list. Nothing is invented: the pick is the
 * first in-progress paper, else the first available one, in real exam
 * order; done/in-progress/available/coming-soon come only from the real
 * levelState; the streak is the real /dashboard streak (consecutive Taipei
 * days with a study record) passed in from the dashboard; best scores are
 * the student's real best timed attempt, shown only when one exists.
 * No scope text anywhere (Wei 2026-12-12: 範圍細節不重要） — each row
 * shows only the title, a small "共 N 題" label, and its real status.
 * Fresh-teal style (#0E9F8A / #FF7A6B tokens), robot Novi, no mascot changes.
 * Mobile-first: normal flow, min-w-0 + break-words everywhere, no fixed
 * pixel widths, so 390px never overflows.
 */
export function LevelMap({ hubs, mode, streak, needsProfile }: { hubs: LevelHub[]; mode: LevelMode; streak?: number; needsProfile?: boolean }) {
  const tracks = groupTracks(hubs, mode);
  const levels = tracks.flatMap((track) => track.levels);
  if (levels.length === 0) {
    if (needsProfile) {
      return (
        <div className="game-card space-y-3 p-4 sm:p-5">
          <div className="flex items-start gap-3">
            <span className="shrink-0"><NoviAvatar size={48} state="happy" /></span>
            <div className="min-w-0">
              <p className="font-extrabold text-[#1e293b]">先告訴 Novi 你的年級</p>
              <p className="mt-1 text-sm leading-6 text-muted">選好年級後，這裡只會出現你這個年級的英文試卷，不會混到別人的範圍。</p>
            </div>
          </div>
          <Link href="/profile" className="focus-ring inline-block rounded-full bg-[#0E9F8A] px-5 py-2.5 text-sm font-extrabold text-white">
            去填寫我的年級 →
          </Link>
        </div>
      );
    }
    return (
      <div className="game-card p-4 text-sm text-muted">
        <p className="font-extrabold text-[#1e293b]">還沒有開放的關卡</p>
        <p className="mt-1 text-xs leading-5">段考題目準備好後，關卡就會出現在這裡。</p>
      </div>
    );
  }

  // Group by the hub's real grade (server already filtered to the student's
  // own grade; this is a defensive split so mixed data can never render as
  // one shared route). Null grade goes last under a plain 英文 heading.
  const byGrade = new Map<number | null, Level[]>();
  for (const level of levels) {
    const grade = hubGrade(level.hub);
    const list = byGrade.get(grade);
    if (list) list.push(level);
    else byGrade.set(grade, [level]);
  }
  const gradeGroups = [...byGrade.entries()].sort(([a], [b]) => (a ?? 99) - (b ?? 99));

  const doneCount = levels.filter((l) => l.state === "done").length;
  const total = levels.length;
  const donePct = total > 0 ? Math.round((doneCount / total) * 100) : 0;
  // The next paper to try, in real exam order: resume what was started,
  // otherwise the first untouched paper. Coming-soon papers are never picked.
  const next = levels.find((l) => l.state === "in-progress") ?? levels.find((l) => l.state === "available") ?? null;
  const allDone = doneCount === total;

  return (
    <div className="space-y-3">
      {/* Next paper to try — one clear recommendation from this grade's real data. */}
      <section aria-label="下一份試卷" className="game-card p-4 sm:p-5">
        <div className="flex flex-col gap-3 sm:flex-row sm:items-center">
          <span className="shrink-0 self-start sm:self-center"><NoviAvatar size={56} state="happy" /></span>
          <div className="min-w-0 flex-1">
            <p className="text-xs font-extrabold uppercase tracking-[.2em] text-[#0B7A6B]">下一份試卷</p>
            {next ? (
              <>
                <h3 className="mt-1 break-words text-lg font-black text-[#1e293b]">{next.hub.name}</h3>
                <p className="mt-1 text-sm text-muted">
                  共 {next.hub.questionCount} 題
                  {next.state === "in-progress" ? "・上次做到一半，繼續把它寫完" : "・還沒寫過，從這份開始"}
                </p>
              </>
            ) : allDone ? (
              <>
                <h3 className="mt-1 break-words text-lg font-black text-[#1e293b]">這個年級的試卷都完成啦！</h3>
                <p className="mt-1 text-sm text-muted">已完成 {doneCount}/{total} 份，超厲害。</p>
              </>
            ) : (
              <>
                <h3 className="mt-1 break-words text-lg font-black text-[#1e293b]">題目準備中</h3>
                <p className="mt-1 text-sm text-muted">這個年級的試卷還在準備，準備好就會出現在這裡。</p>
              </>
            )}
          </div>
          {next ? (
            <Link href={`/exam-hubs/${next.hub.id}`} className="focus-ring shrink-0 rounded-full bg-[#0E9F8A] px-6 py-3 text-center text-sm font-extrabold text-white">
              開始刷題 →
            </Link>
          ) : allDone ? (
            <Link href="/question-bank" className="focus-ring shrink-0 rounded-full bg-[#0E9F8A] px-6 py-3 text-center text-sm font-extrabold text-white">
              再去題庫逛逛 →
            </Link>
          ) : null}
        </div>
        {/* Real progress for this grade + the real study streak (if the dashboard passed one). */}
        <div className="mt-4 space-y-2 border-t-2 border-[#1e293b]/10 pt-3">
          <div className="flex flex-wrap items-center justify-between gap-2 text-xs font-extrabold">
            <span className="text-[#1e293b]">已完成 {doneCount} / {total} 份</span>
            {streak !== undefined && (
              <span className="text-[#0B7A6B]">
                {streak > 0 ? `🔥 連續學習 ${streak} 天` : "今天完成一次練習，就開始累積連勝"}
              </span>
            )}
          </div>
          <div className="h-2.5 overflow-hidden rounded-full bg-[#D9F2EE]" role="progressbar" aria-valuenow={donePct} aria-valuemin={0} aria-valuemax={100} aria-label={`已完成 ${doneCount} 份，共 ${total} 份`}>
            <div className="h-full rounded-full bg-[#0E9F8A] transition-all" style={{ width: `${donePct}%` }} />
          </div>
        </div>
      </section>

      {/* One section per grade — never one shared route for different grades. */}
      {gradeGroups.map(([grade, gradeLevels]) => (
        <section key={grade ?? "ungraded"} aria-label={`${gradeLabel(grade) ?? ""}英文試卷`} className="game-card space-y-3 p-4 sm:p-5">
          <div className="flex flex-wrap items-baseline justify-between gap-2">
            <h3 className="text-base font-black text-[#1e293b]">
              {gradeLabel(grade) ? `${gradeLabel(grade)} 英文` : "英文"}
              <span className="ml-2 text-sm font-extrabold text-[#64748b]">• {gradeLevels.length} 份試卷</span>
            </h3>
            <span className="text-xs font-bold text-[#64748b]">
              {gradeLevels.filter((l) => l.state === "done").length}/{gradeLevels.length} 份已完成
            </span>
          </div>
          <ul className="space-y-2">
            {gradeLevels.map((level, i) => (
              <PaperRow key={level.hub.id} level={level} index={i + 1} />
            ))}
          </ul>
        </section>
      ))}
    </div>
  );
}

function PaperRow({ level, index }: { level: Level; index: number }) {
  const { hub, state } = level;
  const best = hub.myProgress?.bestScore != null && hub.myProgress?.bestTotal != null
    ? `最佳 ${hub.myProgress.bestScore}/${hub.myProgress.bestTotal}`
    : null;
  const statusText = state === "done" ? "已完成 ✓" : state === "in-progress" ? "進行中" : state === "available" ? "未開始" : "題目準備中";
  const inner = (
    <>
      {state === "done" ? (
        <span className="game-node-done shrink-0" aria-hidden="true">✓</span>
      ) : state === "in-progress" ? (
        <span className="game-node-teal shrink-0" aria-hidden="true">▶</span>
      ) : state === "available" ? (
        <span className="game-node-white shrink-0" aria-hidden="true">{index}</span>
      ) : (
        <span className="game-lock shrink-0" aria-hidden="true">🔒</span>
      )}
      <span className="min-w-0 flex-1">
        <span className="block break-words text-sm font-extrabold leading-5 text-[#1e293b]">{hub.name}</span>
        <span className="mt-0.5 block text-xs leading-4 text-[#64748b]">
          共 {hub.questionCount} 題{best ? `・${best}` : ""}
        </span>
      </span>
      <span className={`shrink-0 text-xs font-extrabold ${state === "done" ? "text-[#0b7a6b]" : "text-[#64748b]"}`}>{statusText}</span>
    </>
  );
  // Fix batch 9: rows pop in staggered (70ms apart, within their own
  // grade) so the list feels alive; the done row's check pops again via
  // .level-node-done .game-node-done.
  const cls = `level-node flex w-full min-w-0 items-center gap-3 rounded-2xl px-2 py-2 ${state === "done" ? "level-node-done" : ""}`;
  const delay = { animationDelay: `${index * 70}ms` };
  return state === "coming-soon" ? (
    <li className={`${cls} opacity-90`} style={delay} aria-label={`${hub.name}：題目準備中`}>
      {inner}
    </li>
  ) : (
    <li className={cls} style={delay}>
      <Link href={`/exam-hubs/${hub.id}`} className="focus-ring flex w-full min-w-0 items-center gap-3 rounded-2xl" aria-label={`${hub.name}，${statusText}`}>
        {inner}
      </Link>
    </li>
  );
}
