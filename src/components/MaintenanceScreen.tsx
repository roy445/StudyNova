import { maintenanceDateLabel, type MaintenanceState } from "@/server/maintenance";
import { MaintenanceCountdown } from "@/components/MaintenanceCountdown";
import { maintenanceCategoryLabel, type MaintenanceCategory } from "@/lib/maintenance";

/** Category pill tint, using the site's own amber / cyan / violet accents. */
const CATEGORY_TONE: Record<MaintenanceCategory, string> = {
  maintenance: "border-amber-200/30 bg-amber-300/10 text-[#92400e]",
  repair: "border-cyan-200/30 bg-cyan-300/10 text-[#0b6fa4]",
  major_release: "border-violet-300/30 bg-violet-400/10 text-[#6d28d9]",
};

/** Repeated so the tape text fills the tape at desktop widths instead of leaving a blank stretch. */
const TAPE_TOP = "🚧 SYSTEM MAINTENANCE · STUDYNOVA · ";
const TAPE_BOTTOM = "MAINTENANCE MODE · 暫時維護 · ";

export function MaintenanceScreen({ state }: { state: MaintenanceState }) {
  const recoveryLabel = maintenanceDateLabel(state.estimatedRecoveryAt);
  const startedLabel = maintenanceDateLabel(state.startedAt);

  return (
    <main className="maintenance-screen relative isolate grid min-h-dvh w-full place-items-center overflow-x-hidden bg-white px-4 py-10 text-white sm:px-6">
      <div className="maintenance-grid pointer-events-none absolute inset-0 opacity-60" aria-hidden="true" />
      <div className="maintenance-tape maintenance-tape-top pointer-events-none" aria-hidden="true"><span>{TAPE_TOP.repeat(6)}</span></div>
      <div className="maintenance-tape maintenance-tape-bottom pointer-events-none" aria-hidden="true"><span>{TAPE_BOTTOM.repeat(8)}</span></div>

      <section className="relative z-10 w-full max-w-2xl rounded-[2rem] border border-amber-200/20 bg-[#0c142a]/95 px-5 py-8 text-center shadow-[0_28px_120px_rgba(0,0,0,0.58)] backdrop-blur-xl sm:px-10 sm:py-11">
        <div className="maintenance-fade-in">
          <div className="maintenance-warning mx-auto w-[min(38vw,10rem)] sm:w-44" role="img" aria-label="系統維護施工警示">
            <svg viewBox="0 0 240 210" className="h-auto w-full" aria-hidden="true">
              <defs>
                <linearGradient id="maintenanceTriangle" x1="0" x2="1" y1="0" y2="1">
                  <stop offset="0" stopColor="#ffe59a" />
                  <stop offset="0.45" stopColor="#ffc800" />
                  <stop offset="1" stopColor="#e87522" />
                </linearGradient>
                <filter id="maintenanceGlow" x="-30%" y="-30%" width="160%" height="160%">
                  <feGaussianBlur stdDeviation="6" result="blur" />
                  <feMerge><feMergeNode in="blur" /><feMergeNode in="SourceGraphic" /></feMerge>
                </filter>
              </defs>
              <path d="M120 12 226 196H14Z" fill="rgba(255,200,87,.08)" stroke="rgba(255,200,87,.28)" strokeWidth="14" strokeLinejoin="round" filter="url(#maintenanceGlow)" />
              <path d="M120 12 226 196H14Z" fill="url(#maintenanceTriangle)" stroke="#ffe7a3" strokeWidth="5" strokeLinejoin="round" />
              <path d="m73 157 94-76M103 178l94-76" stroke="#51351d" strokeWidth="11" strokeLinecap="round" opacity=".84" />
              <circle cx="120" cy="93" r="18" fill="#261b15" />
              <path d="m120 81 5 9 10 1-7 7 2 10-10-5-10 5 2-10-7-7 10-1Z" fill="#ffc800" />
              <path d="M84 131h72" stroke="#261b15" strokeWidth="8" strokeLinecap="round" />
            </svg>
          </div>

          <p className="mt-6 flex flex-wrap items-center justify-center gap-2">
            <span className={`rounded-full border px-3 py-1 text-xs font-black ${CATEGORY_TONE[state.category]}`}>{maintenanceCategoryLabel(state.category)}</span>
            <span className="text-xs font-bold text-slate-400">{state.badgeText}</span>
          </p>
          <h1 className="mt-3 text-2xl font-black tracking-tight text-white sm:text-4xl">{state.title || "StudyNova 正在進行系統維護"}</h1>
          {state.reason && <p className="mt-3 text-sm font-semibold text-[#92400e]">維護原因：{state.reason}</p>}
          <p className="mx-auto mt-4 max-w-xl whitespace-pre-line text-sm leading-7 text-slate-300 sm:text-base">{state.description || "我們正在進行系統維護與更新。"}</p>

          {state.notice && <p className="mx-auto mt-5 max-w-xl rounded-2xl border border-amber-200/15 bg-amber-300/[0.07] px-4 py-3 text-sm leading-6 text-[#92400e]">{state.notice}</p>}

          <MaintenanceCountdown targetAt={state.estimatedRecoveryAt} />

          <div className="mx-auto mt-6 grid max-w-xl gap-3 text-left sm:grid-cols-2">
            {state.startedAt && <div className="rounded-2xl border border-[#e2e8f0] bg-white/[0.035] p-4"><p className="text-[11px] font-bold uppercase tracking-wider text-slate-400">開始時間</p><p className="mt-1 text-sm font-semibold text-slate-700">{startedLabel}</p></div>}
            <div className={`rounded-2xl border border-amber-200/20 bg-amber-300/[0.06] p-4${state.startedAt ? "" : " sm:col-span-2"}`}><p className="text-[11px] font-bold uppercase tracking-wider text-[#92400e]/75">預計恢復時間（台灣時間）</p><p className="mt-1 text-sm font-semibold text-[#92400e]">{recoveryLabel ?? "尚未公告"}</p>{!recoveryLabel && <p className="mt-1 text-xs leading-5 text-[#92400e]/70">恢復時間尚未公告，請稍候再回來查看。</p>}</div>
          </div>

          <div className="mx-auto mt-6 max-w-xl rounded-2xl border border-cyan-200/15 bg-cyan-300/[0.045] px-4 py-3 text-sm leading-6 text-[#0b6fa4]">
            <p className="font-bold">你的帳號沒有被登出</p>
            <p className="mt-1 text-xs text-[#0b6fa4]/70">帳號與學習資料都會保留，維護完成後重新整理即可繼續使用。</p>
          </div>
        </div>
      </section>
    </main>
  );
}
