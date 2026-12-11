"use client";

import Link from "next/link";
import { useRouter } from "next/navigation";
import { useState } from "react";
import { Badge, Card, EmptyState, ErrorState, Skeleton } from "@/components/ui";
import { formatTaipeiDateTime } from "@/lib/date-time";
import { apiPost, useApi } from "@/lib/api";

const studentTitle = (value: string) => value.replace(/^\s*\d{3,4}學年度\s*/, "");

type Activity = { id: string; name: string; description: string; educationLevel: string; grade: number; semester: string; examName: string; scope: string; openAt: string | null; closeAt: string | null; effectiveStatus: string; subjects: Array<{ id: string; subject: string; chapters: string[]; units: string[] }> };

function studentDescription() { return "依本次段考範圍整理題目，完成作答後可查看詳解與學習進度。" }
/** Subject identity: solid left-bar color + soft tint background (no gradients). 國文 teal / 自然 teal / 公民 teal / 英文 sky / 數學 sky / 地理 sky / 歷史 coral / 社會 coral. */
function subjectBar(subject: string) {
  const value = subject.toLocaleLowerCase();
  if (value.includes("國文") || value.includes("語文")) return "#0e9f8a";
  if (value.includes("自然") || value.includes("理化") || value.includes("生物")) return "#0e9f8a";
  if (value.includes("英文") || value.includes("英語")) return "#4aa8d8";
  if (value.includes("數學")) return "#4aa8d8";
  if (value.includes("公民")) return "#0e9f8a";
  if (value.includes("地理")) return "#4aa8d8";
  if (value.includes("歷史")) return "#e85a4a";
  if (value.includes("社會")) return "#e85a4a";
  return "#64748b";
}
function subjectTint(subject: string) {
  const value = subject.toLocaleLowerCase();
  if (value.includes("國文") || value.includes("語文")) return "#d9f2ee";
  if (value.includes("自然") || value.includes("理化") || value.includes("生物")) return "#d9f2ee";
  if (value.includes("英文") || value.includes("英語")) return "#e3f3fb";
  if (value.includes("數學")) return "#e3f3fb";
  if (value.includes("公民")) return "#d9f2ee";
  if (value.includes("地理")) return "#e3f3fb";
  if (value.includes("歷史")) return "#ffe4e0";
  if (value.includes("社會")) return "#ffe4e0";
  return "#f4faf9";
}

const statusLabel: Record<string, { label: string; tone: "green" | "gold" | "rose" | "muted" | "cyan" }> = {
  open: { label: "開放中", tone: "green" },
  scheduled: { label: "預約開放", tone: "gold" },
  closed: { label: "已關閉", tone: "muted" },
  pending_review: { label: "題目審核中", tone: "gold" },
  draft: { label: "準備中", tone: "muted" },
  archived: { label: "已封存", tone: "muted" },
};

export default function ExamPrepPage() {
  const router = useRouter();
  const api = useApi<{ timezone: string; profile: { schoolLevel: string | null; grade: number | null } | null; activities: Activity[] }>("/exam-prep/available");
  const [pkOpen, setPkOpen] = useState(false);
  const [joinOpen, setJoinOpen] = useState(false);
  const [selectedActivityId, setSelectedActivityId] = useState("");
  const [selectedSubjectId, setSelectedSubjectId] = useState("");
  const [roomCode, setRoomCode] = useState("");
  const [pkBusy, setPkBusy] = useState(false);
  async function createPkRoom() {
    if (!selectedActivityId) return;
    const activity = api.data?.activities.find((item) => item.id === selectedActivityId);
    const subject = activity?.subjects.find((item) => item.id === selectedSubjectId) ?? activity?.subjects[0];
    if (!activity || !subject) return;
    setPkBusy(true);
    try {
      const result = await apiPost<{ roomId: string; activityId: string }>("/exam-pk/rooms", { activityId: activity.id, subjectId: selectedSubjectId || null, maxPlayers: 50, durationMinutes: 50 });
      router.push(`/exam-prep/${result.activityId}/pk?roomId=${result.roomId}`);
    } finally {
      setPkBusy(false);
    }
  }
  async function joinPkRoom() {
    if (!/^\d{6}$/.test(roomCode)) return;
    setPkBusy(true);
    try {
      const result = await apiPost<{ roomId: string; activityId: string }>(`/exam-pk/room-codes/${roomCode}/join`, {});
      router.push(`/exam-prep/${result.activityId}/pk?roomId=${result.roomId}`);
    } finally {
      setPkBusy(false);
    }
  }
  return <div className="space-y-6 pb-24"><header className="rounded-[28px] border-[3px] border-[#1e293b] bg-[var(--mint-teal-soft)] p-6 shadow-[0_4px_0_#1e293b] sm:p-8"><p className="text-xs font-black tracking-[.25em] text-[var(--mint-teal-dark)]">STUDYNOVA · EXAM PREP</p><h1 className="mt-3 text-3xl font-black sm:text-4xl">今天想來點刷刷題</h1><p className="mt-3 max-w-2xl text-sm leading-7 text-muted">把不會的題目找出來，把會的題目練熟。所有開放時間以 {api.data?.timezone ?? "Asia/Taipei"} 判定。</p><div className="mt-6 flex flex-wrap gap-3"><button type="button" onClick={() => { const first = api.data?.activities.find((item) => item.effectiveStatus === "open") ?? api.data?.activities[0]; setSelectedActivityId(first?.id ?? ""); setSelectedSubjectId(first?.subjects[0]?.id ?? ""); setPkOpen(true); }} className="rounded-xl border border-[var(--mint-teal)]/40 bg-[var(--mint-teal-soft)] px-4 py-3 text-sm font-bold text-[var(--mint-teal-dark)] transition hover:-translate-y-0.5 hover:border-[var(--mint-teal)]">建立段考 PK 房</button><button type="button" onClick={() => setJoinOpen(true)} className="rounded-xl border border-[var(--mint-teal)]/40 bg-[var(--mint-teal-soft)] px-4 py-3 text-sm font-bold text-[var(--mint-teal-dark)] transition hover:-translate-y-0.5 hover:border-[var(--mint-teal)]">輸入 PK 房號</button></div></header>
    {pkOpen && <div className="fixed inset-0 z-[80] grid overflow-y-auto bg-black/50 p-4"><div className="m-auto w-full max-w-lg rounded-[28px] border-2 border-[#1e293b] bg-white p-5 shadow-[0_4px_0_#1e293b]"><div className="flex items-center justify-between"><div><p className="text-xs tracking-[.2em] text-[var(--mint-teal-dark)]">EXAM PREP · PK</p><h2 className="mt-1 text-xl font-black">建立段考 PK 房</h2></div><button type="button" onClick={() => setPkOpen(false)} className="rounded-lg px-2 py-1 text-muted hover:bg-[#f1f5f9]" aria-label="關閉">×</button></div><p className="mt-2 text-sm text-muted">選擇目前開放的段考活動與科目，建立後房號會保留在「我的房間」。</p><div className="mt-4 space-y-3"><label className="block text-sm">段考活動<select value={selectedActivityId} onChange={(event) => { setSelectedActivityId(event.target.value); setSelectedSubjectId(api.data?.activities.find((item) => item.id === event.target.value)?.subjects[0]?.id ?? ""); }} className="mt-1 w-full rounded-xl border border-[#e2e8f0] bg-[#f1f5f9] p-3">{api.data?.activities.filter((item) => item.effectiveStatus === "open").map((item) => <option key={item.id} value={item.id}>{studentTitle(item.name)}・{item.examName}</option>)}</select></label><label className="block text-sm">作答科目<select value={selectedSubjectId} onChange={(event) => setSelectedSubjectId(event.target.value)} className="mt-1 w-full rounded-xl border border-[#e2e8f0] bg-[#f1f5f9] p-3">{api.data?.activities.find((item) => item.id === selectedActivityId)?.subjects.map((item) => <option key={item.id} value={item.id}>{item.subject}</option>)}</select></label></div><div className="mt-5 flex justify-end gap-2"><button type="button" onClick={() => setPkOpen(false)} className="rounded-xl px-4 py-2 text-sm text-muted hover:bg-[#f1f5f9]">取消</button><button type="button" disabled={pkBusy || !selectedActivityId || !selectedSubjectId} onClick={() => void createPkRoom()} className="rounded-xl bg-[var(--mint-teal-dark)] px-4 py-2 text-sm font-bold text-white disabled:opacity-50">{pkBusy ? "建立中…" : "建立並進入房間"}</button></div></div></div>}
    {joinOpen && <div className="fixed inset-0 z-[80] grid overflow-y-auto bg-black/50 p-4"><div className="m-auto w-full max-w-md rounded-[28px] border-2 border-[#1e293b] bg-white p-5 shadow-[0_4px_0_#1e293b]"><div className="flex items-center justify-between"><h2 className="text-xl font-black">輸入 PK 房號</h2><button type="button" onClick={() => setJoinOpen(false)} className="rounded-lg px-2 py-1 text-muted hover:bg-[#f1f5f9]" aria-label="關閉">×</button></div><p className="mt-2 text-sm text-muted">輸入同學分享的六位數房號，加入後刷新頁面也會保留。</p><input inputMode="numeric" maxLength={6} value={roomCode} onChange={(event) => setRoomCode(event.target.value.replace(/\D/g, "").slice(0, 6))} placeholder="例如 482193" className="mt-4 w-full rounded-xl border border-[#e2e8f0] bg-[#f1f5f9] p-3 font-mono tracking-[.25em]" /><div className="mt-5 flex justify-end gap-2"><button type="button" onClick={() => setJoinOpen(false)} className="rounded-xl px-4 py-2 text-sm text-muted hover:bg-[#f1f5f9]">取消</button><button type="button" disabled={pkBusy || roomCode.length !== 6} onClick={() => void joinPkRoom()} className="rounded-xl bg-[var(--mint-teal-dark)] px-4 py-2 text-sm font-bold text-white disabled:opacity-50">{pkBusy ? "加入中…" : "加入房間"}</button></div></div></div>}
    {api.loading && <Card><Skeleton lines={6} /></Card>}
    {api.error && <ErrorState message={api.error} onRetry={api.reload} />}
    {api.data && !api.data.activities.length && <EmptyState icon="⌁" title="目前沒有可查看的段考活動" hint="管理員建立並開放段考衝刺活動後，活動會出現在這裡。" />}
    {api.data?.activities.map((activity) => { const status = statusLabel[activity.effectiveStatus] ?? statusLabel.draft; return <Link href={`/exam-prep/${activity.id}`} key={activity.id} className="group block"><div className="overflow-hidden rounded-[28px] border-2 border-[#1e293b] bg-white shadow-[0_4px_0_#1e293b] transition group-hover:-translate-y-0.5" style={{ borderLeft: `6px solid ${subjectBar(activity.subjects[0]?.subject ?? "數學")}`, backgroundColor: subjectTint(activity.subjects[0]?.subject ?? "數學") }}><Card className="!border-0 !bg-transparent shadow-none" title={studentTitle(activity.name)} subtitle={`${activity.examName}・${activity.educationLevel === "senior" ? "高中" : "國中"}${activity.grade}${activity.semester ? `・${activity.semester}` : ""}`}><div className="flex flex-wrap items-center gap-2"><Badge tone={status.tone}>{status.label}</Badge>{activity.openAt && <span className="text-xs text-muted">開放：{formatTaipeiDateTime(activity.openAt)}</span>}{activity.closeAt && <span className="text-xs text-muted">截止：{formatTaipeiDateTime(activity.closeAt)}</span>}</div><p className="mt-3 text-sm leading-6 text-muted">{studentDescription()}</p><div className="mt-4 flex flex-wrap gap-2">{activity.subjects.map((subject) => <span key={subject.subject} className="rounded-full border-2 border-[#1e293b] bg-white px-3 py-1.5 text-xs font-semibold text-[#334155]">{subject.subject}</span>)}</div><p className="mt-4 text-sm font-semibold text-[var(--mint-teal-dark)]">查看活動資訊 →</p></Card></div></Link>; })}
  </div>;
}
