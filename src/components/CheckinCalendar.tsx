"use client";

import { checkinDailyReward, CHECKIN_MILESTONES } from "@/lib/checkin-rewards";

/**
 * Month calendar with stamp marks (Wei 2026-12-14: 月曆樣式，簽到會有印章).
 * Signed days get a rotated red stamp; today highlighted; future dimmed.
 * Stamp-in animation respects prefers-reduced-motion via CSS class.
 */
export default function CheckinCalendar({ year, month, daysInMonth, todayDay, signedDates, justSignedDay }: {
  year: number; month: number; daysInMonth: number; todayDay: number;
  signedDates: string[]; justSignedDay?: number | null;
}) {
  const signed = new Set(signedDates.map((d) => Number(d.slice(8, 10))));
  const firstWeekday = new Date(Date.UTC(year, month - 1, 1)).getUTCDay();
  const cells: Array<number | null> = [...Array(firstWeekday).fill(null), ...Array.from({ length: daysInMonth }, (_, i) => i + 1)];
  // reward shown per day = daily tier for that nth check-in if signed in order;
  // for unsigned/future show tier by calendar day as guide.
  const signedOrder = new Map([...signed].sort((a, b) => a - b).map((d, i) => [d, i + 1]));
  return (
    <div>
      <div className="grid grid-cols-7 gap-1 text-center text-[11px] font-bold text-muted" aria-hidden="true">
        {["日", "一", "二", "三", "四", "五", "六"].map((d) => <div key={d} className="py-1">{d}</div>)}
      </div>
      <div className="grid grid-cols-7 gap-1" role="grid" aria-label={`${year} 年 ${month} 月簽到月曆`}>
        {cells.map((day, i) => {
          if (day === null) return <div key={`x${i}`} />;
          const isSigned = signed.has(day);
          const isToday = day === todayDay;
          const isFuture = day > todayDay;
          const nth = signedOrder.get(day) ?? day;
          const reward = checkinDailyReward(nth) + (CHECKIN_MILESTONES[nth] ?? 0);
          return (
            <div key={day} role="gridcell" aria-label={`${month} 月 ${day} 日${isSigned ? "，已簽到" : isToday ? "，今天" : isFuture ? "，未到" : "，未簽到"}`}
              className={`relative flex aspect-square flex-col items-center justify-center rounded-xl border text-sm ${isToday ? "border-2 border-[#0e9f8a] bg-[#ecfdf5] font-black" : "border-[#e2e8f0] bg-white"} ${isFuture ? "opacity-40" : ""}`}>
              <span className={isSigned ? "text-[#94a3b8]" : ""}>{day}</span>
              <span className="text-[9px] font-bold text-[#b45309]">+{reward}</span>
              {isSigned && (
                <span aria-hidden="true" className={`checkin-stamp pointer-events-none absolute inset-0 flex items-center justify-center ${justSignedDay === day ? "checkin-stamp-in" : ""}`}>
                  <span className="flex h-8 w-8 rotate-[-12deg] items-center justify-center rounded-full border-[2.5px] border-[#dc2626]/80 text-[11px] font-black text-[#dc2626]/90">簽</span>
                </span>
              )}
            </div>
          );
        })}
      </div>
      <style>{`
        @keyframes checkin-stamp-in { 0% { transform: scale(2.2); opacity: 0; } 60% { transform: scale(0.92); opacity: 1; } 100% { transform: scale(1); opacity: 1; } }
        .checkin-stamp-in { animation: checkin-stamp-in 0.45s ease-out; }
        @media (prefers-reduced-motion: reduce) { .checkin-stamp-in { animation: none; } }
      `}</style>
    </div>
  );
}
