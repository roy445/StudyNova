"use client";

import { useState } from "react";
import { apiPost, useApi } from "@/lib/api";
import { announceNovaBalance } from "@/lib/nova-balance";

type CheckinStatus = {
  daysInMonth: number; dayOfMonth: number; signedToday: boolean; count: number;
  streak: number; earnedThisMonth: number; monthTotal: number; todayReward: number;
  nextMilestone: { at: number; bonus: number } | null; fullAttendancePossible: boolean;
};

/** Daily check-in card: today reward, month progress, next milestone (Wei 2026-12-14). */
export default function DailyCheckinCard() {
  const status = useApi<CheckinStatus>("/checkin");
  const [busy, setBusy] = useState(false);
  const [justGranted, setJustGranted] = useState<number | null>(null);
  const data = status.data;
  if (!data) return null;
  const pct = Math.min(100, Math.round((data.count / data.daysInMonth) * 100));
  async function sign() {
    if (busy || data!.signedToday) return;
    setBusy(true);
    try {
      const res = await apiPost<CheckinStatus & { granted: number; balance: number }>("/checkin", {});
      setJustGranted(res.granted);
      announceNovaBalance(res.balance);
      status.reload();
    } finally { setBusy(false); }
  }
  return (
    <section aria-label="每日簽到" className="game-card p-4 sm:p-5">
      <div className="flex items-center justify-between gap-3">
        <div className="min-w-0">
          <h2 className="text-base font-black text-[#1E293B]"><a href="/checkin" className="hover:underline">每日簽到月曆 →</a></h2>
          <p className="mt-1 text-sm text-muted">
            本月已簽 {data.count} / {data.daysInMonth} 天・連續 {data.streak} 天・已獲得 {data.earnedThisMonth} Nova
            {data.fullAttendancePossible ? "・全勤額外 +1000" : ""}
          </p>
          {data.nextMilestone && !data.signedToday && (
            <p className="mt-0.5 text-xs font-bold text-[var(--mint-teal-dark)]">下一個里程碑：第 {data.nextMilestone.at} 天額外 +{data.nextMilestone.bonus} Nova</p>
          )}
        </div>
        <button onClick={sign} disabled={busy || data.signedToday}
          className="shrink-0 rounded-full border-2 border-[#1e293b] bg-[#fef3c7] px-4 py-2 text-sm font-extrabold text-[#92400e] shadow-[0_3px_0_#1e293b] disabled:opacity-60">
          {data.signedToday ? (justGranted ? `已簽到 +${justGranted} Nova` : "今日已簽到") : `簽到 +${data.todayReward} Nova`}
        </button>
      </div>
      <div className="mt-3 h-2 overflow-hidden rounded-full bg-[#e2e8f0]" role="progressbar" aria-valuenow={pct} aria-valuemin={0} aria-valuemax={100} aria-label="本月簽到進度">
        <div className="h-full rounded-full bg-[var(--mint-teal)] transition-all" style={{ width: `${pct}%` }} />
      </div>
    </section>
  );
}
