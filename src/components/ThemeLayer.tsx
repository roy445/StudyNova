"use client";
import { useEffect, useState } from "react";
import { apiGet } from "@/lib/api";
import ChristmasEventLayer from "@/components/ChristmasEventLayer";
import { publishFestivalTheme } from "@/lib/festival-client";

type ChristmasTheme = {
  festival?: string;
  enabled: boolean;
  snow: boolean;
  decorations: boolean;
  novi: boolean;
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
  novi: true,
  particles: true,
  sound: false,
  intensity: "balanced",
  title: "StudyNova Winter Festival",
  subtitle: "今年冬天，一起把知識裝進聖誕禮物裡。",
  reindeer: true,
  reindeerNova: 8,
  reindeerXp: 12,
  primary: "#66e0ff",
  accent: "#ffc857",
  red: "#c83b4b",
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
    const load = () => apiGet<ActiveThemeResponse>("/theme/active")
      .then(({ theme: next, source: nextSource }) => {
        if (!mounted) return;
        setTheme({ ...DEFAULT_THEME, ...next });
        setSource(nextSource ?? "default");
      })
      .catch(() => mounted && setTheme(DEFAULT_THEME));
    void load();
    window.addEventListener("studynova:theme-refresh", load);
    return () => {
      mounted = false;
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
    root.dataset.christmasNovi = active && theme.novi ? "on" : "off";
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
    {theme.enabled && theme.snow && <div className="christmas-snowfall" aria-hidden="true" />}
    <ChristmasEventLayer enabled={theme.enabled && (theme.festival ?? "christmas") === "christmas"} reindeer={theme.reindeer} sound={theme.sound} />
  </>;
}

export type { ChristmasTheme };
