"use client";

import { useEffect, useRef, useState } from "react";
import { Button, useToast } from "@/components/ui";
import { apiPost, errorMessage } from "@/lib/api";
import {
  prizeRewardText,
  type GiftEventStatus,
  type GiftEventWindow,
  type GiftPrize,
} from "@/server/giftbox";

export type UserGiftEvent = {
  id: string;
  title: string;
  announcementTitle: string;
  announcementBody: string;
  status: GiftEventStatus;
  startDate: string;
  endDate: string;
  dailyOpenTime: string;
  maxDrawsPerUser: number;
  prizes: GiftPrize[];
  window: GiftEventWindow;
  active: boolean;
  drawsUsed: number;
  drawsLeft: number;
};

type MyClaim = { prizeId: string; prizeLabel: string; claimDate: string; grantedAt: string } | null;

const MUTE_KEY = "sn-giftbox-muted";

function prefersReducedMotion(): boolean {
  try {
    return typeof window !== "undefined" && window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  } catch {
    return false;
  }
}

/** Short celebratory arpeggio via Web Audio (no audio file). */
function playWinSound(permanent: boolean): void {
  try {
    const Ctor = window.AudioContext ?? (window as unknown as { webkitAudioContext?: typeof AudioContext }).webkitAudioContext;
    if (!Ctor) return;
    const ctx = new Ctor();
    const notes = permanent ? [523.25, 659.25, 783.99, 1046.5, 1318.5, 1568] : [523.25, 659.25, 783.99, 1046.5];
    notes.forEach((freq, i) => {
      const osc = ctx.createOscillator();
      const gain = ctx.createGain();
      osc.type = "sine";
      osc.frequency.value = freq;
      const start = ctx.currentTime + i * 0.09;
      gain.gain.setValueAtTime(0.0001, start);
      gain.gain.exponentialRampToValueAtTime(0.09, start + 0.02);
      gain.gain.exponentialRampToValueAtTime(0.0001, start + 0.35);
      osc.connect(gain).connect(ctx.destination);
      osc.start(start);
      osc.stop(start + 0.4);
    });
    window.setTimeout(() => void ctx.close().catch(() => undefined), 1500);
  } catch {
    /* Audio unavailable: the draw still works, silently. */
  }
}

function formatCountdown(ms: number): string {
  if (ms <= 0) return "00:00:00";
  const total = Math.floor(ms / 1000);
  const days = Math.floor(total / 86400);
  const h = Math.floor((total % 86400) / 3600);
  const m = Math.floor((total % 3600) / 60);
  const s = total % 60;
  const hhmmss = `${String(h).padStart(2, "0")}:${String(m).padStart(2, "0")}:${String(s).padStart(2, "0")}`;
  return days > 0 ? `${days} 天 ${hhmmss}` : hhmmss;
}

type ConfettiPiece = { key: number; left: number; delay: number; duration: number; emoji: string; size: number };

const CONFETTI = ["🎉", "✨", "⭐", "🎊", "💛", "💚", "❤️"];

type Phase = "idle" | "opening" | "revealed";

export default function GiftEventCard({
  event,
  upcoming,
  canOpen,
  myClaim,
  onOpened,
  preview = false,
}: {
  event: UserGiftEvent | null;
  upcoming: UserGiftEvent | null;
  canOpen: boolean;
  myClaim: MyClaim;
  onOpened: () => void;
  preview?: boolean;
}) {
  const toast = useToast();
  const [phase, setPhase] = useState<Phase>("idle");
  const [revealed, setRevealed] = useState<(GiftPrize & { rewardText: string }) | null>(null);
  const [muted, setMuted] = useState(() => {
    try {
      return typeof window !== "undefined" && window.localStorage.getItem(MUTE_KEY) === "1";
    } catch {
      return false;
    }
  });
  const [now, setNow] = useState(() => Date.now());
  const timerRef = useRef<number | null>(null);

  useEffect(() => {
    const id = window.setInterval(() => setNow(Date.now()), 1000);
    return () => window.clearInterval(id);
  }, []);

  const toggleMute = () => {
    const next = !muted;
    setMuted(next);
    try {
      window.localStorage.setItem(MUTE_KEY, next ? "1" : "0");
    } catch {
      /* storage unavailable */
    }
  };

  const [confetti, setConfetti] = useState<ConfettiPiece[]>([]);
  const makeConfetti = (): ConfettiPiece[] =>
    Array.from({ length: 16 }, (_, i) => ({
      key: i,
      left: Math.random() * 100,
      delay: Math.random() * 0.5,
      duration: 1.6 + Math.random() * 1.2,
      emoji: CONFETTI[i % CONFETTI.length],
      size: 14 + Math.floor(Math.random() * 12),
    }));

  const open = async () => {
    if (!event || phase !== "idle" || preview) return;
    const reduced = prefersReducedMotion();
    setPhase("opening");
    try {
      const [result] = await Promise.all([
        apiPost<{ opened: boolean; prize: GiftPrize & { rewardText: string } }>("/giftbox/open", { eventId: event.id }),
        new Promise((resolve) => window.setTimeout(resolve, reduced ? 0 : 900)),
      ]);
      setRevealed(result.prize);
      setConfetti(makeConfetti());
      setPhase("revealed");
      if (!muted && !reduced) playWinSound(result.prize.kind === "membership_permanent");
      toast.push("success", `抽到「${result.prize.label}」，獎勵已發送！`);
      onOpened();
    } catch (err) {
      setPhase("idle");
      toast.push("error", errorMessage(err));
    }
  };

  /** Preview-only: play the reveal animation with a sample prize (no grant). */
  const previewAnimation = () => {
    if (!event || phase !== "idle") return;
    const reduced = prefersReducedMotion();
    setPhase("opening");
    timerRef.current = window.setTimeout(() => {
      const sample = event.prizes[0];
      setRevealed({ ...sample, rewardText: prizeRewardText(sample) });
      setConfetti(makeConfetti());
      setPhase("revealed");
      if (!muted && !reduced) playWinSound(false);
    }, reduced ? 0 : 900);
  };

  useEffect(() => () => {
    if (timerRef.current !== null) window.clearTimeout(timerRef.current);
  }, []);

  const shown = event ?? upcoming;
  const countdownTarget = shown?.window.nextOpenAt ? Date.parse(shown.window.nextOpenAt) : null;

  return (
    <div className="flex flex-col items-center gap-3 py-2 text-center">
      <style>{`
        @keyframes gift-shake { 0%,100% { transform: rotate(0deg) scale(1); } 20% { transform: rotate(-6deg) scale(1.06); } 40% { transform: rotate(5deg) scale(1.1); } 60% { transform: rotate(-4deg) scale(1.12); } 80% { transform: rotate(3deg) scale(1.08); } }
        @keyframes gift-pop { 0% { transform: scale(0.4); opacity: 0; } 60% { transform: scale(1.15); opacity: 1; } 100% { transform: scale(1); opacity: 1; } }
        @keyframes gift-confetti-fall { 0% { transform: translateY(-8px) rotate(0deg); opacity: 1; } 100% { transform: translateY(120px) rotate(320deg); opacity: 0; } }
        .gift-shake { animation: gift-shake 0.9s ease-in-out infinite; }
        .gift-pop { animation: gift-pop 0.45s ease-out both; }
        .gift-confetti { animation: gift-confetti-fall linear both; }
      `}</style>

      {!shown ? (
        <>
          <span className="text-6xl" aria-hidden="true">🎁</span>
          <p className="text-sm font-bold">目前沒有禮物活動</p>
          <p className="text-xs text-muted">管理員會不定期發送禮物活動，記得回來看看。</p>
        </>
      ) : (
        <>
          <span className={`text-6xl ${phase === "opening" ? "gift-shake" : ""}`} aria-hidden="true">🎁</span>
          <div>
            <p className="text-base font-black">{shown.announcementTitle || shown.title}</p>
            {shown.announcementBody ? <p className="mt-1 whitespace-pre-wrap text-xs leading-5 text-muted">{shown.announcementBody}</p> : null}
            <p className="mt-1 text-[11px] text-muted">
              活動期間 {shown.startDate} ～ {shown.endDate} · 每天 {shown.dailyOpenTime} 開放 · 每人最多 {shown.maxDrawsPerUser} 次
            </p>
          </div>

          {phase === "revealed" && revealed ? (
            <div className="relative w-full">
              <div className="pointer-events-none absolute inset-x-0 -top-2 h-28 overflow-hidden" aria-hidden="true">
                {confetti.map((c) => (
                  <span
                    key={c.key}
                    className="gift-confetti absolute"
                    style={{ left: `${c.left}%`, animationDelay: `${c.delay}s`, animationDuration: `${c.duration}s`, fontSize: c.size }}
                  >
                    {c.emoji}
                  </span>
                ))}
              </div>
              <p className="gift-pop text-base font-black text-[#ffd98a]">
                恭喜！你抽到「{revealed.label}」
                {preview ? "（試播）" : ""}
              </p>
              <p className="mt-1 text-xs text-muted">
                {preview ? "這是預覽動畫，不會真的發放獎勵。" : "獎勵已經發到你的帳號，可以到「Nova 紀錄」查看。"}
              </p>
              {revealed.kind === "membership_permanent" && !preview ? (
                <p className="mt-1 text-xs font-bold text-[#ffd98a]">永久 Nova Pro，沒有到期日！</p>
              ) : null}
            </div>
          ) : event && myClaim && !preview ? (
            <div>
              <p className="text-sm font-bold">這個活動你抽到「{myClaim.prizeLabel}」</p>
              <p className="mt-1 text-xs text-muted">已發到你的帳號。</p>
            </div>
          ) : event && event.window.state === "open" ? (
            <div>
              <p className="text-sm font-bold">禮物盒開放中，今天 {event.dailyOpenTime}～23:59</p>
              <p className="mt-1 text-xs text-muted">每人限抽 {event.maxDrawsPerUser} 次，中獎機率全部公開在下方。</p>
            </div>
          ) : event && event.window.state === "waiting" && countdownTarget ? (
            <div>
              <p className="text-sm font-bold">今日開獎倒數</p>
              <p className="mt-1 font-mono text-2xl font-black tabular-nums text-[#ffd98a]">{formatCountdown(countdownTarget - now)}</p>
              <p className="mt-1 text-xs text-muted">今天 {event.dailyOpenTime} 開放抽獎。</p>
            </div>
          ) : event && event.window.state === "upcoming" && countdownTarget ? (
            <div>
              <p className="text-sm font-bold">活動即將開始</p>
              <p className="mt-1 font-mono text-2xl font-black tabular-nums text-[#ffd98a]">{formatCountdown(countdownTarget - now)}</p>
              <p className="mt-1 text-xs text-muted">第一天 {event.dailyOpenTime} 開放抽獎。</p>
            </div>
          ) : event && event.window.state === "ended" ? (
            <div>
              <p className="text-sm font-bold">這個活動已經結束了</p>
              <p className="mt-1 text-xs text-muted">下次活動請留意公告。</p>
            </div>
          ) : (
            <div>
              <p className="text-sm font-bold">禮物活動預告</p>
              <p className="mt-1 text-xs text-muted">開始日期 {shown.startDate}，每天 {shown.dailyOpenTime} 開放抽獎。</p>
            </div>
          )}

          <div className="flex flex-wrap items-center justify-center gap-2">
            {preview ? (
              <Button disabled={phase !== "idle"} onClick={previewAnimation}>
                {phase === "opening" ? "開獎動畫播放中…" : "預覽開獎動畫"}
              </Button>
            ) : (
              <Button loading={phase === "opening"} disabled={!event || !canOpen || phase !== "idle"} onClick={() => void open()}>
                {phase === "opening" ? "開獎中…" : !event ? "目前沒有活動" : canOpen ? "開啟禮物盒" : "今天已經抽過了"}
              </Button>
            )}
            <Button size="sm" variant="ghost" onClick={toggleMute} title={muted ? "開啟音效" : "關閉音效"}>
              {muted ? "🔇 音效已關" : "🔔 音效開啟"}
            </Button>
          </div>
        </>
      )}
    </div>
  );
}
