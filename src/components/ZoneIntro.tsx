"use client";

import { useEffect, useRef, useState } from "react";

export type ZoneIntroZone = "ielts" | "toeic";

/**
 * Zone opening animation (~1.5s): the zone logo expands, a curtain /
 * portal transition sweeps in, then the zone name + today's goal fade in.
 *
 * - Skippable: the "跳過" button, or clicking anywhere on the intro.
 * - prefers-reduced-motion: no animation at all — onDone fires at once.
 * - onDone fires exactly once.
 */
export default function ZoneIntro({
  zone,
  zoneName,
  zoneSubtitle,
  logoSrc,
  onDone,
}: {
  zone: ZoneIntroZone;
  zoneName: string;
  zoneSubtitle: string;
  logoSrc: string;
  onDone: () => void;
}) {
  const [phase, setPhase] = useState<"logo" | "curtain" | "title">("logo");
  const doneRef = useRef(false);

  const finish = () => {
    if (doneRef.current) return;
    doneRef.current = true;
    onDone();
  };

  useEffect(() => {
    if (typeof window !== "undefined" && window.matchMedia("(prefers-reduced-motion: reduce)").matches) {
      finish();
      return;
    }
    const t1 = window.setTimeout(() => setPhase("curtain"), 550);
    const t2 = window.setTimeout(() => setPhase("title"), 950);
    const t3 = window.setTimeout(finish, 1500);
    return () => {
      window.clearTimeout(t1);
      window.clearTimeout(t2);
      window.clearTimeout(t3);
    };
    // finish/onDone are stable enough for a one-shot intro; intentionally
    // run only on mount.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  return (
    <div
      role="button"
      tabIndex={0}
      aria-label="點一下跳過開場動畫"
      onClick={finish}
      onKeyDown={(event) => {
        if (event.key === "Enter" || event.key === " ") finish();
      }}
      className={`zone-intro zone-intro-${zone} ${phase === "curtain" ? "zone-intro-curtain" : ""} ${phase === "title" ? "zone-intro-title" : ""}`}
    >
      <div className="zone-intro-curtain-panel" aria-hidden="true" />
      <div className="zone-intro-inner">
        <img src={logoSrc} alt={`${zoneName}專區標誌`} className="zone-intro-logo" />
        <p className="zone-intro-name">{zoneName} 專區</p>
        <p className="zone-intro-goal">{zoneSubtitle}</p>
        <p className="zone-intro-hint">點一下任意處可跳過</p>
      </div>
      <button
        type="button"
        onClick={(event) => {
          event.stopPropagation();
          finish();
        }}
        className="zone-intro-skip"
      >
        跳過
      </button>
    </div>
  );
}
