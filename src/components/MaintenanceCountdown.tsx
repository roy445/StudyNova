"use client";

import { useSyncExternalStore } from "react";
import { getMaintenanceCountdownParts } from "@/lib/maintenance";

function subscribeToClock(onTick: () => void) {
  const timer = window.setInterval(onTick, 1_000);
  return () => window.clearInterval(timer);
}

function getClockSnapshot() {
  return Date.now();
}

function getServerClockSnapshot() {
  return 0;
}

function ClockUnit({ value, label }: { value: string; label: string }) {
  return (
    <div className="min-w-0 rounded-xl border border-amber-200/15 bg-[#080d1c]/80 px-2 py-2 sm:px-3">
      <span className="block font-mono text-2xl font-black tabular-nums tracking-wider text-amber-100 sm:text-3xl">{value}</span>
      <span className="mt-0.5 block text-[10px] font-semibold text-slate-400">{label}</span>
    </div>
  );
}

function TickingCountdown({ targetAt }: { targetAt: string }) {
  const now = useSyncExternalStore(subscribeToClock, getClockSnapshot, getServerClockSnapshot);

  const parts = now === 0 ? null : getMaintenanceCountdownParts(targetAt, now);
  if (now !== 0 && !parts) {
    return <p role="status" className="mt-4 text-xs text-rose-200">預計恢復時間資料無效，請管理員檢查設定。</p>;
  }

  const values = parts
    ? [String(parts.days).padStart(2, "0"), String(parts.hours).padStart(2, "0"), String(parts.minutes).padStart(2, "0"), String(parts.seconds).padStart(2, "0")]
    : ["--", "--", "--", "--"];

  return (
    <div className="mx-auto mt-5 w-full max-w-xl rounded-2xl border border-amber-200/25 bg-amber-300/[0.06] p-4 text-center sm:p-5" role="timer" aria-live="off" aria-label="距離預計恢復時間倒數">
      <p className="mb-3 text-sm font-black tracking-wide text-amber-100">距離預計恢復</p>
      <div className="grid grid-cols-4 gap-2">
        <ClockUnit value={values[0]} label="日" />
        <ClockUnit value={values[1]} label="時" />
        <ClockUnit value={values[2]} label="分" />
        <ClockUnit value={values[3]} label="秒" />
      </div>
      {parts?.expired && <p className="mt-3 text-xs text-amber-100">已到預計恢復時間，請稍候重新整理查看公告。</p>}
    </div>
  );
}

export function MaintenanceCountdown({ targetAt }: { targetAt: string | null }) {
  if (!targetAt) {
    return (
      <div className="mx-auto mt-5 w-full max-w-xl rounded-2xl border border-white/10 bg-white/[0.03] p-4 text-center sm:p-5" role="status">
        <p className="text-sm font-bold text-slate-200">預計恢復時間尚未公告</p>
        <p className="mt-1 text-xs leading-5 text-slate-400">目前尚未公告恢復時間，維護完成後請重新整理查看。</p>
      </div>
    );
  }
  return <TickingCountdown targetAt={targetAt} />;
}
