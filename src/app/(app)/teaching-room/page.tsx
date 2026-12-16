"use client";
import { useState } from "react";
import { apiPost, apiPut, errorMessage, useApi } from "@/lib/api";
import { Badge, Button, Card, Field, Input, Select, Textarea } from "@/components/ui";

type Session = { id: string; title: string; subject: string; topic: string; teachingMode: string };
type Msg = { id: string; role: string; content: string; boardCommands: Array<Record<string, unknown>> };
type Room = { session: Session; messages: Msg[]; board: { state: { elements: Array<Record<string, unknown>> }; theme: string } };
type Settings = { subject: string; topic: string; mode: string };

const MODE_LABELS: Record<string, string> = { free: "自由問答", concept: "觀念拆解", socratic: "蘇格拉底提問", exam: "考前衝刺", review: "錯題複習", debug: "除錯教學" };

export default function TeachingRoomPage() {
  const [sessionId, setSessionId] = useState("");
  const [subject, setSubject] = useState("綜合");
  const [topic, setTopic] = useState("");
  const [mode, setMode] = useState("free");
  // 已開始課堂實際用的設定快照；改了設定不會偷偷套用到進行中的課堂，
  // 要按「以新設定開始新課堂」才會用新設定建立新 session。
  const [started, setStarted] = useState<Settings | null>(null);
  const [starting, setStarting] = useState(false);
  const [input, setInput] = useState("");
  const [error, setError] = useState("");
  const room = useApi<Room>(sessionId ? `/teaching-room/sessions/${sessionId}` : null, [sessionId]);
  const settingsChanged = Boolean(started && (started.subject !== subject || started.topic !== topic.trim() || started.mode !== mode));

  async function start() {
    if (starting) return;
    setStarting(true);
    setError("");
    try {
      const session = await apiPost<Session>("/teaching-room/sessions", { title: topic.trim() || "新的教學課堂", subject, topic: topic.trim(), teachingMode: mode });
      setStarted({ subject, topic: topic.trim(), mode });
      setSessionId(session.id);
    } catch (e) {
      setError(errorMessage(e));
    } finally {
      setStarting(false);
    }
  }

  async function send() {
    if (!input.trim() || !sessionId) return;
    const content = input;
    setInput("");
    setError("");
    try {
      await apiPost(`/teaching-room/sessions/${sessionId}/messages`, { content });
      await room.reload();
    } catch (e) {
      setError(errorMessage(e));
      setInput(content);
    }
  }

  async function saveBoard(elements: Array<Record<string, unknown>>) {
    if (!sessionId) return;
    try {
      await apiPut(`/teaching-room/sessions/${sessionId}/board`, { theme: "dark", state: { elements } });
    } catch (e) {
      setError(errorMessage(e));
    }
  }

  const messages = room.data?.messages ?? [];
  const elements = room.data?.board.state.elements ?? [];

  return (
    <main className="mx-auto max-w-7xl space-y-5 px-4 py-6 sm:px-6">
      <header className="flex flex-wrap items-end justify-between gap-3">
        <div>
          <p className="text-xs uppercase tracking-[0.24em] text-[#8b5cf6]">Midnight Classroom Console</p>
          <h1 className="mt-1 text-3xl font-semibold">有教無類</h1>
          <p className="mt-2 text-sm text-muted">不只回答問題，還會拆解思路、保留黑板與學習脈絡。</p>
        </div>
      </header>
      <div className="grid gap-5 xl:grid-cols-[260px_minmax(0,1fr)_360px]">
        <Card title="課堂設定">
          <div className="space-y-3">
            <Field label="科目">
              <Select value={subject} onChange={(e) => setSubject(e.target.value)}>
                <option>綜合</option><option>英文</option><option>數學</option><option>自然</option><option>社會</option>
              </Select>
            </Field>
            <Field label="主題">
              <Input value={topic} onChange={(e) => setTopic(e.target.value)} placeholder="例如：牛頓第二定律" />
            </Field>
            <Field label="教學模式">
              <Select value={mode} onChange={(e) => setMode(e.target.value)}>
                <option value="free">自由問答</option>
                <option value="concept">觀念拆解</option>
                <option value="socratic">蘇格拉底提問</option>
                <option value="exam">考前衝刺</option>
                <option value="review">錯題複習</option>
                <option value="debug">除錯教學</option>
              </Select>
            </Field>
            <Button full onClick={start} loading={starting} disabled={Boolean(sessionId) && !settingsChanged}>
              {!sessionId ? "開始課堂" : settingsChanged ? "以新設定開始新課堂" : "課堂進行中"}
            </Button>
            {started ? (
              <p className="text-xs leading-5 text-muted">
                目前課堂：{started.subject}{started.topic ? `・${started.topic}` : ""}・{MODE_LABELS[started.mode] ?? started.mode}
                {settingsChanged ? "。你改了設定，按上方按鈕才會用新設定開始新課堂。" : "。"}
              </p>
            ) : (
              <p className="text-xs leading-5 text-muted">先選好科目、主題與教學模式，再按「開始課堂」；開始前不會建立課堂。</p>
            )}
            <Badge tone="violet">文字教學已啟用</Badge>
            <p className="text-xs leading-5 text-muted">教材、語音與即時黑板會依伺服器可用能力逐項開啟；此頁不會把未支援的功能假裝成已完成。</p>
          </div>
        </Card>
        <Card title={room.data?.session.title ?? "AI 老師課堂"} subtitle="把不懂的地方直接說出來。">
          <div className="flex min-h-[560px] flex-col">
            <div className="flex-1 space-y-3 overflow-y-auto pr-1">
              {!messages.length && (
                <div className="rounded-2xl border border-dashed border-[var(--line)] p-5 text-sm text-muted">
                  {sessionId ? "老師已準備好。你可以問：「先用簡單例子解釋，再考我一題。」" : "請先在左側選好課堂設定，再按「開始課堂」。"}
                </div>
              )}
              {messages.map((m) => (
                <div key={m.id} className={`max-w-[92%] rounded-2xl p-3 text-sm leading-6 ${m.role === "user" ? "ml-auto bg-[#8b5cf6]/20 text-[#6d28d9]" : "bg-white/6 text-[var(--text)]"}`}>
                  <p className="mb-1 text-[10px] uppercase tracking-wide text-muted">{m.role === "user" ? "你" : "AI 老師"}</p>
                  {m.content}
                </div>
              ))}
            </div>
            <div className="mt-4 flex gap-2">
              <Textarea
                value={input}
                onChange={(e) => setInput(e.target.value)}
                onKeyDown={(e) => { if (e.key === "Enter" && (e.ctrlKey || e.metaKey)) void send(); }}
                placeholder={sessionId ? "輸入問題；Ctrl/⌘ + Enter 送出" : "開始課堂後才能提問"}
                disabled={!sessionId}
                className="min-h-[86px]"
              />
              <Button onClick={send} disabled={!sessionId || !input.trim()} loading={room.loading}>送出</Button>
            </div>
            <p className="mt-2 text-center text-[11px] leading-5 text-muted">AI 回覆請雙重確認；請遵守 <a href="/terms" className="text-[#6d28d9] underline">StudyNova 服務條款</a>。聊天室內容會經過安全審查。</p>
            {error && <p className="mt-2 text-xs text-[#C92A2E]">{error}</p>}
          </div>
        </Card>
        <Card title="電子黑板" subtitle="以結構化狀態保存，可隨課堂重載。">
          <Board elements={elements} onChange={saveBoard} disabled={!sessionId} />
        </Card>
      </div>
    </main>
  );
}

function Board({ elements, onChange, disabled }: { elements: Array<Record<string, unknown>>; onChange: (elements: Array<Record<string, unknown>>) => Promise<void>; disabled: boolean }) {
  const [draft, setDraft] = useState("");
  return (
    <div>
      <div className="relative min-h-[420px] overflow-hidden rounded-2xl border border-teal-300/20 bg-[#102b2b] p-4 font-mono text-sm text-[#D9F2EE]">
        <div className="pointer-events-none absolute inset-0 opacity-20" style={{ backgroundImage: "linear-gradient(rgba(180,255,230,.2) 1px, transparent 1px), linear-gradient(90deg, rgba(180,255,230,.2) 1px, transparent 1px)", backgroundSize: "24px 24px" }} />
        {elements.map((el, i) => <p key={i} className="relative whitespace-pre-wrap">{String(el.text ?? el.content ?? "")}</p>)}
        {!elements.length && <p className="relative text-[#D9F2EE]/70">{disabled ? "開始課堂後才能使用黑板。" : "黑板目前是空的，請告訴老師要畫什麼或寫下重點。"}</p>}
      </div>
      <div className="mt-2 flex gap-2">
        <Input value={draft} onChange={(e) => setDraft(e.target.value)} placeholder="手動寫入黑板重點" disabled={disabled} />
        <Button size="sm" disabled={disabled} onClick={async () => { if (!draft.trim()) return; await onChange([...elements, { type: "text", text: draft }]); setDraft(""); }}>寫入</Button>
      </div>
    </div>
  );
}
