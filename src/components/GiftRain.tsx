"use client";

import { useEffect, useRef, useState } from "react";
import { apiGet } from "@/lib/api";
import { onIdle } from "@/lib/idle";

/**
 * Gifts occasionally drop from the sky while a gift event is live.
 * Lightweight on purpose: at most a few gifts on screen, one new drop
 * every ~5 seconds, pointer-events none so it never blocks clicks, and
 * fully disabled under prefers-reduced-motion.
 */
const GIFTS = ["🎁", "✨", "⭐", "🎀"];
const MAX_ON_SCREEN = 5;

type Drop = { key: number; left: number; duration: number; emoji: string; size: number };

function prefersReducedMotion(): boolean {
  try {
    return typeof window !== "undefined" && window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  } catch {
    return false;
  }
}

export default function GiftRain() {
  const [live, setLive] = useState(false);
  const [drops, setDrops] = useState<Drop[]>([]);
  const keyRef = useRef(0);

  useEffect(() => {
    if (prefersReducedMotion()) return;
    let stopped = false;
    const check = async () => {
      try {
        const data = await apiGet<{ live: boolean }>("/giftbox/live");
        if (!stopped) setLive(Boolean(data.live));
      } catch {
        /* offline / not deployed yet: rain simply stays off */
      }
    };
    // First liveness check waits for idle so entry pays no request for
    // a decorative effect; the 60s poll only starts after that.
    const cancelIdle = onIdle(() => {
      if (stopped) return;
      void check();
    }, 3000);
    const poll = window.setInterval(() => { if (document.visibilityState === "visible") void check(); }, 300_000);
    return () => {
      stopped = true;
      cancelIdle();
      window.clearInterval(poll);
    };
  }, []);

  // While no event is live the component renders nothing; drops left in
  // state stay invisible and fall again the next time an event goes live.
  useEffect(() => {
    if (!live) return;
    const spawn = () => {
      setDrops((prev) => {
        if (prev.length >= MAX_ON_SCREEN) return prev;
        keyRef.current += 1;
        const drop: Drop = {
          key: keyRef.current,
          left: 4 + Math.random() * 92,
          duration: 6 + Math.random() * 3,
          emoji: GIFTS[Math.floor(Math.random() * GIFTS.length)],
          size: 18 + Math.floor(Math.random() * 14),
        };
        window.setTimeout(() => {
          setDrops((current) => current.filter((d) => d.key !== drop.key));
        }, drop.duration * 1000 + 500);
        return [...prev, drop];
      });
    };
    spawn();
    const timer = window.setInterval(spawn, 5000);
    return () => window.clearInterval(timer);
  }, [live]);

  if (!live || drops.length === 0) return null;

  return (
    <div className="pointer-events-none fixed inset-0 z-40 overflow-hidden print:hidden" aria-hidden="true">
      <style>{`
        @keyframes gift-rain-fall { 0% { transform: translateY(-6vh) rotate(-12deg); opacity: 0; } 8% { opacity: 1; } 100% { transform: translateY(106vh) rotate(24deg); opacity: 0.9; } }
        .gift-rain-drop { animation: gift-rain-fall linear both; }
      `}</style>
      {drops.map((drop) => (
        <span
          key={drop.key}
          className="gift-rain-drop absolute -top-8"
          style={{ left: `${drop.left}%`, animationDuration: `${drop.duration}s`, fontSize: drop.size }}
        >
          {drop.emoji}
        </span>
      ))}
    </div>
  );
}
