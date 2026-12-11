"use client";
import { useEffect, useState } from "react";
import { apiGet } from "@/lib/api";
import { onIdle } from "@/lib/idle";
import ChristmasEventLayer from "@/components/ChristmasEventLayer";
import { publishFestivalTheme, themeActiveUrl } from "@/lib/festival-client";
import { SNOWFLAKES, buildSnowflakePath, type SnowflakeConfig } from "@/lib/snowflakes";

type ChristmasTheme = {
  festival?: string;
  enabled: boolean;
  snow: boolean;
  decorations: boolean;
  particles: boolean;
  sound: boolean;
  intensity: "soft" | "balanced" | "festive";
  title: string;
  subtitle: string;
  reindeer: boolean;
  reindeerNova: number;
  reindeerXp: number;
  primary: string;
  accent: string;
  red: string;
};

const DEFAULT_THEME: ChristmasTheme = {
  enabled: true,
  snow: true,
  decorations: true,
  particles: true,
  sound: false,
  intensity: "soft",
  title: "StudyNova Winter Festival",
  subtitle: "今年冬天，一起把知識裝進聖誕禮物裡。",
  reindeer: true,
  reindeerNova: 8,
  reindeerXp: 12,
  primary: "#0e9f8a",
  accent: "#ff7a6b",
  red: "#e5484d",
};

type ActiveThemeResponse = {
  theme: ChristmasTheme;
  resolvedFestival?: string;
  mode?: string;
  source?: string;
};

export default function ThemeLayer() {
  const [theme, setTheme] = useState<ChristmasTheme | null>(null);
  const [source, setSource] = useState("default");
  useEffect(() => {
    let mounted = true;
    // 預覽中心可以在網址帶 ?previewFestival=<節慶>，只讓這一次渲染用該主題
    //（一般訪客的網址沒有這個參數，不受影響；也不會改到存好的設定）。
    const load = () => apiGet<ActiveThemeResponse>(themeActiveUrl(window.location.search))
      .then(({ theme: next, source: nextSource }) => {
        if (!mounted) return;
        setTheme({ ...DEFAULT_THEME, ...next });
        setSource(nextSource ?? "default");
      })
      .catch(() => mounted && setTheme(DEFAULT_THEME));
    // Styling-only: the active theme is fetched after first paint / idle
    // so it never competes with the first render (the mint default theme
    // is already in effect until it lands).
    const cancelIdle = onIdle(() => void load(), 2000);
    window.addEventListener("studynova:theme-refresh", load);
    return () => {
      mounted = false;
      cancelIdle();
      window.removeEventListener("studynova:theme-refresh", load);
    };
  }, []);
  useEffect(() => {
    if (!theme) return;
    const root = document.documentElement;
    const active = theme.enabled;
    const festival = active ? (theme.festival ?? "christmas") : "default";
    root.dataset.festival = festival;
    root.dataset.festivalIntensity = active ? theme.intensity : "none";
    root.dataset.christmasDecorations = active && theme.decorations ? "on" : "off";
    root.dataset.christmasParticles = active && theme.particles ? "on" : "off";
    root.dataset.christmasSnow = active && theme.snow ? "on" : "off";
    root.style.setProperty("--christmas-primary", theme.primary);
    root.style.setProperty("--christmas-accent", theme.accent);
    root.style.setProperty("--christmas-red", theme.red);
    root.style.setProperty("--festival-primary", theme.primary);
    root.style.setProperty("--festival-accent", theme.accent);
    // Plain Event listeners (e.g. brand logo sync) still fire for CustomEvent.
    const detail = { festival, title: theme.title, subtitle: theme.subtitle, enabled: active, source };
    window.dispatchEvent(new CustomEvent("studynova:theme", { detail }));
    publishFestivalTheme(detail);
  }, [theme, source]);
  if (!theme) return null;
  return <>
    {theme.enabled && theme.snow && (
      <div className="christmas-snowfall" aria-hidden="true">
        {SNOWFLAKES.map((flake, i) => <Snowflake key={i} flake={flake} />)}
      </div>
    )}
    <ChristmasEventLayer enabled={theme.enabled && (theme.festival ?? "christmas") === "christmas"} reindeer={theme.reindeer} sound={theme.sound} />
  </>;
}

/** One falling snowflake: outer span falls, middle span sways, the SVG spins. */
function Snowflake({ flake }: { flake: SnowflakeConfig }) {
  const variant = flake.size >= 16 ? "full" : "simple";
  return (
    <span
      className="christmas-snowflake"
      style={{
        left: `${flake.left}%`,
        animationDuration: `${flake.fallSeconds}s`,
        animationDelay: `${flake.fallDelaySeconds}s`,
      }}
    >
      <span
        className="christmas-snowflake-sway"
        style={{
          animationDuration: `${flake.swaySeconds}s`,
          animationDelay: `${flake.swayDelaySeconds}s`,
          "--snow-sway": `${flake.swayPx}px`,
        } as React.CSSProperties}
      >
        <svg
          width={flake.size}
          height={flake.size}
          viewBox="0 0 100 100"
          className="christmas-snowflake-svg"
          style={{
            // Snowfall is light grey-white on the white page; no gold flakes.
            color: flake.tone === "gold" ? "#e2e8f0" : "#ffffff",
            opacity: flake.opacity,
            animationDuration: `${flake.spinSeconds}s`,
            animationDirection: flake.spinReverse ? "reverse" : "normal",
          }}
          aria-hidden="true"
        >
          <path
            d={buildSnowflakePath(variant)}
            fill="none"
            stroke="currentColor"
            strokeWidth={variant === "full" ? 6 : 7.5}
            strokeLinecap="round"
          />
          <circle cx="50" cy="50" r="5" fill="currentColor" />
        </svg>
      </span>
    </span>
  );
}

export type { ChristmasTheme };
