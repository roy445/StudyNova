"use client";

import { useEffect, useState } from "react";
import Link from "next/link";
import { Badge, Button, Card, ErrorState, Skeleton, useToast } from "@/components/ui";
import { UserAvatar } from "@/components/UserAvatar";
import { apiDelete, apiPost, errorMessage, useApi } from "@/lib/api";

type Me = { user: { userId: string; displayName: string; avatarSeed: string; avatarChoice: string; equippedFrameCode: string | null }; settings?: { schoolLevel?: string | null } | null };
type Source = { config: { minQuestions: number; maxQuestions: number; minTimeSec: number; maxTimeSec: number }; sources?: unknown[] };
type Room = { id: string; name: string; roomCode: string; shareToken: string; status: string; visibility?: string; matchId: string | null; hostId: string; playerCount: number; maxPlayers: number; matchStatus: string };
type MatchData = { match: { id: string; status: string; subject: string; questionCount: number; questionTimeSec: number; currentQuestion: number; startsAt: string | null; finishedAt: string | null }; room: { id: string; name: string; roomCode: string; shareToken: string; status: string; maxPlayers: number; hostId: string } | null; me: { userId: string; score: number; combo: number; correctCount: number; answeredCount: number; rank: number | null }; players: Array<{ userId: string; displayName: string; avatarSeed?: string; avatarChoice: string; equippedFrameCode: string | null; role: string; score: number; combo: number; correctCount: number; answeredCount: number; rank: number | null }>; questions: Array<{ id: string; orderIndex: number; stem: string; options: string[] }>; answerReview?: Array<{ questionId: string; selectedOption: string; isCorrect: boolean; correctAnswer: string; explanation: string }>; };

type Flash = { kind: "correct" | "wrong"; text: string; id: number } | null;

export default function PkPage() {
  const toast = useToast();
  const me = useApi<Me>("/auth/me");
  const source = useApi<Source>("/pk/sources");
  const rooms = useApi<{ rooms: Room[] }>("/pk/rooms/mine");
  const [matchId, setMatchId] = useState<string | null>(null);
  const [searching, setSearching] = useState(false);
  const [mode, setMode] = useState<"1v1" | "2v2">("1v1");
  // 學段預設跟著使用者設定（/auth/me 的 settings.schoolLevel），手動改過就以手動選擇為準。
  const [gradeLevelChoice, setGradeLevelChoice] = useState<"JUNIOR_HIGH" | "SENIOR_HIGH" | null>(null);
  const gradeLevel = gradeLevelChoice ?? (me.data?.settings?.schoolLevel === "senior" ? "SENIOR_HIGH" : "JUNIOR_HIGH");
  const [difficulty, setDifficulty] = useState("normal");
  const [roomName, setRoomName] = useState("我的 PK 房");
  const [roomVisibility, setRoomVisibility] = useState<"public" | "private">("public");
  const [roomPassword, setRoomPassword] = useState("");
  const [allowLateJoin, setAllowLateJoin] = useState(false);
  const [roomBusy, setRoomBusy] = useState(false);
  const [flash, setFlash] = useState<Flash>(null);
  const [answered, setAnswered] = useState<Record<string, boolean>>({});
  const [selectedOption, setSelectedOption] = useState<string | null>(null);
  const [skipped, setSkipped] = useState<Record<string, boolean>>({});
  const match = useApi<MatchData>(matchId ? `/pk/matches/${matchId}` : null, [matchId]);
  const status = useApi<{ matched: boolean; matchId: string | null; queue: { status: string } | null }>(searching && !matchId ? "/pk/matchmaking/status" : null, [searching, matchId]);

  const current = match.data?.questions[match.data.me.answeredCount] ?? null;
  const reviewReady = Boolean(match.data && (match.data.match.status === "completed" || match.data.me.answeredCount >= match.data.match.questionCount));
  const opponent = match.data?.players.find((player) => player.userId !== me.data?.user.userId && player.role !== "bot") ?? match.data?.players.find((player) => player.userId !== me.data?.user.userId) ?? null;

  useEffect(() => {
    if (!searching || matchId) return;
    const timer = window.setInterval(() => { if (document.visibilityState === "visible") void status.reload(); }, 3000);
    return () => window.clearInterval(timer);
  }, [searching, matchId, status]);

  useEffect(() => {
    if (status.data?.matched && status.data.matchId) {
      window.setTimeout(() => {
        setMatchId(status.data?.matchId ?? null);
        setSearching(false);
      }, 0);
    }
  }, [status.data]);

  useEffect(() => {
    if (!matchId) return;
    // SSE pushes updates when it can; this poll is only the cross-instance
    // fallback, so 2.5s (and visible-only) is plenty and halves invocations.
    const timer = window.setInterval(() => { if (document.visibilityState === "visible") void match.reload(); }, 2500);
    const events = new EventSource(`/api/v1/pk/matches/${matchId}/events`);
    events.onmessage = () => void match.reload();
    events.onerror = () => undefined;
    return () => { window.clearInterval(timer); events.close(); };
  }, [matchId, match]);

  async function join() {
    setSearching(true);
    try {
      const result = await apiPost<{ matched: boolean; matchId?: string }>("/pk/matchmaking/join", { mode, gradeLevel, difficulty, teamMode: mode === "1v1" ? "solo" : "team", idempotencyKey: `${Date.now()}-${crypto.randomUUID()}` });
      if (result.matchId) { setMatchId(result.matchId); setSearching(false); }
      else toast.push("info", "已進入配對，找到同學後會直接開始對戰");
    } catch (error) { setSearching(false); toast.push("error", errorMessage(error)); }
  }

  async function cancel() {
    try { await apiPost("/pk/matchmaking/cancel", {}); setSearching(false); toast.push("success", "已取消配對"); } catch (error) { toast.push("error", errorMessage(error)); }
  }

  async function createRoom() {
    if (roomVisibility === "private" && !roomPassword.trim()) { toast.push("error", "私人房間請設定房間密碼"); return; }
    setRoomBusy(true);
    try {
      const result = await apiPost<{ match: { id: string }; room: Room }>("/pk/rooms", { name: roomName.trim() || "我的 PK 房", visibility: roomVisibility, password: roomPassword, maxPlayers: mode === "1v1" ? 2 : 4, mode, teamMode: mode === "1v1" ? "solo" : "team", gradeLevel, difficulty, allowLateJoin, allowSpectators: false, showRanking: true, inviteIds: [], sourceType: "bank", sourceId: null, questionBankId: null });
      setMatchId(result.match.id);
      void rooms.reload();
      toast.push("success", `房間已建立，房號 ${result.room.roomCode}`);
    } catch (error) { toast.push("error", errorMessage(error)); }
    finally { setRoomBusy(false); }
  }

  async function deleteRoom(room: Pick<Room, "id">) {
    setRoomBusy(true);
    try { await apiDelete(`/pk/rooms/${room.id}`); await rooms.reload(); toast.push("success", "PK 房已刪除"); }
    catch (error) { toast.push("error", errorMessage(error)); }
    finally { setRoomBusy(false); }
  }

  async function kickPlayer(roomId: string, userId: string) {
    try { await apiPost(`/pk/rooms/${roomId}/kick`, { userId }); await match.reload(); toast.push("success", "已將成員踢出房間"); }
    catch (error) { toast.push("error", errorMessage(error)); }
  }

  async function submitCurrent(option: string, isSkipped = false) {
    if (!matchId || !current || answered[current.id] || match.data?.match.status !== "in_progress") return;
    const questionId = current.id;
    setAnswered((value) => ({ ...value, [questionId]: true }));
    try {
      const result = await apiPost<{ isCorrect: boolean; finished: boolean }>(`/pk/matches/${matchId}/answer`, { questionId, selectedOption: isSkipped ? "__SKIPPED__" : option, responseMs: 0, idempotencyKey: `${matchId}:${questionId}:${isSkipped ? "skip" : option}` });
      if (isSkipped) setSkipped((value) => ({ ...value, [questionId]: true }));
      setSelectedOption(null);
      setFlash({ kind: isSkipped ? "wrong" : "correct", text: isSkipped ? "已略過，進入下一題" : "答案已送出，完成全部題目後統一對答案", id: Date.now() });
      window.setTimeout(() => setFlash(null), 1400);
      await match.reload();
    } catch (error) {
      setAnswered((value) => ({ ...value, [questionId]: false }));
      toast.push("error", errorMessage(error));
    }
  }
  function chooseOption(option: string) {
    if (!current || answered[current.id] || match.data?.match.status !== "in_progress") return;
    setSelectedOption(option);
  }
  if (matchId && match.data) {
    const finished = match.data.match.status === "completed";
    return <main className="mx-auto max-w-6xl space-y-4 pb-24"><div className="flex items-center justify-between"><Link href="/dashboard" className="text-xs text-[var(--mint-teal-dark)] hover:underline">← 返回學習中心</Link><Badge tone={finished ? "gold" : "green"}>{finished ? "對戰結束" : match.data.match.status === "countdown" ? "準備開始" : "即時對戰"}</Badge></div><Card className="overflow-hidden border border-[var(--mint-line)] border-t-[6px] border-t-[var(--mint-coral)] bg-white"><div className="grid gap-4 md:grid-cols-[1fr_auto_1fr] md:items-center"><PlayerCard player={match.data.players.find((player) => player.userId === me.data?.user.userId) ?? null} label="你" self /><div className="text-center"><p className="text-xs font-black tracking-[.3em] text-[#d33131]">LIVE PK</p><p className="mt-2 text-3xl font-black text-[#1e293b]">{match.data.me.score} <span className="text-base text-muted">VS</span> {opponent?.score ?? 0}</p><p className="mt-1 text-xs text-muted">第 {Math.min(match.data.match.questionCount, match.data.me.answeredCount + 1)}／{match.data.match.questionCount} 題</p></div><PlayerCard player={opponent} label="對手" /></div></Card>{match.data.room && match.data.room.hostId === me.data?.user.userId && <Card title="房主管理" subtitle="等待開始時可刪除房間；你也可以把成員踢出。"><div className="flex flex-wrap gap-2">{match.data.players.filter((player) => player.userId !== me.data?.user.userId && player.role === "player").map((player) => <Button key={player.userId} size="sm" variant="outline" onClick={() => void kickPlayer(match.data!.room!.id, player.userId)}>踢出 {player.displayName}</Button>)}{["waiting", "matching"].includes(match.data.match.status) && <Button size="sm" variant="danger" loading={roomBusy} onClick={() => void deleteRoom({ id: match.data!.room!.id })}>刪除房間</Button>}</div></Card>}{flash && <div key={flash.id} className={`pk-answer-feedback ${flash.kind === "correct" ? "pk-answer-correct" : "pk-answer-wrong"}`}>{flash.text}</div>}{finished && !reviewReady ? <Card title="本場對戰已結束" subtitle="雙方最後成績已同步完成。"><div className="grid gap-3 sm:grid-cols-2"><ScoreBox label="你的成績" value={`${match.data.me.score} 分・答對 ${match.data.me.correctCount} 題`} /><ScoreBox label="對手成績" value={`${opponent?.score ?? 0} 分・答對 ${opponent?.correctCount ?? 0} 題`} /></div><Button className="mt-4" onClick={() => { setMatchId(null); setAnswered({}); setFlash(null); }}>再來一場</Button></Card> : <Card title={reviewReady ? "完成作答，現在對答案" : current ? `第 ${current.orderIndex + 1} 題／${match.data.match.questionCount}` : "等待題目同步"} subtitle={reviewReady ? "以下顯示每題你的答案、正確答案與解析。" : match.data.match.status === "countdown" ? "倒數結束後開始作答" : "先選一個選項；按下一題才會送出，亦可略過。"}>{reviewReady ? <div className="space-y-3">{match.data.answerReview?.map((item, index) => <div key={item.questionId} className={`rounded-2xl border p-4 ${item.isCorrect ? "border-[#a7f3d0] bg-[#ecfdf5]" : "border-[#fecaca] bg-[#fef2f2]"}`}><p className="text-xs font-bold text-muted">第 {index + 1} 題・{item.isCorrect ? "答對" : "答錯"}</p><p className="mt-2 text-sm">你的答案：{item.selectedOption === "__SKIPPED__" ? "已略過" : item.selectedOption}</p><p className="mt-1 text-sm font-bold">正確答案：{item.correctAnswer}</p>{item.explanation && <p className="mt-2 whitespace-pre-wrap text-xs leading-6 text-muted">{item.explanation}</p>}</div>)}</div> : current ? <><div className="mb-4 flex flex-wrap gap-2 text-xs" aria-label="PK 顏色說明"><span className="rounded-full border border-[var(--mint-teal)]/40 bg-[var(--mint-teal-soft)] px-3 py-1 text-[var(--mint-teal-dark)]">藍：目前選取</span><span className="rounded-full border border-emerald-200/40 bg-emerald-400/15 px-3 py-1 text-[var(--mint-teal-dark)]">綠：已送出</span><span className="rounded-full border border-amber-200/40 bg-amber-400/15 px-3 py-1 text-[#92400e]">黃：已略過</span><span className="rounded-full border border-[var(--mint-line)] bg-[#f1f5f9] px-3 py-1 text-[var(--mint-muted)]">灰：未作答</span></div><p className="text-lg font-bold leading-8">{current.stem}</p><div className="mt-5 grid gap-3 sm:grid-cols-2">{current.options.map((option) => <button key={option} type="button" disabled={Boolean(answered[current.id]) || match.data?.match.status !== "in_progress"} onClick={() => chooseOption(option)} className={`rounded-2xl border p-4 text-left text-sm transition ${selectedOption === option ? "border-[var(--mint-teal)] bg-[var(--mint-teal-soft)] text-[var(--mint-teal-dark)] ring-2 ring-[var(--mint-teal)]/30" : "border-[var(--mint-line)] bg-white hover:-translate-y-0.5 hover:border-[var(--mint-teal)] hover:bg-[var(--mint-bg-soft)]"} disabled:cursor-not-allowed disabled:opacity-60`}>{option}</button>)}</div><div className="mt-5 flex flex-wrap justify-end gap-3"><Button variant="outline" disabled={Boolean(answered[current.id]) || match.data?.match.status !== "in_progress"} onClick={() => void submitCurrent("", true)}>略過</Button><Button disabled={!selectedOption || Boolean(answered[current.id]) || match.data?.match.status !== "in_progress"} onClick={() => void submitCurrent(selectedOption ?? "")}>{current.orderIndex + 1 === match.data.match.questionCount ? "送出並查看結果" : "下一題"}</Button></div></> : <Skeleton lines={4} />}</Card>}</main>;
  }

  return <main className="mx-auto max-w-3xl space-y-5 pb-24"><Link href="/dashboard" className="text-xs text-[var(--mint-teal-dark)] hover:underline">← 返回學習中心</Link><header className="rounded-[2rem] border border-[var(--mint-line)] border-t-[6px] border-t-[var(--mint-coral)] bg-white p-7 sm:p-10"><p className="text-xs font-black tracking-[.28em] text-[#d33131]">STUDYNOVA LIVE ARENA</p><h1 className="mt-3 text-3xl font-black text-[#1e293b] sm:text-5xl">跟同學直接開戰</h1><p className="mt-4 max-w-xl text-sm leading-7 text-[#334155]">不用另外建立房間。按下開始配對後，系統會尋找符合條件的同學，找到後直接進入雙方即時作答頁面。</p><div className="mt-6 grid gap-3 sm:grid-cols-3"><label className="rounded-xl border border-[var(--mint-line)] bg-[var(--mint-bg-soft)] p-3 text-xs">模式<select value={mode} onChange={(event) => setMode(event.target.value as "1v1" | "2v2")} className="mt-2 w-full rounded-lg border border-[var(--mint-line)] bg-white p-2"><option value="1v1">1 對 1</option><option value="2v2">2 對 2</option></select></label><label className="rounded-xl border border-[var(--mint-line)] bg-[var(--mint-bg-soft)] p-3 text-xs">學段<select value={gradeLevel} onChange={(event) => setGradeLevelChoice(event.target.value as "JUNIOR_HIGH" | "SENIOR_HIGH")} className="mt-2 w-full rounded-lg border border-[var(--mint-line)] bg-white p-2"><option value="JUNIOR_HIGH">國中</option><option value="SENIOR_HIGH">高中</option></select></label><label className="rounded-xl border border-[var(--mint-line)] bg-[var(--mint-bg-soft)] p-3 text-xs">難度<select value={difficulty} onChange={(event) => setDifficulty(event.target.value)} className="mt-2 w-full rounded-lg border border-[var(--mint-line)] bg-white p-2"><option value="easy">簡單</option><option value="normal">標準</option><option value="hard">困難</option></select></label></div>{searching ? <div className="mt-5"><div className="rounded-2xl border border-[var(--mint-teal)]/40 bg-[var(--mint-teal-soft)] p-5 text-center"><div className="mx-auto flex max-w-md items-center justify-between gap-3"><PlayerCard player={me.data ? { userId: me.data.user.userId, displayName: me.data.user.displayName, avatarSeed: me.data.user.avatarSeed, avatarChoice: me.data.user.avatarChoice, equippedFrameCode: me.data.user.equippedFrameCode, score: 0, combo: 0, correctCount: 0, answeredCount: 0, rank: null, role: "player" } : null} label="你" self /><span className="animate-pulse text-2xl text-[var(--mint-teal-dark)]">⇄</span><div className="text-center"><span className="pk-question-avatar pk-question-avatar-searching">?</span><p className="mt-2 text-xs text-muted">尋找同學中…</p></div></div><p className="mt-4 text-xs text-muted">配對成功後會自動跳轉到 PK 對戰頁面</p><Button variant="ghost" className="mt-3" onClick={() => void cancel()}>取消配對</Button></div></div> : <Button className="mt-6 !bg-[var(--mint-teal-dark)]" onClick={() => void join()}>開始配對，直接進入對戰</Button>}</header><Card title="自訂 PK 房間" subtitle="每個帳號最多同時建立 5 個房間；房主可刪除房間或踢出成員。"><div className="space-y-3"><div className="grid gap-3 sm:grid-cols-2"><label className="text-xs">房間名稱<input value={roomName} onChange={(event) => setRoomName(event.target.value)} maxLength={80} aria-label="PK 房間名稱" className="mt-1.5 w-full rounded-xl border border-[var(--mint-line)] bg-white px-3 py-2.5 text-sm text-[#1e293b] outline-none focus:border-[var(--mint-teal)]" /></label><label className="text-xs">房間類型<select value={roomVisibility} onChange={(event) => setRoomVisibility(event.target.value as "public" | "private")} aria-label="PK 房間類型" className="mt-1.5 w-full rounded-xl border border-[var(--mint-line)] bg-white px-3 py-2.5 text-sm text-[#1e293b] outline-none focus:border-[var(--mint-teal)]"><option value="public">公開房間（知道房號可加入）</option><option value="private">私人房間（需密碼加入）</option></select></label><label className="text-xs">{roomVisibility === "private" ? "房間密碼（必填）" : "房間密碼（選填）"}<input type="password" value={roomPassword} onChange={(event) => setRoomPassword(event.target.value)} maxLength={80} required={roomVisibility === "private"} placeholder={roomVisibility === "private" ? "請設定加入密碼" : "留空代表不用密碼；有填則加入時需輸入"} aria-label="PK 房間密碼" className="mt-1.5 w-full rounded-xl border border-[var(--mint-line)] bg-white px-3 py-2.5 text-sm text-[#1e293b] outline-none focus:border-[var(--mint-teal)]" /></label><label className="flex cursor-pointer items-start gap-2 rounded-xl border border-[var(--mint-line)] bg-[var(--mint-bg-soft)] p-3 text-xs"><input type="checkbox" checked={allowLateJoin} onChange={(event) => setAllowLateJoin(event.target.checked)} className="mt-0.5 accent-[#0B7A6B]" /><span><strong>允許開始後加入</strong><small className="mt-0.5 block text-muted">對戰開始後、未滿員時，其他人仍可用房號加入（私人房間仍需密碼）。</small></span></label></div><div className="flex flex-wrap items-center justify-between gap-3"><p className="text-xs text-muted">人數上限依模式：{mode === "1v1" ? "1 對 1・最多 2 人" : "2 對 2・最多 4 人"}；學段與難度使用上方選擇。</p><Button loading={roomBusy} onClick={() => void createRoom()}>建立房間</Button></div></div>{rooms.loading && <Skeleton lines={2} />}{rooms.error && <ErrorState message={rooms.error} onRetry={rooms.reload} />}{rooms.data?.rooms.length ? <div className="mt-4 space-y-2">{rooms.data.rooms.map((room) => <div key={room.id} className="flex flex-wrap items-center justify-between gap-2 rounded-xl border border-[var(--mint-line)] bg-white p-3"><button type="button" onClick={() => room.matchId && setMatchId(room.matchId)} className="min-w-0 text-left"><p className="truncate text-sm font-bold text-[var(--mint-teal-dark)]">{room.name}</p><p className="mt-1 text-xs text-muted">房號 {room.roomCode}・{room.visibility === "private" ? "私人房間" : "公開房間"}・{room.playerCount}/{room.maxPlayers} 人・{room.matchStatus === "waiting" ? "等待中" : room.matchStatus === "cancelled" ? "已刪除" : "已開始"}</p></button>{["waiting", "matching"].includes(room.matchStatus) && <Button size="sm" variant="danger" loading={roomBusy} onClick={() => void deleteRoom(room)}>刪除</Button>}</div>)}</div> : !rooms.loading && !rooms.error && <p className="mt-3 text-xs text-muted">目前沒有你建立的 PK 房間。</p>}</Card><Card title="即時 PK 規則" subtitle="所有結果由伺服器判定，雙方狀態透過即時事件同步。"><div className="grid gap-3 text-sm text-muted sm:grid-cols-3"><div>◆ 相同條件配對</div><div>◆ 答對答錯即時動畫</div><div>◆ 雙方頭像與分數同步</div></div>{source.loading && <Skeleton lines={2} />}{source.error && <ErrorState message={source.error} onRetry={source.reload} />}</Card></main>;
}

function PlayerCard({ player, label, self = false }: { player: { userId: string; displayName: string; avatarSeed?: string; avatarChoice?: string; equippedFrameCode?: string | null; score: number; combo: number; correctCount: number; answeredCount: number; rank: number | null; role?: string } | null; label: string; self?: boolean }) {
  return <div className="text-center"><UserAvatar userId={player?.userId} avatarSeed={player?.avatarSeed} displayName={player?.displayName ?? label} avatarChoice={player?.avatarChoice} frameCode={player?.equippedFrameCode} size={76} className="mx-auto ring-2 ring-[#e2e8f0]" /><p className="mt-2 font-bold">{player?.displayName ?? label}</p><p className="text-xs text-muted">答對 {player?.correctCount ?? 0}・連擊 {player?.combo ?? 0}</p></div>;
}
function ScoreBox({ label, value }: { label: string; value: string }) { return <div className="rounded-xl border border-[var(--mint-line)] bg-white p-4"><p className="text-xs text-muted">{label}</p><p className="mt-1 font-bold text-[var(--mint-teal-dark)]">{value}</p></div>; }
