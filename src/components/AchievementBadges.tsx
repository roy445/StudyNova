"use client";

import { useEffect, useRef, useState } from "react";
import { apiGet } from "@/lib/api";

type Achievement = {
  id: string;
  code: string;
  title: string;
  description: string;
  icon: string;
  target: number;
  metric: string;
  progress: number;
  unlockedAt: string | null;
};

/**
 * Direction B badges (plan §4.3). Real data from GET /achievements
 * (defs + the user's progress/unlockedAt). LAZILY fetched: the fetch
 * only starts when this section scrolls into view, so the dashboard
 * entry path gains no new critical fetch (loading-fix constraint).
 * Dashboard shows up to 4 chips; profile shows the full grid.
 */
export function AchievementBadges({ variant = "row" }: { variant?: "row" | "grid" }) {
  const ref = useRef<HTMLDivElement>(null);
  const [items, setItems] = useState<Achievement[] | null>(null);
  const [failed, setFailed] = useState(false);

  useEffect(() => {
    const el = ref.current;
    if (!el) return;
    let cancelled = false;
    const observer = new IntersectionObserver(
      (entries) => {
        if (!entries.some((e) => e.isIntersecting)) return;
        observer.disconnect();
        void apiGet<{ achievements: Achievement[] }>("/achievements")
          .then((data) => { if (!cancelled) setItems(data.achievements); })
          .catch(() => { if (!cancelled) setFailed(true); });
      },
      { rootMargin: "200px" },
    );
    observer.observe(el);
    return () => { cancelled = true; observer.disconnect(); };
  }, []);

  const sorted = items ? [...items].sort((a, b) => {
    const au = a.unlockedAt ? 0 : 1;
    const bu = b.unlockedAt ? 0 : 1;
    if (au !== bu) return au - bu;
    const ap = a.target ? a.progress / a.target : 0;
    const bp = b.target ? b.progress / b.target : 0;
    return bp - ap;
  }) : [];
  const shown = variant === "row" ? sorted.slice(0, 4) : sorted;

  return (
    <div ref={ref}>
      {!items && !failed && (
        <p className="text-xs text-muted" role="status">徽章載入中…</p>
      )}
      {failed && (
        <p className="text-xs text-muted">徽章暫時載入失敗，稍後再來看看。</p>
      )}
      {items && items.length === 0 && (
        <p className="text-xs text-muted">還沒有徽章 — 完成第一次學習就能拿到 🌱</p>
      )}
      {items && items.length > 0 && (
        <div className={variant === "grid" ? "grid grid-cols-2 gap-2 sm:grid-cols-3" : "flex flex-wrap gap-2"}>
          {shown.map((a) => {
            const unlocked = Boolean(a.unlockedAt);
            const pct = a.target > 0 ? Math.min(100, Math.round((a.progress / a.target) * 100)) : 0;
            return (
              <div
                key={a.id}
                className={variant === "grid" ? `game-card p-3 ${unlocked ? "" : "opacity-90"}` : `game-badge-chip ${unlocked ? "" : "game-badge-chip-locked"}`}
                title={a.description}
              >
                <span aria-hidden="true">{a.icon}</span>
                <span className="min-w-0">
                  <span className="block truncate text-xs font-extrabold sm:text-sm">{a.title}</span>
                  {variant === "grid" && (
                    <>
                      <span className="mt-0.5 block text-[11px] leading-4 text-[#64748b]">{a.description}</span>
                      <span className="mt-1 block text-[11px] font-bold tabular-nums">
                        {unlocked ? `已獲得 ✓` : `${a.progress}/${a.target}`}
                      </span>
                      {!unlocked && a.target > 0 && (
                        <span className="mt-1 block h-2 overflow-hidden rounded-full bg-[#e2e8f0]">
                          <span className="block h-full rounded-full bg-[#ffc53d]" style={{ width: `${pct}%` }} />
                        </span>
                      )}
                    </>
                  )}
                  {variant === "row" && <span className="tabular-nums">{unlocked ? "已獲得 ✓" : `${a.progress}/${a.target}`}</span>}
                </span>
              </div>
            );
          })}
        </div>
      )}
    </div>
  );
}
