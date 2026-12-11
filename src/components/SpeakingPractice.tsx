"use client";

/**
 * Speaking Practice (口說練習) session UI.
 *
 * Honest voice model, shown in the UI itself: this is a TURN-BASED voice
 * conversation in timed STAGES inside one 60-minute session — IELTS has
 * 3 stages (12 + 18 + 30 min), TOEIC Speaking has 5 stages
 * (8 + 12 + 12 + 14 + 14 min). You speak, the browser transcribes
 * (SpeechRecognition), Ivy / Victor replies, and the browser reads the
 * reply aloud (speechSynthesis) with the warmest voice the device has
 * (see src/lib/warm-voice.ts). It is NOT a continuous live phone call:
 * Vercel serverless has no WebSocket / long-lived connection, and browser
 * speech recognition is utterance-based. When the browser has no speech
 * support, the UI says so plainly ("此裝置不支援語音") and offers text
 * input instead — never a fake voice player. No server-side Kokoro voice
 * exists on this architecture.
 */
import { useEffect, useRef, useState } from "react";
import { Badge, Button, Card, EmptyState, ErrorState, Field, Input, Skeleton, Textarea, useToast } from "@/components/ui";
import { apiPost, errorMessage, useApi } from "@/lib/api";
import {
  SPEAKING_HERO_IMAGE_URL,
  speakingStageForElapsedMinutes,
  speakingStageNumber,
  speakingStagesForZone,
  speakingSubtitleForZone,
  type SpeakingTicketSettings,
  type SpeakingZone,
} from "@/lib/speaking";
import { loadVoices, pickWarmVoice, speakWarmly, stopWarmSpeech, type WarmVoiceChoice } from "@/lib/warm-voice";

type Turn = { role: "user" | "partner"; text: string; at: string; stage: string };
type Handout = {
  topic: string;
  vocabulary: Array<{ word: string; meaning: string; example: string }>;
  patterns: string[];
  structure: string[];
  commonErrors: string[];
};
type Summary = {
  feedback: { pronunciation: string; fluency: string; grammar: string; vocabulary: string };
  corrections: Array<{ original: string; corrected: string; note: string }>;
  goldenSentences: string[];
  overall: string;
};
type SessionData = {
  id: string;
  zone: string;
  topic: string;
  stage: string;
  status: string;
  token: string;
  startedAt: string;
  endsAt: string;
  transcript: Turn[];
  handout: Handout | null;
  summary: Summary | null;
};
type StatusResponse = {
  tickets: { balance: number; lifetimeEarned: number; lifetimeSpent: number; lastDailyGrantDate: string | null };
  quota: { label: string; enabled: boolean; proOnly: boolean; limit: number; used: number; remaining: number; unlimited: boolean };
  settings: SpeakingTicketSettings;
};

type SpeechRecognitionCtor = new () => {
  lang: string;
  interimResults: boolean;
  continuous: boolean;
  onresult: ((event: { results: ArrayLike<ArrayLike<{ transcript: string }>> }) => void) | null;
  onerror: ((event: { error: string }) => void) | null;
  onend: (() => void) | null;
  start: () => void;
  stop: () => void;
  abort: () => void;
};

function detectSpeechSupport(): { stt: boolean; tts: boolean } {
  if (typeof window === "undefined") return { stt: false, tts: false };
  const w = window as unknown as { SpeechRecognition?: unknown; webkitSpeechRecognition?: unknown; speechSynthesis?: unknown };
  return {
    stt: Boolean(w.SpeechRecognition ?? w.webkitSpeechRecognition),
    tts: Boolean(w.speechSynthesis && typeof SpeechSynthesisUtterance !== "undefined"),
  };
}

function formatRemaining(ms: number): string {
  const total = Math.max(0, Math.floor(ms / 1000));
  const m = Math.floor(total / 60);
  const s = total % 60;
  return `${String(m).padStart(2, "0")}:${String(s).padStart(2, "0")}`;
}

export default function SpeakingPractice({ zone, assistantName }: { zone: SpeakingZone; assistantName: string }) {
  const toast = useToast();
  const stages = speakingStagesForZone(zone);
  const status = useApi<StatusResponse>(`/speaking/status?zone=${zone}`);
  const [topic, setTopic] = useState("");
  const [session, setSession] = useState<SessionData | null>(null);
  const [remainingMs, setRemainingMs] = useState<number | null>(null);
  const [stageId, setStageId] = useState(stages[0]?.id ?? "part1");
  const [voiceChoice, setVoiceChoice] = useState<WarmVoiceChoice | null>(null);
  const [showTranscript, setShowTranscript] = useState(true);
  const [showSummaryTranscript, setShowSummaryTranscript] = useState(false);
  const coachId = zone === "ielts" ? ("ivy" as const) : ("victor" as const);
  const voiceSettings = useApi<{ voiceName: string | null; voiceLang: string | null }>(`/zones/assistant/voice?zone=${zone}`);
  const warmCancelRef = useRef<(() => void) | null>(null);
  const [support] = useState<{ stt: boolean; tts: boolean }>(() => detectSpeechSupport());
  const [listening, setListening] = useState(false);
  const [speaking, setSpeaking] = useState(false);
  const [input, setInput] = useState("");
  const [busy, setBusy] = useState(false);
  const [handoutOpen, setHandoutOpen] = useState(false);
  const [heroFailed, setHeroFailed] = useState(false);
  const recognitionRef = useRef<InstanceType<SpeechRecognitionCtor> | null>(null);
  const endCalledRef = useRef(false);
  const sessionRef = useRef<SessionData | null>(null);
  sessionRef.current = session;

  useEffect(() => {
    return () => {
      recognitionRef.current?.abort();
      warmCancelRef.current?.();
      stopWarmSpeech();
    };
  }, []);

  // Countdown: ends the session automatically at 60 minutes.
  useEffect(() => {
    if (!session || session.status !== "active") return;
    const tick = () => {
      const ms = new Date(session.endsAt).getTime() - Date.now();
      setRemainingMs(ms);
      const elapsed = Math.max(0, (Date.now() - new Date(session.startedAt).getTime()) / 60_000);
      setStageId(speakingStageForElapsedMinutes(zone, elapsed));
      if (ms <= 0 && !endCalledRef.current) {
        endCalledRef.current = true;
        void endSession("時間到了，60 分鐘練習結束，總結已產生。");
      }
    };
    tick();
    const id = window.setInterval(tick, 1000);
    return () => window.clearInterval(id);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session?.id, session?.status]);

  function speakReply(text: string) {
    if (!support.tts || !text.trim()) return;
    warmCancelRef.current?.();
    setSpeaking(true);
    void loadVoices()
      .then((voices) => {
        const choice = pickWarmVoice(voices, coachId, voiceSettings.data?.voiceName ?? null, voiceSettings.data?.voiceLang ?? null);
        setVoiceChoice(choice);
        if (!choice.voice) {
          setSpeaking(false);
          return;
        }
        warmCancelRef.current = speakWarmly({
          text,
          coach: coachId,
          choice,
          onEnd: () => setSpeaking(false),
          onError: () => setSpeaking(false),
        });
      })
      .catch(() => setSpeaking(false));
  }

  async function startSession(reenter = false) {
    const stored = reenter ? sessionStorage.getItem(`speaking-session:${zone}`) : null;
    const parsed = stored ? (JSON.parse(stored) as { id: string; token: string } | null) : null;
    setBusy(true);
    try {
      const res = await apiPost<{ reentered: boolean; session: SessionData }>("/speaking/sessions", {
        zone,
        topic: topic.trim() || "Daily life and hobbies",
        ...(parsed ? { reenterSessionId: parsed.id, presentedToken: parsed.token } : {}),
      });
      const s = res.session;
      setSession(s);
      sessionStorage.setItem(`speaking-session:${zone}`, JSON.stringify({ id: s.id, token: s.token }));
      endCalledRef.current = false;
      setRemainingMs(new Date(s.endsAt).getTime() - Date.now());
      toast.push("success", res.reentered ? "已回到同一場練習（10 分鐘內不重扣票）" : "已開始練習，扣 1 張口說票");
      await status.reload();
    } catch (err) {
      toast.push("error", errorMessage(err));
    } finally {
      setBusy(false);
    }
  }

  async function claimDaily() {
    try {
      const res = await apiPost<{ granted: number; balance: number; alreadyClaimed: boolean }>("/speaking/tickets/claim-daily", {});
      toast.push("success", res.alreadyClaimed ? "今天的口說票已經領過了" : `已領取 ${res.granted} 張口說票`);
      await status.reload();
    } catch (err) {
      toast.push("error", errorMessage(err));
    }
  }

  async function sendTurn(text: string) {
    const s = sessionRef.current;
    if (!s || !text.trim() || busy) return;
    setBusy(true);
    setInput("");
    try {
      const res = await apiPost<{ reply: string; stage: string; remainingMs: number }>(`/speaking/sessions/${s.id}/turn`, { text: text.trim() });
      setSession((prev) =>
        prev
          ? { ...prev, stage: res.stage, transcript: [...prev.transcript, { role: "user", text: text.trim(), at: new Date().toISOString(), stage: res.stage }, { role: "partner", text: res.reply, at: new Date().toISOString(), stage: res.stage }] }
          : prev,
      );
      setRemainingMs(res.remainingMs);
      speakReply(res.reply);
    } catch (err) {
      toast.push("error", errorMessage(err));
    } finally {
      setBusy(false);
    }
  }

  function toggleListening() {
    if (!support.stt) {
      toast.push("error", "此裝置不支援語音辨識，請用文字輸入繼續練習。");
      return;
    }
    if (listening) {
      recognitionRef.current?.stop();
      setListening(false);
      return;
    }
    try {
      const w = window as unknown as { SpeechRecognition?: SpeechRecognitionCtor; webkitSpeechRecognition?: SpeechRecognitionCtor };
      const Ctor = w.SpeechRecognition ?? w.webkitSpeechRecognition;
      if (!Ctor) return;
      const rec = new Ctor();
      recognitionRef.current = rec;
      rec.lang = "en-US";
      rec.interimResults = false;
      rec.continuous = false;
      rec.onresult = (event) => {
        const text = Array.from(event.results).map((r) => r[0]?.transcript ?? "").join(" ").trim();
        if (text) void sendTurn(text);
      };
      rec.onerror = (event) => {
        setListening(false);
        if (event.error !== "no-speech" && event.error !== "aborted") toast.push("error", "語音辨識發生錯誤，請改用文字輸入。");
      };
      rec.onend = () => setListening(false);
      rec.start();
      setListening(true);
    } catch {
      setListening(false);
      toast.push("error", "無法啟動麥克風，請改用文字輸入。");
    }
  }

  async function loadHandout() {
    const s = sessionRef.current;
    if (!s) return;
    setBusy(true);
    try {
      const res = await apiPost<{ handout: Handout }>(`/speaking/sessions/${s.id}/handout`, {});
      setSession((prev) => (prev ? { ...prev, handout: res.handout } : prev));
      setHandoutOpen(true);
    } catch (err) {
      toast.push("error", errorMessage(err));
    } finally {
      setBusy(false);
    }
  }

  async function endSession(message?: string) {
    const s = sessionRef.current;
    if (!s) return;
    recognitionRef.current?.abort();
    warmCancelRef.current?.();
    stopWarmSpeech();
    setBusy(true);
    try {
      const res = await apiPost<{ summary: Summary }>(`/speaking/sessions/${s.id}/end`, {});
      setSession((prev) => (prev ? { ...prev, status: "ended", summary: res.summary } : prev));
      sessionStorage.removeItem(`speaking-session:${zone}`);
      if (message) toast.push("success", message);
      await status.reload();
    } catch (err) {
      toast.push("error", errorMessage(err));
    } finally {
      setBusy(false);
    }
  }

  const currentStage = stages.find((stage) => stage.id === stageId) ?? stages[0];
  const tickets = status.data?.tickets;
  const quota = status.data?.quota;
  const settings = status.data?.settings;
  const storedSession = typeof window !== "undefined" ? sessionStorage.getItem(`speaking-session:${zone}`) : null;

  return (
    <div className="space-y-4">
      {!heroFailed ? (
        // eslint-disable-next-line @next/next/no-img-element
        <img src={SPEAKING_HERO_IMAGE_URL} alt="口說練習" className="h-36 w-full rounded-2xl object-cover" onError={() => setHeroFailed(true)} />
      ) : (
        <div className="flex h-36 w-full flex-col items-start justify-end rounded-2xl bg-[var(--mint-teal-softer)] p-4">
          <p className="text-sm text-muted">口說練習主視覺尚未上傳（Wei 會上傳 /speaking-practice-hero.webp）。</p>
        </div>
      )}

      <Card title="口說練習" subtitle={speakingSubtitleForZone(zone, assistantName)}>
        {status.loading && <Skeleton lines={3} />}
        {status.error && <ErrorState message={status.error} onRetry={status.reload} />}
        {!status.loading && !status.error && status.data && (
          <div className="space-y-3 text-sm">
            <div className="flex flex-wrap items-center gap-2">
              <Badge tone="teal">口說票剩 {tickets?.balance ?? 0} 張</Badge>
              <Badge tone="muted">
                AI 額度：{quota?.unlimited ? "不限量" : quota ? `剩 ${quota.remaining} 次（已用 ${quota.used}/${quota.limit}）` : "—"}
              </Badge>
              <span className="text-xs text-muted">一場練習扣 1 張票；每輪對話、講義與總結另計 AI 額度。</span>
            </div>
            <p className="text-xs text-muted">
              賺票方式（免費，不用買）：每日領取 {settings?.freeDailyGrant ?? 1} 張（Pro {settings?.proDailyGrant ?? 3} 張）、完成每日任務 +{settings?.dailyTasksBonus ?? 1} 張、連續 7 天 +{settings?.streak7Bonus ?? 2} 張、邀請好友 +{settings?.inviteBonus ?? 2} 張。最多持有 {settings?.maxTicketsHeld ?? 10} 張。
            </p>
            <div className="rounded-xl border border-[#e2e8f0] bg-[#f1f5f9] p-3">
              <p className="text-xs font-bold">本場流程（共 {stages.length} 段，合計 60 分鐘）</p>
              <ol className="mt-2 space-y-2">
                {stages.map((stage, i) => (
                  <li key={stage.id} className="text-xs leading-5">
                    <span className="font-bold text-[#334155]">第 {i + 1} 段・{stage.label}（{stage.minutes} 分鐘）</span>
                    <span className="block text-muted">{stage.hint}訓練重點：{stage.trains}。</span>
                  </li>
                ))}
              </ol>
            </div>
            <p className="text-xs text-muted">{voiceChoice ? voiceChoice.note : "正在偵測這台裝置的語音…有自然語音時會優先使用，沒有的話會誠實告訴你。"}</p>
            <div className="flex flex-wrap gap-2">
              <Button size="sm" className="w-full sm:w-auto" onClick={claimDaily}>領取今日口說票</Button>
              {storedSession && !session && (
                <Button size="sm" variant="ghost" className="w-full sm:w-auto" onClick={() => void startSession(true)}>回到上一場（10 分鐘內不重扣票）</Button>
              )}
            </div>
          </div>
        )}
      </Card>

      {!session && (
        <Card title="開始一場練習" subtitle="主題由 AI 依考試流程原創產生，不是官方考題。">
          <div className="space-y-3">
            <Field label="練習主題" hint={zone === "ielts" ? "例如：Describe a skill you would like to learn" : "例如：Handling a customer complaint at work"}>
              <Input value={topic} onChange={(e) => setTopic(e.target.value)} placeholder={zone === "ielts" ? "Describe a skill you would like to learn" : "Handling a customer complaint at work"} />
            </Field>
            <div className="flex flex-wrap gap-2">
              <Button className="w-full sm:w-auto" onClick={() => void startSession(false)} disabled={busy || (tickets?.balance ?? 0) <= 0}>
                {busy ? "開始中…" : "開始練習（扣 1 張口說票）"}
              </Button>
              <Button variant="ghost" className="w-full sm:w-auto" onClick={loadHandout} disabled>先看講義（開始後產生）</Button>
            </div>
            {(tickets?.balance ?? 0) <= 0 && <p className="text-xs text-muted">口說票不足：先領取今日口說票，或完成每日任務、邀請好友賺票。</p>}
            <div className="space-y-2">
              {stages.map((stage, i) => (
                <p key={stage.id} className="text-xs leading-5 text-muted">
                  <span className="font-bold text-[#334155]">第 {i + 1} 段・{stage.label}（{stage.minutes} 分鐘）</span>
                  <span className="block">{stage.hint}訓練重點：{stage.trains}。</span>
                </p>
              ))}
            </div>
          </div>
        </Card>
      )}

      {session && session.status === "active" && (
        <Card title={`${assistantName}・${session.topic}`} subtitle={`第 ${speakingStageNumber(zone, stageId)} / ${stages.length} 段・${currentStage.label} ${currentStage.minutes} 分鐘・剩餘 ${remainingMs === null ? "—" : formatRemaining(remainingMs)}・60 分鐘到自動結束並產生總結`}>
          <div className="space-y-4">
            <div className="flex flex-wrap gap-2">
              {stages.map((stage, i) => (
                <Badge key={stage.id} tone={stage.id === session.stage ? "teal" : "muted"}>第 {i + 1} 段・{stage.label}・{stage.minutes} 分鐘</Badge>
              ))}
            </div>
            {!support.stt && !support.tts && (
              <EmptyState title="此裝置不支援語音" hint="這個瀏覽器沒有語音辨識與語音朗讀功能，請用下方的文字輸入繼續練習，對話內容與總結完全相同。" />
            )}
            {support.stt && !support.tts && <p className="text-xs text-muted">此裝置支援語音輸入，但不支援語音朗讀：教練的回覆會以文字顯示。</p>}
            {!support.stt && support.tts && <p className="text-xs text-muted">此裝置不支援語音輸入，請用文字輸入；教練的回覆仍會朗讀。</p>}
            <div className="flex flex-wrap items-center gap-2">
              <Button size="sm" variant="ghost" className="min-h-11" onClick={() => setShowTranscript((v) => !v)}>
                {showTranscript ? "隱藏對話紀錄" : "顯示對話紀錄"}
              </Button>
              {voiceChoice && <span className="text-xs text-muted">{voiceChoice.note}</span>}
            </div>
            {showTranscript && (
            <div className="max-h-80 space-y-2 overflow-y-auto rounded-xl bg-[#f1f5f9] p-3">
              {session.transcript.length === 0 && <p className="text-sm text-muted">還沒有對話。按麥克風開始說話，或在下方輸入第一句話。</p>}
              {session.transcript.map((turn, i) => (
                <div key={i} className={turn.role === "user" ? "text-right" : "text-left"}>
                  <span className={`inline-block max-w-[85%] rounded-xl px-3 py-2 text-sm ${turn.role === "user" ? "bg-[var(--mint-teal-soft)]" : "border border-[var(--mint-line)] bg-white"}`}>
                    <span className="block text-[11px] text-muted">{turn.role === "user" ? "你" : assistantName}</span>
                    {turn.text}
                  </span>
                </div>
              ))}
            </div>
            )}
            <div className="flex flex-wrap items-center gap-2">
              <button
                type="button"
                onClick={toggleListening}
                disabled={busy}
                aria-label={listening ? "停止聆聽" : "開始說話（麥克風）"}
                className={`flex h-16 w-16 shrink-0 flex-col items-center justify-center rounded-full text-sm font-bold text-white transition active:scale-95 disabled:opacity-50 ${listening ? "bg-[var(--mint-coral-dark)]" : "bg-[var(--mint-teal)]"}`}
              >
                {listening ? "停止" : "說話"}
                <span className="text-[10px] font-normal">{listening ? "聆聽中" : "麥克風"}</span>
              </button>
              <Button variant="ghost" className="min-h-11" onClick={() => { warmCancelRef.current?.(); stopWarmSpeech(); setSpeaking(false); }} disabled={!speaking}>
                停止朗讀
              </Button>
              <Button variant="ghost" onClick={() => void loadHandout()} disabled={busy}>查看本場講義</Button>
              <Button variant="ghost" onClick={() => void endSession("練習已結束，總結已產生。")} disabled={busy}>提早結束並產生總結</Button>
            </div>
            <div className="flex gap-2">
              <Textarea value={input} onChange={(e) => setInput(e.target.value)} placeholder="或在這裡用文字輸入（語音不支援時請用這個）…" rows={2} />
              <Button onClick={() => void sendTurn(input)} disabled={busy || !input.trim()}>送出</Button>
            </div>
          </div>
        </Card>
      )}

      {session?.handout && handoutOpen && (
        <Card className="border-t-[6px] border-t-[#0e9f8a]" title={`本場講義：${session.handout.topic}`} subtitle="依本場主題即時產生，可列印。" action={<Button size="sm" variant="ghost" onClick={() => window.print()}>列印／存成 PDF</Button>}>
          <div className="space-y-4 text-sm">
            <div>
              <p className="font-semibold">主題單字</p>
              <ul className="mt-1 space-y-1">
                {session.handout.vocabulary.map((v, i) => (
                  <li key={i}><b>{v.word}</b> — {v.meaning}：{v.example}</li>
                ))}
              </ul>
            </div>
            <div>
              <p className="font-semibold">實用句型</p>
              <ul className="mt-1 list-disc pl-5">{session.handout.patterns.map((p, i) => <li key={i}>{p}</li>)}</ul>
            </div>
            <div>
              <p className="font-semibold">回答結構</p>
              <ol className="mt-1 list-decimal pl-5">{session.handout.structure.map((p, i) => <li key={i}>{p}</li>)}</ol>
            </div>
            <div>
              <p className="font-semibold">常見錯誤提醒</p>
              <ul className="mt-1 list-disc pl-5">{session.handout.commonErrors.map((p, i) => <li key={i}>{p}</li>)}</ul>
            </div>
            <Button size="sm" variant="ghost" onClick={() => setHandoutOpen(false)}>收起講義</Button>
          </div>
        </Card>
      )}

      {session?.status === "ended" && session.summary && (
        <Card className="border-t-[6px] border-t-[#0e9f8a]" title="練習總結" subtitle="依本場逐字稿產生，不是固定模板。">
          <div className="space-y-4 text-sm">
            <p>{session.summary.overall}</p>
            <div className="grid gap-2 sm:grid-cols-2">
              <div><p className="font-semibold">發音</p><p className="text-muted">{session.summary.feedback.pronunciation}</p></div>
              <div><p className="font-semibold">流利度</p><p className="text-muted">{session.summary.feedback.fluency}</p></div>
              <div><p className="font-semibold">文法</p><p className="text-muted">{session.summary.feedback.grammar}</p></div>
              <div><p className="font-semibold">詞彙</p><p className="text-muted">{session.summary.feedback.vocabulary}</p></div>
            </div>
            {session.summary.corrections.length > 0 && (
              <div>
                <p className="font-semibold">逐句訂正</p>
                <ul className="mt-1 space-y-2">
                  {session.summary.corrections.map((c, i) => (
                    <li key={i} className="rounded-lg bg-[#f1f5f9] p-2">
                      <p className="line-through text-muted">{c.original}</p>
                      <p>{c.corrected}</p>
                      <p className="text-xs text-muted">{c.note}</p>
                    </li>
                  ))}
                </ul>
              </div>
            )}
            {session.summary.goldenSentences.length > 0 && (
              <div>
                <p className="font-semibold">值得複習的好句子</p>
                <ul className="mt-1 list-disc pl-5">{session.summary.goldenSentences.map((g, i) => <li key={i}>{g}</li>)}</ul>
              </div>
            )}
            <div>
              <div className="flex flex-wrap items-center gap-2">
                <p className="font-semibold">完整逐字稿</p>
                <Button size="sm" variant="ghost" className="min-h-11" onClick={() => setShowSummaryTranscript((v) => !v)}>
                  {showSummaryTranscript ? "隱藏逐字稿" : "顯示逐字稿"}
                </Button>
              </div>
              {showSummaryTranscript && (
              <div className="mt-1 max-h-64 space-y-1 overflow-y-auto rounded-lg bg-[#f1f5f9] p-3 text-xs">
                {session.transcript.map((turn, i) => (
                  <p key={i}><b>{turn.role === "user" ? "你" : assistantName}：</b>{turn.text}</p>
                ))}
              </div>
              )}
            </div>
            <div className="flex flex-wrap gap-2">
              <Button size="sm" variant="ghost" onClick={() => window.print()}>列印／存成 PDF</Button>
              <Button size="sm" onClick={() => { setSession(null); setHandoutOpen(false); }}>開始下一場</Button>
            </div>
            <p className="text-xs text-muted">訂正與好句子已寫入口說複習紀錄（/speaking/reviews），可日後複習。</p>
          </div>
        </Card>
      )}
    </div>
  );
}
