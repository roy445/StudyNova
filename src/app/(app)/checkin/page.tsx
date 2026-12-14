"use client";

import { useState } from "react";
import CheckinCalendar from "@/components/CheckinCalendar";
import { apiPost, useApi } from "@/lib/api";
import { announceNovaBalance } from "@/lib/nova-balance";

type Status = {
  today: string; daysInMonth: number; dayOfMonth: number; signedToday: boolean;
  count: number; streak: number; earnedThisMonth: number; monthTotal: number;
  todayReward: number; nextMilestone: { at: number; bonus: number } | null;
  fullAttendancePossible: boolean; signedDates: string[];
};

export default function CheckinPage() {
  const status = useApi<Status>("/checkin");
  const [busy, setBusy] = useState(false);
  const [justSigned, setJustSigned] = useState<number | null>(null);
  const [granted, setGranted] = useState<number | null>(null);
  const data = status.data;
  if (!data) return <div className="mx-auto max-w-2xl p-4 text-sm text-muted">載入簽到月曆…</div>;
  const [year, month] = data.today.split("-").map(Number);
  async function sign() {
    if (busy || data!.signedToday) return;
    setBusy(true);
    try {
      const res = await apiPost<Status & { granted: number; balance: number }>("/checkin", {});
      setGranted(res.granted);
      setJustSigned(data!.dayOfMonth);
      announceNovaBalance(res.balance);
      status.reload();
    } finally { setBusy(false); }
  }
  return (
    <div className="mx-auto max-w-2xl space-y-4 p-4">
      <section className="game-card p-4 sm:p-5">
        <h1 className="text-xl font-black text-[#1E293B]">每日簽到</h1>
        <p className="mt-1 text-sm text-muted">
          越簽越多：第 1–7 天 +10、8–14 天 +15、15–21 天 +20、22–28 天 +25、29 天起 +30；
          第 7／14／21 天里程碑 +50／+80／+120；<strong className="text-[#b45309]">整個月不中斷全勤，額外 +1000 Nova</strong>。
        </p>
        <p className="mt-2 text-sm font-bold">
          本月已簽 {data.count} / {data.daysInMonth} 天・連續 {data.streak} 天・已獲得 {data.earnedThisMonth} Nova
          {data.fullAttendancePossible ? "・全勤進行中，簽滿再 +1000" : "・本月全勤已中斷"}
        </p>
        {data.nextMilestone && <p className="mt-1 text-xs font-bold text-[var(--mint-teal-dark)]">下一個里程碑：第 {data.nextMilestone.at} 天額外 +{data.nextMilestone.bonus} Nova</p>}
        <button onClick={sign} disabled={busy || data.signedToday}
          className="mt-3 rounded-full border-2 border-[#1e293b] bg-[#fef3c7] px-5 py-2.5 text-sm font-extrabold text-[#92400e] shadow-[0_3px_0_#1e293b] disabled:opacity-60">
          {data.signedToday ? (granted ? `今日已簽到 +${granted} Nova` : "今日已簽到") : `今日簽到 +${data.todayReward} Nova`}
        </button>
      </section>
      <section className="game-card p-4 sm:p-5" aria-label="簽到月曆">
        <h2 className="mb-2 text-base font-black">{year} 年 {month} 月</h2>
        <CheckinCalendar year={year} month={month} daysInMonth={data.daysInMonth} todayDay={data.dayOfMonth} signedDates={data.signedDates} justSignedDay={justSigned} />
      </section>
    </div>
  );
}
