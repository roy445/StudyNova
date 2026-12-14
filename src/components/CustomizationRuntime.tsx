"use client";
import { useEffect } from "react";
import { onIdle } from "@/lib/idle";
import { clientVersionHeaders } from "@/lib/api";

// Mint rebuild (2026-12-10): the old --custom-* tokens (dark violet/cyan
// + glow) would overwrite the new light mint tokens, so colour overrides
// are NO LONGER applied globally. Only radius/motion are honoured, and only
// within the mint ranges (radius 14–24px). The admin customization page
// keeps its stored settings; they simply no longer restyle the live site.
// This is option (c) from the redesign plan: disable global colour overrides.
type ActiveCategory = { slug: string; routePath: string; componentKey: string; tokens: Record<string, string> };
const DEFAULTS: Record<string, string> = {
  primary: "#0e9f8a", secondary: "#7cc7e8", accent: "#ff7a6b", surface: "#ffffff", line: "#e2e8f0", radius: "24px", shadow: "0 2px 0 #e2e8f0, 0 8px 24px rgba(30,41,59,0.06)", glow: "none", buttonRadius: "14px", motion: "220ms", pageBackground: "",
};
function clampRadius(value: string | undefined, fallback: string) {
  const n = Number.parseFloat(value ?? "");
  if (!Number.isFinite(n)) return fallback;
  return `${Math.min(24, Math.max(14, n))}px`;
}
export default function CustomizationRuntime() {
  useEffect(() => {
    let cancelled = false;
    const apply = async () => {
      try {
        const response = await fetch("/api/v1/customization/active", { credentials: "same-origin", cache: "no-store", headers: clientVersionHeaders() });
        if (!response.ok) return;
        const payload = (await response.json()) as { categories?: ActiveCategory[] };
        if (cancelled) return;
        const path = window.location.pathname;
        const category = payload.categories?.find((item) => item.routePath === path || item.routePath === "*" || (item.routePath && path.startsWith(item.routePath)));
        const tokens = { ...DEFAULTS, ...(category?.tokens ?? {}) };
        const root = document.documentElement;
        // Radius/motion only — colours are intentionally NOT written, so the
        // mint palette can never be overwritten by a stale admin setting.
        root.style.setProperty("--custom-radius", clampRadius(tokens.radius, "24px"));
        root.style.setProperty("--custom-button-radius", clampRadius(tokens.buttonRadius, "14px"));
        root.style.setProperty("--custom-motion", tokens.motion || "220ms");
        document.body.dataset.customCategory = category?.slug ?? "default";
      } catch { /* Styling must never block the application. */ }
    };
    // Styling-only (radius/motion): fetched after first paint / idle so
    // it never competes with the first render.
    const cancelIdle = onIdle(() => void apply(), 2000);
    return () => {
      cancelled = true;
      cancelIdle();
    };
  }, []);
  return null;
}
