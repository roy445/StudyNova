"use client";

import { useMemo, useState } from "react";
import CheckinCalendar from "@/components/CheckinCalendar";
import { useApi } from "@/lib/api";

type Row = { userId: string; displayName: string; novaId: string; signedDates: string[]; earned: number; count: number; signedToday: boolean; streak: number; fullMonth: boolean };
type Data = { month: string; daysInMonth: number; today: string; totalUsers: number; signedTodayCount: number; fullMonthCount: number; users: Row[] };

/** Admin check-in overview (Wei 2026-12-14): who signed, streaks, calendars, CSV. */
export default function AdminCheckinsPage() {
  const [month, setMonth] = useState("");
  const [search, setSearch] = useState("");
  const [filter, setFilter] = useState<"all" | "today" | "full">("all");
  const [openId, setOpenId] = useState<string | null>(null);
  const query = useApi<Data>(`/admin/checkins${month ? `?month=${month}` : ""}`);
  const data = query.data;
  const rows = useMemo(() => (data?.users ?? []).filter((u) =>
    (filter === "all" || (filter === "today" ? u.signedToday : u.fullMonth)) &&
    (u.displayName.includes(search) || u.novaId.includes(search))), [data, filter, search]);
  function exportCsv() {
    if (!data) return;
    const lines = ["顯示名稱,NOVA ID,本月簽到天數,連續天數,今日已簽,全勤,本月獲得Nova,簽到日期"];
    for (const u of rows) lines.push([u.displayName, u.novaId, u.count, u.streak, u.signedToday ? "是" : "否", u.fullMonth ? "是" : "否", u.earned, u.signedDates.join(" ")].join(","));
    const url = URL.createObjectURL(new Blob(["\ufeff" + lines.join("\n")], { type: "text/csv" }));
    const a = document.createElement("a"); a.href = url; a.download = `checkins-${data.month}.csv`; a.click();
    URL.revokeObjectURL(url);
  }
  if (!data) return <div className="p-4 text-sm text-muted">載入簽到情形…</div>;
  const [year, mon] = data.month.split("-").map(Number);
  const todayDay = data.today.startsWith(data.month) ? Number(data.today.slice(8, 10)) : data.daysInMonth;
  return (
    <div className="space-y-4 p-4">
      <h1 className="text-xl font-black">簽到情形</h1>
      <p className="text-sm text-muted">{data.month}・共 {data.totalUsers} 人簽到・今日已簽 {data.signedTodayCount} 人・全勤 {data.fullMonthCount} 人</p>
      <div className="flex flex-wrap items-center gap-2">
        <input type="month" value={month || data.month} onChange={(e) => setMonth(e.target.value)} className="rounded-xl border px-3 py-2 text-sm" aria-label="月份" />
        <input value={search} onChange={(e) => setSearch(e.target.value)} placeholder="搜尋名稱或 NOVA ID" className="rounded-xl border px-3 py-2 text-sm" />
        {(["all", "today", "full"] as const).map((f) => (
          <button key={f} onClick={() => setFilter(f)} className={`rounded-full border px-3 py-1.5 text-sm font-bold ${filter === f ? "bg-[#0e9f8a] text-white" : ""}`}>
            {f === "all" ? "全部" : f === "today" ? "今日已簽" : "全勤"}
          </button>
        ))}
        <button onClick={exportCsv} className="rounded-full border px-3 py-1.5 text-sm font-bold">匯出 CSV</button>
      </div>
      {rows.length === 0 && <p className="text-sm text-muted">這個月份還沒有人簽到。</p>}
      <div className="space-y-2">
        {rows.map((u) => (
          <div key={u.userId} className="rounded-2xl border bg-white p-3">
            <button onClick={() => setOpenId(openId === u.userId ? null : u.userId)} className="flex w-full flex-wrap items-center gap-x-3 gap-y-1 text-left text-sm">
              <strong>{u.displayName}</strong><span className="text-muted">{u.novaId}</span>
              <span>本月 {u.count}/{data.daysInMonth} 天</span><span>連續 {u.streak} 天</span>
              <span className={u.signedToday ? "font-bold text-[#0B7A6B]" : "text-[#dc2626]"}>{u.signedToday ? "今日已簽" : "今日未簽"}</span>
              {u.fullMonth && <span className="rounded-full bg-[#fef3c7] px-2 py-0.5 text-xs font-black text-[#92400e]">全勤 +1000</span>}
              <span className="ml-auto font-bold">+{u.earned} Nova</span>
            </button>
            {openId === u.userId && (
              <div className="mx-auto mt-3 max-w-md">
                <CheckinCalendar year={year} month={mon} daysInMonth={data.daysInMonth} todayDay={todayDay} signedDates={u.signedDates} />
              </div>
            )}
          </div>
        ))}
      </div>
    </div>
  );
}
