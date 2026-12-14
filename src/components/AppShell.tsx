"use client";

import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import { useCallback, useEffect, useMemo, useRef, useState } from "react";
import { LogoMark, Wordmark } from "./brand";
import { SymbolIcon, type SymbolName } from "./Symbol";
import { Badge, Button, Field, Input, Modal, Skeleton, useToast } from "./ui";
import { apiGet, apiPatch, apiPost, errorMessage, trackAnalytics, useApi } from "@/lib/api";
import { ShellDataContext, type DashboardSummary } from "@/lib/shell-data";
import { onIdle } from "@/lib/idle";
import { computeTotalUsage, isAiQuotaFeature } from "@/lib/plan-limit-text";
import { APP_VERSION } from "@/lib/app-version";
import { MaintenanceNotice } from "@/components/MaintenanceNotice";
import { UserAvatar } from "@/components/UserAvatar";
import ShareInviteButton from "@/components/ShareInviteButton";
import { CosmeticName, TitleBadge } from "@/components/CosmeticName";
import { prepareAvatarImage, verifyAvatarImageLoads } from "@/lib/avatar-upload";
import { NOVA_BALANCE_EVENT } from "@/lib/nova-balance";
import GiftEventPopup from "@/components/GiftEventPopup";
import NoviFloatingChat from "@/components/NoviFloatingChat";
import { useExamModeFlag } from "@/components/exam-mode";
import { PWA_ICON_VERSION, PWA_KEYS, PWA_REINSTALL_URL, PWA_REINSTALL_SNOOZE_MS, shouldPromptPwaReinstall } from "@/lib/pwa-reinstall";
import GiftRain from "@/components/GiftRain";
import type { MaintenanceState } from "@/server/maintenance";

export type ShellUser = {
  userId: string;
  novaId: string;
  displayName: string;
  avatarSeed?: string;
  role: string;
  isPro: boolean;
  isTester?: boolean;
  /** 舊欄位相容；顯示層忽略，沒上傳頭像時顯示預設機器人。 */
  avatarChoice?: string;
  equippedFrameCode?: string | null;
  equippedTitleCode?: string | null;
  equippedNameStyleCode?: string | null;
};
function vapidKeyToUint8Array(base64String: string): ArrayBuffer {
  const padding = "=".repeat((4 - (base64String.length % 4)) % 4);
  const base64 = (base64String + padding).replace(/-/g, "+").replace(/_/g, "/");
  const raw = window.atob(base64);
  return Uint8Array.from(raw, (char) => char.charCodeAt(0)).buffer as ArrayBuffer;
}

type StudentNavItem = { href: string; label: string; icon: SymbolName };
/**
 * 學生導覽的唯一來源（2026-12-11 fix batch 9）：桌機側欄與手機底部導覽
 * 共用同一份清單，只有首頁 / Novi AI / 個人設定 / 排行榜 / 商店 / 題庫大雜燴 /
 * 單字總匯三明治。學測歷屆試題在題庫大雜燴裡面（Wei 2026-12-14），不另外占導覽列。
 * 段考衝刺已於 2026-12-14 移除（Wei：現在根本就沒有段考衝刺的東西）；線上學習已於 2026-12-12 隱藏；
 * 單字總匯三明治於 2026-12-12 恢復（Wei：單字總匯要留著），排在最後。
 * 以前兩邊各寫一份 inline 邏輯，容易不同步。
 */
function buildStudentNav(): StudentNavItem[] {
  return [
    { href: "/dashboard", label: "首頁", icon: "home" },
    { href: "/ai", label: "Novi AI", icon: "nova" },
    { href: "/profile", label: "個人設定", icon: "profile" },
    // "trophy" 不在 SymbolIcon 集合裡，用現有的 "crown"（排行榜／冠軍）——見 tests/branding-logo-zones.test.ts。
    { href: "/leaderboard", label: "排行榜", icon: "crown" },
    { href: "/shop", label: "商店", icon: "shop" },
    { href: "/checkin", label: "簽到", icon: "check" },
    { href: "/question-bank", label: "題庫大雜燴", icon: "archive" },
    { href: "/exam-vocabulary", label: "單字總匯三明治", icon: "tag" },
  ];
}




/**
 * 學測歷屆與單份段考試卷都在題庫裡面，所以在 /gsat 或
 * /exam-hubs/:id（試卷頁／學習報表）時亮的是「題庫大雜燴」。
 * 段考專區列表頁已移除（Wei 2026-12-14），導覽列本來就沒有它的入口。
 */
function isStudentNavActive(pathname: string, href: string): boolean {
  if (pathname === href || pathname.startsWith(`${href}/`)) return true;
  return href === "/question-bank" && (pathname === "/gsat" || pathname.startsWith("/gsat/") || pathname.startsWith("/exam-hubs/"));
}

const FEATURE_BY_PATH: Record<string, string> = { "/learning": "learning", "/solve": "solve", "/ai": "ai", "/compress": "compress", "/export": "export", "/essay": "essay", "/study": "study", "/learning-workspace": "learning-workspace", "/study-plan": "study-plan", "/english-reader": "english-reader", "/weekly": "weekly", "/challenge": "challenge", "/online-pk": "online-pk", "/grades": "grades", "/report": "report", "/admin": "admin", "/profile": "profile", "/dashboard": "dashboard" };
type SearchResult = { kind: string; id: string; title: string; subject?: string };
type InstallPromptEvent = Event & { prompt: () => Promise<void>; userChoice: Promise<{ outcome: "accepted" | "dismissed" }> };
export function AppShell({ user, children, maintenance }: { user: ShellUser; children: React.ReactNode; maintenance?: MaintenanceState | null }) {
  const pathname = usePathname();
  const router = useRouter();
  // Exam mode (Wei 2026-12-14): while an exam runs, hide the sidebar,
  // header, mobile bottom nav and the Novi FAB for fairness/focus; the
  // exam page shows its own minimal header (timer/progress/exit).
  const examMode = useExamModeFlag();
  const featureKey = Object.entries(FEATURE_BY_PATH).find(([path]) => pathname === path || pathname.startsWith(`${path}/`))?.[1] ?? "all";
  const toast = useToast();
  const [noviMinimized, setNoviMinimized] = useState(false);
  const [searchOpen, setSearchOpen] = useState(false);
  const [notifOpen, setNotifOpen] = useState(false);
  const [query, setQuery] = useState("");
  const [results, setResults] = useState<SearchResult[]>([]);
  const [searching, setSearching] = useState(false);
  const [installGuideOpen, setInstallGuideOpen] = useState(false);
  const [reinstallPromptOpen, setReinstallPromptOpen] = useState(false);
  const [reinstallLinkCopied, setReinstallLinkCopied] = useState(false);
  // Non-essential shell work (gift rain/popup, install/usage guides)
  // waits for first paint / idle — the page itself never waits
  // on any of it. shellReady flips once, shortly after entry.
  const [shellReady, setShellReady] = useState(false);
  const [notificationPromptStage, setNotificationPromptStage] = useState<0 | 1 | 2 | 3 | null>(null);
  const [inAppBrowser] = useState(() => typeof navigator !== "undefined" && /FBAN|FBAV|Instagram|Line\/|Twitter|MicroMessenger|; wv\)|WebView/i.test(navigator.userAgent || ""));
  const [androidDevice] = useState(() => typeof navigator !== "undefined" && /Android/i.test(navigator.userAgent || ""));
  const [installPrompt, setInstallPrompt] = useState<InstallPromptEvent | null>(null);
  const [accountMenuOpen, setAccountMenuOpen] = useState(false);
  const accountMenuRef = useRef<HTMLDivElement>(null);
  const mobileNavScrollRef = useRef<HTMLUListElement>(null);
  const [mobileNavScroll, setMobileNavScroll] = useState({ canLeft: false, canRight: true, progress: 0, thumb: 0.45 });
  const [mobileNavHiddenState, setMobileNavHiddenState] = useState<{ path: string; hidden: boolean }>({ path: "", hidden: false });
  const mobileNavHidden = mobileNavHiddenState.path === pathname && mobileNavHiddenState.hidden;
  const setMobileNavHidden = useCallback((hidden: boolean) => {
    setMobileNavHiddenState((prev) => (prev.path === pathname && prev.hidden === hidden ? prev : { path: pathname, hidden }));
  }, [pathname]);
  const mobileNavInteractingRef = useRef(false);
  const avatarInputRef = useRef<HTMLInputElement>(null);
  const [avatarBusy, setAvatarBusy] = useState(false);
  const [avatarSeedOverride, setAvatarSeedOverride] = useState<string | null>(null);
  const effectiveAvatarSeed = avatarSeedOverride ?? user.avatarSeed;
  const [redeemOpen, setRedeemOpen] = useState(false);
  const [redeemCode, setRedeemCode] = useState("");
  const [redeeming, setRedeeming] = useState(false);
  const [now, setNow] = useState(() => Date.now());
  const [usageRules, setUsageRules] = useState<{ required: boolean; document: { version: string; title: string; body: string } | null } | null>(null);
  const [usageRulesRead, setUsageRulesRead] = useState(false);
  const [usageRulesAccepted, setUsageRulesAccepted] = useState(false);
  const [claimingPro, setClaimingPro] = useState(false);
  const usageRulesRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    // One idle gate for the whole shell's non-essential work: gift
    // Gift surfaces mount only now.
    return onIdle(() => {
      setShellReady(true);
    }, 3000);
  }, []);

  const updateMobileNavScroll = useCallback(() => {
    const el = mobileNavScrollRef.current;
    if (!el) return;
    const max = el.scrollWidth - el.clientWidth;
    setMobileNavScroll({
      canLeft: el.scrollLeft > 4,
      canRight: max > 4 && el.scrollLeft < max - 4,
      progress: max > 0 ? Math.min(1, Math.max(0, el.scrollLeft / max)) : 0,
      thumb: el.scrollWidth > 0 ? Math.min(1, el.clientWidth / el.scrollWidth) : 1,
    });
  }, []);

  // Floating mobile dock (Wei 2026-12-14): keep the active item in view
  // inside the horizontal scroller without moving the page itself.
  useEffect(() => {
    const el = mobileNavScrollRef.current;
    if (!el) return;
    const active = el.querySelector<HTMLElement>('[aria-current="page"]');
    if (active) {
      const target = active.offsetLeft - (el.clientWidth - active.offsetWidth) / 2;
      const reduced = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
      el.scrollTo({ left: Math.max(0, target), behavior: reduced ? "auto" : "smooth" });
    }
    const raf = requestAnimationFrame(updateMobileNavScroll);
    window.addEventListener("resize", updateMobileNavScroll);
    return () => { cancelAnimationFrame(raf); window.removeEventListener("resize", updateMobileNavScroll); };
  }, [pathname, updateMobileNavScroll]);

  // Auto-hide floating dock (Wei 2026-12-14 17:08): scrolling down to read
  // content slides the dock away; scrolling back up (or reaching the top,
  // changing route, touching/focusing the dock) brings it back. Accumulated
  // delta + thresholds stop flicker from small movements and rubber-banding.
  useEffect(() => {
    let lastY = window.scrollY;
    let accumulated = 0;
    const onScroll = () => {
      const y = Math.max(0, window.scrollY);
      const delta = y - lastY;
      lastY = y;
      if (y < 80 || mobileNavInteractingRef.current) {
        accumulated = 0;
        setMobileNavHidden(false);
        return;
      }
      if (Math.abs(delta) < 1) return;
      accumulated = Math.sign(delta) === Math.sign(accumulated) ? accumulated + delta : delta;
      if (accumulated > 28 && y > 160) {
        setMobileNavHidden(true);
        accumulated = 0;
      } else if (accumulated < -14) {
        setMobileNavHidden(false);
        accumulated = 0;
      }
    };
    window.addEventListener("scroll", onScroll, { passive: true });
    return () => window.removeEventListener("scroll", onScroll);
  }, [pathname, setMobileNavHidden]);

  useEffect(() => {
    void apiGet<{ required: boolean; document: { version: string; title: string; body: string } | null }>("/auth/usage-rules")
      .then(setUsageRules)
      .catch(() => setUsageRules(null));
  }, [user.userId]);

  useEffect(() => {
    const startedAt = Number(sessionStorage.getItem("studynova:analytics-start") ?? Date.now());
    sessionStorage.setItem("studynova:analytics-start", String(startedAt));
    let ended = false;
    const endSession = () => {
      if (ended) return;
      ended = true;
      trackAnalytics("session_end", { durationMs: Math.max(0, Date.now() - startedAt) });
    };
    trackAnalytics("session_start", { metadata: { role: user.role } });
    window.addEventListener("pagehide", endSession);
    return () => { window.removeEventListener("pagehide", endSession); endSession(); };
  }, [user.role]);

  useEffect(() => {
    trackAnalytics("page_view", { route: pathname, metadata: { feature: featureKey } });
    if (featureKey !== "all") trackAnalytics("feature_use", { route: pathname, metadata: { feature: featureKey } });
  }, [pathname, featureKey]);

  const notif = useApi<{ notifications: Array<{ id: string; title: string; body: string; link: string; readAt: string | null; createdAt: string }>; unread: number }>(
    "/notifications",
  );
  // The dashboard summary is shared with the page inside the shell
  // (ShellDataContext) so the header and the dashboard do not each call
  // GET /dashboard on every entry. The trimmed endpoint returns only
  // what the header + dashboard show now: greeting, streak, Novi, Nova,
  // due-wrong count, announcements.
  const summary = useApi<DashboardSummary>(
    "/dashboard",
  );
  const checkin = useApi<{ signedToday: boolean }>("/checkin");
  const account = useApi<{ membership: { tier: string; expiresAt: string | null } | null }>("/account/overview");
  // 詢問 AI 額度只在帳號選單打開時才抓，選單關著不浪費請求。
  const quotas = useApi<{ quotas: Array<{ feature: string; label: string; enabled: boolean; proOnly: boolean; limit: number; used: number; remaining: number; unlimited: boolean; novaCost: number }>; isPro: boolean }>(accountMenuOpen ? "/quotas" : null);
  // 額度列：只顯示詢問 AI 的額度（Wei 2026-12-12：用量機制只留詢問 AI）。
  // 其他功能已不限量，不再列在這裡；用量最高的排前面，最多 5 項。
  const quotaRows = (quotas.data?.quotas ?? [])
    .filter((q) => isAiQuotaFeature(q.feature) && q.enabled && (q.unlimited || q.limit > 0))
    .map((q) => ({ ...q, pct: q.unlimited ? 0 : q.limit > 0 ? Math.min(100, Math.round((q.used / q.limit) * 100)) : 0 }))
    .sort((a, b) => b.pct - a.pct || a.label.localeCompare(b.label, "zh-TW"));
  // 今日總用量：有限額功能的已用 / 上限合計；不限量與未開放不計入。
  // 管理員帳號本身不受限制、全部不限量，所以不顯示總用量列。
  const totalUsage = computeTotalUsage(quotaRows);
  const proClaims = useApi<{ claims: Array<{ id: string; title: string; days: number; reason: string; status: string; grantedAt: string; claimedAt: string | null }> }>("/pro/claims/pending");
  const proDays = account.data?.membership?.expiresAt ? Math.max(0, Math.ceil((new Date(account.data.membership.expiresAt).getTime() - now) / 86400000)) : null;

  useEffect(() => {
    const timer = window.setInterval(() => setNow(Date.now()), 60000);
    return () => window.clearInterval(timer);
  }, []);

  // 帳號選單：點外面或按 Escape 就關上。2026-12-05 / 2026-12-11 兩次「選單壞掉」
  // 都是選單關不掉／定位跑掉被使用者感覺成壞掉；定位本身靠 theme 刪除修復，
  // 這裡補上關閉行為，並由 tests/account-menu-position.test.ts 鎖住。
  useEffect(() => {
    if (!accountMenuOpen) return;
    const onPointerDown = (event: MouseEvent) => {
      if (accountMenuRef.current && !accountMenuRef.current.contains(event.target as Node)) setAccountMenuOpen(false);
    };
    const onKeyDown = (event: KeyboardEvent) => {
      if (event.key === "Escape") setAccountMenuOpen(false);
    };
    document.addEventListener("mousedown", onPointerDown);
    document.addEventListener("keydown", onKeyDown);
    return () => {
      document.removeEventListener("mousedown", onPointerDown);
      document.removeEventListener("keydown", onKeyDown);
    };
  }, [accountMenuOpen]);
  useEffect(() => {
    let registration: ServiceWorkerRegistration | undefined;
    let cancelIdle: (() => void) | undefined;
    if ("serviceWorker" in navigator) {
      // Service-worker registration + update check wait for idle: the
      // update path can force a full reload, which must never happen
      // while the first paint is still going out.
      cancelIdle = onIdle(() => {
        navigator.serviceWorker.register("/sw.js").then((value) => {
          registration = value;
          void registration.update();
          const alreadyUpdated = sessionStorage.getItem("studynova:auto-updated-version");
          const activateUpdate = () => {
            if (alreadyUpdated === "done" || !registration?.waiting) return;
            sessionStorage.setItem("studynova:auto-updated-version", "pending");
            registration.waiting.postMessage({ type: "SKIP_WAITING" });
          };
          if (registration.waiting) activateUpdate();
          registration.addEventListener("updatefound", () => {
            const installing = registration?.installing;
            installing?.addEventListener("statechange", () => {
              if (installing.state === "installed" && navigator.serviceWorker.controller) activateUpdate();
            });
          });
          navigator.serviceWorker.addEventListener("controllerchange", () => {
            if (sessionStorage.getItem("studynova:auto-updated-version") === "pending") {
              sessionStorage.setItem("studynova:auto-updated-version", "done");
              window.location.reload();
            }
          });
        }).catch(() => {});
      }, 10_000);
    }
    const syncOfflineQueue = () => {
      registration?.active?.postMessage({ type: "STUDYNOVA_SYNC_NOW" });
      navigator.serviceWorker.controller?.postMessage({ type: "STUDYNOVA_SYNC_NOW" });
    };
    window.addEventListener("online", syncOfflineQueue);
    const standalone = window.matchMedia("(display-mode: standalone)").matches || Boolean((navigator as Navigator & { standalone?: boolean }).standalone);
    const newAccountPending = sessionStorage.getItem("sn-new-account-notification-pending") === "1";
    // Install guide: never on the first visit and never at 0ms. From the
    // second visit on it may appear after a real 5s delay.
    let visits = 1;
    try {
      visits = Number(localStorage.getItem("sn-visit-count") ?? "0") + 1;
      localStorage.setItem("sn-visit-count", String(visits));
    } catch { /* private mode: treat as a first visit */ }
    const guideTimer = !newAccountPending && !standalone && visits >= 2 && !localStorage.getItem("sn-install-guide-seen") ? window.setTimeout(() => setInstallGuideOpen(true), 5_000) : undefined;
    // PWA icon check (Wei 2026-12-15): content auto-updates, but the
    // home-screen LOGO does not. Browsers cannot read that icon, so use
    // standalone + first-seen/icon-version markers and ask once.
    let reinstallTimer: number | undefined;
    try {
      const now = Date.now();
      if (!localStorage.getItem(PWA_KEYS.firstSeen)) localStorage.setItem(PWA_KEYS.firstSeen, String(now));
      const num = (key: string) => { const v = Number(localStorage.getItem(key)); return Number.isFinite(v) && v > 0 ? v : null; };
      if (shouldPromptPwaReinstall({ standalone, now, firstSeenAt: num(PWA_KEYS.firstSeen), iconVersion: localStorage.getItem(PWA_KEYS.iconVersion), snoozeUntil: num(PWA_KEYS.snoozeUntil), dismissedVersion: localStorage.getItem(PWA_KEYS.dismissedVersion) })) {
        reinstallTimer = window.setTimeout(() => setReinstallPromptOpen(true), 3_000);
      }
    } catch { /* private mode */ }
    const onAppInstalled = () => { try { localStorage.setItem(PWA_KEYS.iconVersion, PWA_ICON_VERSION); localStorage.setItem(PWA_KEYS.firstSeen, String(Date.now())); } catch {} };
    window.addEventListener("appinstalled", onAppInstalled);
    // New-account notification prompt: same idea — after a real delay,
    // never 240ms into the first entry.
    const notificationTimer = newAccountPending ? window.setTimeout(() => {
      sessionStorage.removeItem("sn-new-account-notification-pending");
      if ("Notification" in window && Notification.permission !== "granted") setNotificationPromptStage(0);
    }, 10_000) : undefined;
    const onInstall = (event: Event) => { event.preventDefault(); setInstallPrompt(event as InstallPromptEvent); };
    window.addEventListener("beforeinstallprompt", onInstall);
    return () => { if (guideTimer) window.clearTimeout(guideTimer); if (reinstallTimer) window.clearTimeout(reinstallTimer); window.removeEventListener("appinstalled", onAppInstalled); if (notificationTimer) window.clearTimeout(notificationTimer); cancelIdle?.(); window.removeEventListener("beforeinstallprompt", onInstall); window.removeEventListener("online", syncOfflineQueue); };
  }, []);


  const markUsageRulesRead = useCallback(() => {
    const el = usageRulesRef.current;
    if (!el) return;
    if (el.scrollHeight <= el.clientHeight + 8 || el.scrollTop + el.clientHeight >= el.scrollHeight - 8) setUsageRulesRead(true);
  }, []);

  useEffect(() => {
    if (!usageRules?.required || !usageRules.document) return;
    const timer = window.setTimeout(markUsageRulesRead, 0);
    return () => window.clearTimeout(timer);
  }, [usageRules, markUsageRulesRead]);




  useEffect(() => {
    if (typeof window === "undefined" || typeof PerformanceObserver === "undefined") return;
    type VitalName = "FCP" | "LCP" | "CLS" | "TBT" | "TTI";
    const latest = new Map<VitalName, number>();
    const timers = new Map<VitalName, number>();
    const sent = new Set<VitalName>();
    const schedule = (name: VitalName, value: number) => {
      if (sent.has(name) || !Number.isFinite(value) || value < 0) return;
      latest.set(name, value);
      const previous = timers.get(name);
      if (previous) window.clearTimeout(previous);
      timers.set(name, window.setTimeout(() => {
        timers.delete(name);
        if (sent.has(name)) return;
        const metric = latest.get(name);
        if (metric === undefined) return;
        sent.add(name);
        void apiPost("/performance/vitals", { name, value: metric, route: pathname, navigationType: performance.getEntriesByType("navigation")[0]?.entryType ?? "navigation" }).catch(() => {
          // Observability must never block navigation, learning, or PK interactions.
        });
      }, 1_200));
    };
    const observers: PerformanceObserver[] = [];
    try {
      const paint = new PerformanceObserver((list) => { const entry = list.getEntries().find((item) => item.name === "first-contentful-paint"); if (entry) schedule("FCP", entry.startTime); });
      paint.observe({ type: "paint", buffered: true }); observers.push(paint);
    } catch {}
    try {
      const lcp = new PerformanceObserver((list) => { const entry = list.getEntries().at(-1); if (entry) schedule("LCP", entry.startTime); });
      lcp.observe({ type: "largest-contentful-paint", buffered: true }); observers.push(lcp);
    } catch {}
    try {
      let cls = 0;
      const layout = new PerformanceObserver((list) => { for (const entry of list.getEntries() as Array<PerformanceEntry & { value?: number; hadRecentInput?: boolean }>) if (!entry.hadRecentInput) cls += entry.value ?? 0; schedule("CLS", cls); });
      layout.observe({ type: "layout-shift", buffered: true }); observers.push(layout);
    } catch {}
    const nav = performance.getEntriesByType("navigation")[0] as PerformanceNavigationTiming | undefined;
    if (nav?.domInteractive) schedule("TTI", nav.domInteractive);
    return () => { observers.forEach((observer) => observer.disconnect()); timers.forEach((timer) => window.clearTimeout(timer)); };
  }, [pathname]);

  useEffect(() => {
    if (typeof window === "undefined") return;
    let timer: ReturnType<typeof setTimeout>;
    const sync = () => {
      if (document.visibilityState === "visible") window.dispatchEvent(new Event("studynova:sync"));
      timer = setTimeout(sync, 120_000);
    };
    timer = setTimeout(sync, 120_000);
    return () => clearTimeout(timer);
  }, []);

  useEffect(() => {
    if (typeof window === "undefined") return;
    const storageKey = "studynova:pk-presence-session";
    const sessionKey = sessionStorage.getItem(storageKey) ?? (window.crypto?.randomUUID?.() ?? `${Date.now()}-${Math.random().toString(36).slice(2)}`);
    sessionStorage.setItem(storageKey, sessionKey);
    let timer: ReturnType<typeof setTimeout>;
    let lastHeartbeatAt = 0;
    let started = false;
    const heartbeat = () => {
      if (!started) return;
      const now = Date.now();
      if (now - lastHeartbeatAt < 10_000) return;
      lastHeartbeatAt = now;
      const visible = document.visibilityState === "visible";
      void apiPost("/pk/presence/heartbeat", { sessionKey, state: visible ? "online" : "recently_active", metadata: { route: pathname, visibility: document.visibilityState } }).catch(() => {});
      timer = setTimeout(heartbeat, 300_000);
    };
    const onVisibility = () => heartbeat();
    // First heartbeat waits 10s past entry so the shell stays quiet
    // during first paint; visibility changes before that are ignored.
    timer = setTimeout(() => { started = true; heartbeat(); }, 10_000);
    document.addEventListener("visibilitychange", onVisibility);
    return () => { clearTimeout(timer); document.removeEventListener("visibilitychange", onVisibility); };
  }, [pathname, user.userId]);

  const runSearch = useCallback(async () => {
    if (query.trim().length < 1) return;
    setSearching(true);
    try {
      const res = await apiGet<{ results: SearchResult[] }>(`/search?q=${encodeURIComponent(query.trim())}`);
      setResults(res.results);
    } catch {
      toast.push("error", "搜尋失敗，請稍後再試");
    } finally {
      setSearching(false);
    }
  }, [query, toast]);


  const uploadAvatar = useCallback(async (file: File) => {
    setAvatarBusy(true);
    try {
      const prepared = await prepareAvatarImage(file);
      const form = new FormData();
      form.append("file", prepared.blob, prepared.filename);
      const res = await apiPost<{ avatarSeed: string; avatarUrl?: string }>("/account/avatar", form);
      setAvatarSeedOverride(res.avatarSeed);
      if (res.avatarUrl) await verifyAvatarImageLoads(res.avatarUrl);
      setAccountMenuOpen(false);
      // Shell 的 user 是 server-rendered：refresh 後 layout 重新取回新的 avatarSeed。
      router.refresh();
      toast.push("success", "個人頭像已更新；其他 StudyNova 使用者也能看到。");
    } catch (err) {
      toast.push("error", errorMessage(err));
    } finally {
      setAvatarBusy(false);
    }
  }, [router, toast]);

  const logout = useCallback(async () => {
    setAccountMenuOpen(false);
    await apiPost("/auth/logout");
    router.replace("/login");
    router.refresh();
  }, [router]);

  const redeemCoupon = useCallback(async () => {
    const code = redeemCode.trim();
    if (!code) {
      toast.push("error", "請輸入兌換碼");
      return;
    }
    setRedeeming(true);
    try {
      const result = await apiPost<{ redeemed: boolean; kind: "nova" | "xp" | "pro"; value: number }>("/coupons/redeem", { code });
      const reward = result.kind === "pro" ? `Nova Pro ${result.value} 天` : `${result.value} ${result.kind.toUpperCase()}`;
      toast.push("success", `兌換成功！獲得 ${reward}`);
      setRedeemCode("");
      setRedeemOpen(false);
      window.dispatchEvent(new Event("studynova:sync"));
    } catch (err) {
      toast.push("error", errorMessage(err));
    } finally {
      setRedeeming(false);
    }
  }, [redeemCode, toast]);

  async function enablePush(): Promise<boolean> {
    if (!("Notification" in window) || !("serviceWorker" in navigator)) {
      toast.push("info", "此瀏覽器不支援 PWA 推播，請改用最新版 Chrome 或 Safari");
      return false;
    }
    const permission = await Notification.requestPermission();
    if (permission !== "granted") {
      toast.push("info", "目前沒有開啟通知；之後仍可到個人設定重新開啟。");
      return false;
    }
    try {
      const config = await apiGet<{ configured: boolean; publicKey: string }>("/push/config");
      if (!config.configured || !config.publicKey) { toast.push("error", "管理員尚未設定 VAPID 推播金鑰"); return false; }
      const registration = await navigator.serviceWorker.ready;
      const existing = await registration.pushManager.getSubscription();
      const subscription = existing ?? await registration.pushManager.subscribe({ userVisibleOnly: true, applicationServerKey: vapidKeyToUint8Array(config.publicKey) });
      const json = subscription.toJSON() as { endpoint?: string; keys?: { p256dh?: string; auth?: string } };
      if (!json.endpoint || !json.keys?.p256dh || !json.keys.auth) throw new Error("瀏覽器沒有回傳完整推播訂閱資料");
      await apiPost("/push/subscribe", { endpoint: json.endpoint, keys: { p256dh: json.keys.p256dh, auth: json.keys.auth } });
      toast.push("success", "PWA 推播已啟用；新的學習提醒會通知你");
      return true;
    } catch (error) {
      toast.push("error", errorMessage(error));
      return false;
    }
  }
  const unread = notif.data?.unread ?? 0;
  // Realtime Nova balance (Wei 2026-12-14): header chip updates the moment
  // a flow earns/spends (event with server balance), and refetches the
  // summary when the tab regains focus so other-tab changes show too.
  const [novaOverride, setNovaOverride] = useState<number | null>(null);
  const nova = novaOverride ?? summary.data?.nova ?? 0;
  useEffect(() => {
    const onBalance = (event: Event) => {
      const balance = (event as CustomEvent<{ balance?: number }>).detail?.balance;
      if (typeof balance === "number") setNovaOverride(balance);
    };
    const onFocus = () => { setNovaOverride(null); summary.reload(); };
    window.addEventListener(NOVA_BALANCE_EVENT, onBalance);
    window.addEventListener("focus", onFocus);
    document.addEventListener("visibilitychange", onFocus);
    return () => {
      window.removeEventListener(NOVA_BALANCE_EVENT, onBalance);
      window.removeEventListener("focus", onFocus);
      document.removeEventListener("visibilitychange", onFocus);
    };
    // summary.reload is stable enough; re-subscribing per render is waste.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  const kindLabel = useMemo(
    () => ({ material: "教材", note: "筆記", quiz: "測驗", question: "題目", activity: "活動" }) as Record<string, string>,
    [],
  );

  return (
    <div className="min-h-dvh bg-white lg:flex">
      {usageRules?.required && usageRules.document && <div className="fixed inset-0 z-[120] flex justify-center overflow-y-auto bg-[#1E293B]/40 p-3 sm:p-5"><div className="m-auto flex max-h-[calc(100dvh-1.5rem)] w-full max-w-2xl flex-col overflow-hidden rounded-3xl border border-[#0E9F8A]/30 bg-white shadow-[0_2px_0_#e2e8f0] sm:max-h-[calc(100dvh-2.5rem)]"><div className="shrink-0 border-b border-[#e2e8f0] p-5 pb-4"><p className="text-xs tracking-widest text-[#0B7A6B]">StudyNova 使用規章 · v{usageRules.document.version}</p><h2 className="mt-2 text-xl font-bold sm:text-2xl">{usageRules.document.title}</h2><p className="mt-1 text-xs leading-5 text-muted">請在上方內容區滑動閱讀至最底部，閱讀完成後即可勾選同意。</p></div><div ref={usageRulesRef} onScroll={markUsageRulesRead} tabIndex={0} className="min-h-[220px] flex-1 touch-pan-y overflow-y-auto overscroll-contain whitespace-pre-wrap px-5 py-4 text-sm leading-8 text-slate-700 outline-none sm:px-7 sm:text-base">{usageRules.document.body}</div><div className="shrink-0 border-t border-[#e2e8f0] bg-white p-5 pt-4"><label className="flex cursor-pointer items-start gap-3 text-sm leading-6"><input type="checkbox" disabled={!usageRulesRead} checked={usageRulesAccepted} onChange={(event) => setUsageRulesAccepted(event.target.checked)} className="mt-1 h-4 w-4 shrink-0 accent-[#0E9F8A]" /><span>{usageRulesRead ? "我已完整閱讀並同意遵守 StudyNova 使用規章" : "請先將上方規章滑動閱讀到底部"}</span></label><Button full className="mt-4" disabled={!usageRulesRead || !usageRulesAccepted} onClick={async () => { await apiPost("/auth/usage-rules/consent", { version: usageRules.document?.version, readComplete: usageRulesRead, accepted: usageRulesAccepted }); setUsageRules({ ...usageRules, required: false }); window.location.reload(); }}>開始使用 StudyNova</Button></div></div></div>}
      {maintenance?.enabled && <MaintenanceNotice state={maintenance} />}
      {/* Desktop sidebar */}
      {!examMode && (
      <aside className="print:hidden sticky top-0 hidden h-dvh w-64 shrink-0 flex-col gap-1 border-r-[3px] border-[#1e293b] bg-[#0e9f8a] px-3 py-4 lg:flex">
        <Link href="/dashboard" className="focus-ring mb-4 block px-1 py-1" aria-label="StudyNova 首頁">
          <Wordmark size={42} variant="sidebar" />
        </Link>
        <nav className="flex-1 space-y-1 overflow-y-auto scroll-thin">
          {buildStudentNav().map((item) => {
            const active = isStudentNavActive(pathname, item.href);
            return (
              <Link
                key={item.href}
                href={item.href}
                aria-current={active ? "page" : undefined}
                className={`app-nav-link focus-ring flex items-center gap-3 rounded-xl px-3 py-2.5 text-sm transition ${
                  active ? "bg-white font-bold text-[#0B7A6B] shadow-[0_3px_0_#1e293b]" : "text-white/85 hover:bg-white/15 hover:text-white"
                }`}
              >
                <SymbolIcon name={item.icon} size={19} active={active} />
                <span className="truncate">{item.label}</span>
                {item.href === "/checkin" && checkin.data && !checkin.data.signedToday && <span aria-label="今日尚未簽到" className="ml-auto h-2 w-2 shrink-0 rounded-full bg-[#dc2626]" />}
              </Link>
            );
          })}
          {(user.role === "admin" || user.role === "owner") && (
            <Link href="/admin" className={`focus-ring mt-2 flex items-center gap-3 rounded-xl px-3 py-2.5 text-sm font-bold ${pathname === "/admin" || pathname.startsWith("/admin/") ? "bg-white text-[#0B7A6B] shadow-[0_3px_0_#1e293b]" : "text-white/85 hover:bg-white/15 hover:text-white"}`}>
              <SymbolIcon name="admin" size={19} /> <span>管理後台</span>
            </Link>
          )}
          {user.isTester && (
            <Link href="/tester" className="focus-ring tester-side-nav mt-2 flex items-center gap-3 rounded-xl border px-3 py-2.5 text-sm">
              <span aria-hidden="true">✦</span><span>測試員控制台</span><span className="tester-beta-badge">BETA</span>
            </Link>
          )}
        </nav>
        <div className="rounded-2xl border-2 border-[#1e293b] bg-white p-3 text-xs shadow-[0_3px_0_#1e293b]">
          <div className="flex items-center gap-2">
            <UserAvatar userId={user.userId} avatarSeed={effectiveAvatarSeed} displayName={user.displayName} avatarChoice={user.avatarChoice} frameCode={user.equippedFrameCode} size={36} />
            <div className="min-w-0">
              <p className="truncate font-medium"><CosmeticName name={user.displayName} nameStyleCode={user.equippedNameStyleCode} className={!user.equippedNameStyleCode && user.isPro ? "pro-name" : !user.equippedNameStyleCode && user.isTester ? "tester-name" : ""} /></p>
              <p className="truncate text-muted">{user.novaId}</p>
            </div>
          </div>
          <div className="mt-2 flex items-center gap-1.5">
            {user.isPro && <Badge tone="teal">Nova Pro</Badge>}
          </div>
          <button onClick={logout} className="focus-ring mt-3 w-full rounded-lg border border-[var(--line)] py-1.5 text-muted hover:text-[var(--text)]">
            登出
          </button>
          <p className="mt-3 text-[10px] tracking-wide text-muted">StudyNova v{APP_VERSION}</p>
        </div>
      </aside>
      )}

      <div className="min-w-0 flex-1">
        {/* Header */}
        {!examMode && (
        <header className="print:hidden sticky top-0 z-40 border-b-2 border-[#1e293b] bg-white">
          <div className="mx-auto flex max-w-6xl items-center gap-1.5 px-2 py-2.5 min-[480px]:gap-2 min-[480px]:px-3 sm:px-5">
            <Link href="/dashboard" className="focus-ring nav-mobile-logo flex min-w-0 items-center gap-2 lg:hidden" aria-label="回首頁">
              <LogoMark size={62} />
            </Link>
            <div className="flex-1" />
            <button onClick={() => setSearchOpen(true)} aria-label="搜尋" className="focus-ring rounded-xl border border-[var(--line)] px-2.5 py-2 text-sm hover:bg-[#F4FAF9]">
              <SymbolIcon name="search" size={18} />
            </button>
            <ShareInviteButton source="header" variant="header" />
            <Link href="/profile?tab=nova" aria-label={`Nova 點數 ${nova}，查看紀錄`} className="focus-ring flex shrink-0 items-center gap-1 rounded-full border-2 border-[#1e293b] bg-[#fef3c7] px-2 py-2 text-xs font-extrabold tabular-nums text-[#92400e] shadow-[0_3px_0_#1e293b] sm:px-2.5">
              <SymbolIcon name="nova" size={15} /> {nova}
            </Link>
            <button onClick={() => setNotifOpen(true)} aria-label="通知" className="focus-ring relative rounded-xl border border-[var(--line)] px-2.5 py-2 text-sm hover:bg-[#F4FAF9]">
              <SymbolIcon name="bell" size={18} />
              {unread > 0 && <span className="absolute -right-1 -top-1 rounded-full bg-[#E5484D] px-1.5 text-[10px] font-bold text-white">{unread > 9 ? "9+" : unread}</span>}
            </button>
            <div className="relative" ref={accountMenuRef}>
              <button
                type="button"
                onClick={() => setAccountMenuOpen((open) => !open)}
                aria-label="開啟帳號選單"
                aria-expanded={accountMenuOpen}
                aria-haspopup="menu"
                className={`focus-ring flex items-center gap-1.5 rounded-xl border px-1.5 py-1 text-left text-xs transition hover:bg-[#F4FAF9] sm:gap-2 sm:px-2 ${user.isPro ? "border-2 border-[#0E9F8A]" : "border-[var(--line)]"}`}
              >
                <UserAvatar userId={user.userId} avatarSeed={effectiveAvatarSeed} displayName={user.displayName} avatarChoice={user.avatarChoice} frameCode={user.equippedFrameCode} size={38} className={user.isTester ? "tester-avatar" : ""} />
                <span className="hidden max-w-[90px] truncate font-semibold sm:inline"><CosmeticName name={user.displayName} nameStyleCode={user.equippedNameStyleCode} className={!user.equippedNameStyleCode && user.isPro ? "pro-name" : !user.equippedNameStyleCode && user.isTester ? "tester-name" : ""} /></span>
                <span className="text-[10px] text-muted" aria-hidden="true">⌄</span>
              </button>
              {accountMenuOpen && (
                <div role="menu" aria-label="帳號選單" className="glass anim-pop absolute right-0 top-[calc(100%+0.5rem)] z-50 max-h-[calc(100dvh-4.5rem)] w-56 max-w-[calc(100vw-1rem)] scroll-thin overflow-y-auto rounded-2xl border border-[var(--line)] bg-[var(--surface-solid)] p-1.5 shadow-[0_18px_45px_rgba(0,0,0,0.35)] sm:w-64">
                  <div className="px-3 py-2.5">
                    <p className="truncate text-sm font-semibold"><CosmeticName name={user.displayName} nameStyleCode={user.equippedNameStyleCode} className={!user.equippedNameStyleCode && user.isPro ? "pro-name" : !user.equippedNameStyleCode && user.isTester ? "tester-name" : ""} /></p>
                    <TitleBadge titleCode={user.equippedTitleCode} className="mt-1 max-w-full" />
                    {user.isTester && <p className="mt-1 text-[11px] tester-name">✦ 測試員</p>}
                    <p className="mt-0.5 truncate text-[11px] text-muted">{user.novaId}</p>
                  </div>
                  <div className="border-t border-[var(--line)] pt-1.5">
                    <button
                      type="button"
                      role="menuitem"
                      disabled={avatarBusy}
                      onClick={() => avatarInputRef.current?.click()}
                      className="focus-ring flex w-full items-center justify-between rounded-xl px-3 py-2.5 text-left text-sm text-muted transition hover:bg-[#F4FAF9] hover:text-[var(--text)]"
                    >
                      <span>{avatarBusy ? "頭像上傳中…" : "更換頭像"}</span><span aria-hidden="true">↑</span>
                    </button>
                    <input ref={avatarInputRef} type="file" accept="image/jpeg,image/png,image/webp" aria-label="選擇個人頭像圖片" className="sr-only" onChange={(event) => { const file = event.target.files?.[0]; event.target.value = ""; if (file) void uploadAvatar(file); }} />
                    <Link
                      href="/profile"
                      role="menuitem"
                      onClick={() => setAccountMenuOpen(false)}
                      className="focus-ring flex w-full items-center justify-between rounded-xl px-3 py-2.5 text-sm text-muted transition hover:bg-[#F4FAF9] hover:text-[var(--text)]"
                    >
                      <span>個人設定</span><span aria-hidden="true">→</span>
                    </Link>
                    <Link
                      href="/invite"
                      role="menuitem"
                      onClick={() => setAccountMenuOpen(false)}
                      className="focus-ring flex w-full items-center justify-between rounded-xl px-3 py-2.5 text-sm text-muted transition hover:bg-[#F4FAF9] hover:text-[var(--text)]"
                    >
                      <span className="flex items-center gap-2"><SymbolIcon name="share" size={15} />分享給好友</span><span aria-hidden="true">→</span>
                    </Link>
                    <button
                      type="button"
                      role="menuitem"
                      onClick={() => { setAccountMenuOpen(false); setRedeemOpen(true); }}
                      className="focus-ring flex w-full items-center justify-between rounded-xl px-3 py-2.5 text-left text-sm text-[#6D28D9] transition hover:bg-[#EDE9FE]"
                    >
                      <span className="flex items-center gap-2"><span aria-hidden="true">✦</span>輸入兌換碼</span><span aria-hidden="true">→</span>
                    </button>
                    {user.isPro && <div className="px-3 py-2 text-xs text-[#0B7A6B]">PRO 剩餘 {proDays === null ? "∞" : `${proDays} 天`}</div>}
                    <Link href="/export?dataset=vocabulary" role="menuitem" onClick={() => setAccountMenuOpen(false)} className="focus-ring flex w-full items-center justify-between rounded-xl px-3 py-2.5 text-left text-sm text-muted transition hover:bg-[#F4FAF9] hover:text-[var(--text)]"><span>我的單字匯出（選格式）</span><span aria-hidden="true">↓</span></Link>
                    {quotaRows.length > 0 && (
                      <>
                        <div className="my-1.5 border-t border-[var(--line)]" />
                        <div className="px-3 py-2">
                          <div className="flex items-center justify-between gap-2">
                            <p className="text-xs font-semibold">詢問 AI 額度 · {quotas.data?.isPro ? "Nova Pro" : "免費方案"}</p>
                            <Link href="/profile" role="menuitem" onClick={() => setAccountMenuOpen(false)} className="shrink-0 text-[11px] text-[#0B7A6B] underline">查看全部</Link>
                          </div>
                          {totalUsage && (
                            <div className="mt-2.5">
                              <div className="flex items-center justify-between gap-2 text-[11px]">
                                <span className="font-semibold text-[var(--text)]">今日總用量</span>
                                <span className="shrink-0 tabular-nums">{totalUsage.used}/{totalUsage.limit} · {totalUsage.pct}%</span>
                              </div>
                              <div className="mt-1 h-1.5 overflow-hidden rounded-full bg-[#F4FAF9]">
                                <div className={`h-full rounded-full ${totalUsage.pct >= 90 ? "bg-[#E5484D]" : totalUsage.pct >= 70 ? "bg-[#FF7A6B]" : "bg-[#0E9F8A]"}`} style={{ width: `${totalUsage.pct}%` }} />
                              </div>
                            </div>
                          )}
                          {quotaRows.slice(0, 5).map((q) => (
                            <div key={q.feature} className="mt-2.5">
                              <div className="flex items-center justify-between gap-2 text-[11px]">
                                <span className="min-w-0 truncate text-muted">{q.label}{q.proOnly ? " · Pro" : ""}</span>
                                <span className="shrink-0 tabular-nums">{q.unlimited ? "不限量" : `${q.used}/${q.limit} · ${q.pct}%`}</span>
                              </div>
                              {!q.unlimited && (
                                <div className="mt-1 h-1.5 overflow-hidden rounded-full bg-[#F4FAF9]">
                                  <div className={`h-full rounded-full ${q.pct >= 90 ? "bg-[#E5484D]" : q.pct >= 70 ? "bg-[#FF7A6B]" : "bg-[#0E9F8A]"}`} style={{ width: `${q.pct}%` }} />
                                </div>
                              )}
                            </div>
                          ))}
                          {quotaRows.length > 5 && <p className="mt-2 text-[10px] text-muted">共 {quotaRows.length} 項額度，其餘請到個人設定查看</p>}
                        </div>
                      </>
                    )}
                    {quotas.loading && quotaRows.length === 0 && <p className="px-3 py-2 text-[11px] text-muted">額度載入中…</p>}
                    <div className="my-1.5 border-t border-[var(--line)]" />
                    <button
                      type="button"
                      role="menuitem"
                      onClick={() => void logout()}
                      className="focus-ring flex w-full items-center justify-between rounded-xl px-3 py-2.5 text-left text-sm text-[#E5484D] transition hover:bg-[#FFDFE0]"
                    >
                      <span>登出</span><span aria-hidden="true">↗</span>
                    </button>
                  </div>
                </div>
              )}
            </div>
          </div>
        </header>
        )}

        {!examMode && shellReady && <GiftRain />}
        {!examMode && shellReady && <GiftEventPopup />}

        <main style={examMode ? { paddingBottom: "calc(24px + env(safe-area-inset-bottom))" } : undefined} className={`app-main mx-auto min-w-0 overflow-x-clip px-3 sm:px-5 print:p-0 print:m-0 print:max-w-none ${examMode ? "max-w-4xl py-3 sm:py-4" : "max-w-6xl py-4 sm:py-6"}`}>
          <ShellDataContext.Provider value={{ dashboard: summary }}>
            {children}
          </ShellDataContext.Provider>
          {!examMode && (
          <footer aria-label="網站資訊" className="print:hidden mt-8 flex flex-wrap items-center justify-center gap-3 border-t border-[var(--line)] pt-4 text-[11px] text-muted">
            <Link href="/faq" className="underline">常見問題</Link>
            <Link href="/support" className="underline">回報問題</Link>
            <Link href="/privacy" className="underline">隱私條款</Link>
            <Link href="/terms" className="underline">使用條款</Link>
            <span>StudyNova AI</span>
          </footer>
          )}
        </main>
      </div>

      {/* Mobile bottom nav — floating dock (Wei 2026-12-14): detached pill,
          horizontally scrollable, next item peeks at the edge with fade +
          chevron + progress hints so it is obvious there is more. */}
      {!examMode && (
      <nav aria-label="手機主要導覽" className={`print:hidden bottom-nav floating-bottom-nav fixed inset-x-3 z-50 mx-auto max-w-lg lg:hidden ${mobileNavHidden ? "floating-bottom-nav-hidden" : ""}`}
        inert={mobileNavHidden}
        onTouchStart={() => { mobileNavInteractingRef.current = true; setMobileNavHidden(false); }}
        onTouchEnd={() => { mobileNavInteractingRef.current = false; }}
        onFocus={() => { mobileNavInteractingRef.current = true; setMobileNavHidden(false); }}
        onBlur={(event) => { if (!event.currentTarget.contains(event.relatedTarget as Node | null)) mobileNavInteractingRef.current = false; }}>
        <div className="relative">
          <ul
            ref={mobileNavScrollRef}
            onScroll={updateMobileNavScroll}
            aria-label="主要導覽項目，可左右滑動"
            className="mobile-nav-scroll no-scrollbar flex snap-x snap-proximity items-stretch justify-start gap-0.5 overflow-x-auto overscroll-x-contain px-1.5 pb-3 pt-1.5 touch-pan-x"
          >
            {buildStudentNav().map((item) => {
              const active = isStudentNavActive(pathname, item.href);
              return (
                <li key={item.href} className="w-[62px] shrink-0 snap-start">
                  <Link
                    href={item.href}
                    aria-label={item.href === "/checkin" && checkin.data && !checkin.data.signedToday ? "簽到，今日尚未簽到" : item.label}
                    aria-current={active ? "page" : undefined}
                    onFocus={(event) => event.currentTarget.scrollIntoView({ behavior: "smooth", inline: "nearest", block: "nearest" })}
                    className={`mobile-nav-item app-nav-link focus-ring relative flex min-h-[52px] flex-col items-center justify-center gap-0.5 rounded-[18px] px-0.5 py-1 text-[10px] font-medium leading-none ${active ? "bg-[#0e9f8a] font-bold text-white shadow-[0_3px_0_#1e293b] ring-2 ring-[#1e293b]" : "text-muted"}`}
                  >
                    {active && <span className="absolute left-1/2 top-0 h-[3px] w-8 -translate-x-1/2 rounded-full bg-[#ffc53d]" aria-hidden="true" />}
                    <span className="relative"><SymbolIcon name={item.icon} size={18} active={active} className="shrink-0" />{item.href === "/checkin" && checkin.data && !checkin.data.signedToday && <span aria-hidden="true" className="absolute -right-1.5 -top-1 h-2 w-2 rounded-full bg-[#dc2626] ring-2 ring-white" />}</span>
                    <span className="max-w-full break-words text-center leading-[1.25]">{item.label}</span>
                  </Link>
                </li>
              );
            })}
          </ul>
          {mobileNavScroll.canLeft && (
            <button
              type="button"
              aria-label="向左滑動看前面的導覽項目"
              onClick={() => mobileNavScrollRef.current?.scrollBy({ left: -160, behavior: "smooth" })}
              className="mobile-nav-hint mobile-nav-hint-left focus-ring"
            >
              <span className="mobile-nav-chevron mobile-nav-chevron-left" aria-hidden="true">‹‹</span>
            </button>
          )}
          {mobileNavScroll.canRight && (
            <button
              type="button"
              aria-label="向右滑動看更多導覽項目"
              onClick={() => mobileNavScrollRef.current?.scrollBy({ left: 160, behavior: "smooth" })}
              className="mobile-nav-hint mobile-nav-hint-right focus-ring"
            >
              <span className="mobile-nav-chevron" aria-hidden="true">››</span>
            </button>
          )}
          <div className="mobile-nav-progress" aria-hidden="true">
            <span style={{ width: `${Math.max(18, mobileNavScroll.thumb * 100)}%`, transform: `translateX(${mobileNavScroll.progress * (100 / Math.max(0.18, mobileNavScroll.thumb) - 100)}%)` }} />
          </div>
        </div>
      </nav>
      )}

      {/* Novi dock: the button opens the floating chat directly (Wei 2026-12-13 13:14), no navigation to /ai. Hidden on the /ai page itself, where the full chatroom already is. */}
      {!examMode && pathname !== "/ai" && !pathname.startsWith("/ai/") && (
        <div className="print:hidden novi-dock fixed right-3 z-[60] flex max-w-[calc(100vw-1.5rem)] flex-col items-end gap-2 sm:right-5">
          <div className="flex items-center gap-1.5">
            {noviMinimized ? (
              <button onClick={() => setNoviMinimized(false)} className="focus-ring glass min-h-10 rounded-full px-3 py-2 text-xs font-bold text-[#0B7A6B]" aria-label="展開 Novi">
                ✦
              </button>
            ) : (
              <>
                <button
                  onClick={() => setNoviMinimized(true)}
                  className="focus-ring glass flex h-9 w-9 items-center justify-center rounded-full text-xs text-muted"
                  aria-label="縮小 Novi"
                  title="縮小"
                >
                  －
                </button>
                <NoviFloatingChat />
              </>
            )}
          </div>
        </div>
      )}

      {/* Search modal */}
      <Modal open={searchOpen} onClose={() => setSearchOpen(false)} title="全站搜尋">
        <div className="flex gap-2">
          <Input
            value={query}
            onChange={(e) => setQuery(e.target.value)}
            onKeyDown={(e) => e.key === "Enter" && runSearch()}
            placeholder="搜尋教材、筆記、題目、測驗、活動…"
            autoFocus
          />
          <Button onClick={runSearch} loading={searching}>
            搜尋
          </Button>
        </div>
        <div className="mt-3 space-y-1.5">
          {searching && <Skeleton lines={4} />}
          {!searching && results.length === 0 && <p className="py-4 text-center text-xs text-muted">輸入關鍵字開始搜尋（只會搜尋你自己的內容與公開內容）</p>}
          {results.map((r) => (
            <div key={`${r.kind}-${r.id}`} className="glass-soft flex items-center justify-between gap-2 px-3 py-2 text-sm">
              <span className="min-w-0 truncate">{r.title}</span>
              <Badge tone="muted">{kindLabel[r.kind] ?? r.kind}</Badge>
            </div>
          ))}
        </div>
      </Modal>

      {/* Redeem code */}
      <Modal open={redeemOpen} onClose={() => { if (!redeeming) { setRedeemOpen(false); setRedeemCode(""); } }} title="輸入兌換碼">
        <div className="space-y-4">
          <div className="rounded-2xl border border-[#C4B5FD] bg-[#EDE9FE] p-3.5">
            <p className="text-sm font-medium text-[#6D28D9]">解鎖你的專屬獎勵</p>
            <p className="mt-1 text-xs leading-relaxed text-muted">輸入管理員提供的兌換碼，可獲得 Nova、XP 或 Nova Pro 天數。每組兌換碼每個帳號只能使用一次。</p>
          </div>
          <Field label="兌換碼" required hint="不區分大小寫，前後空白會自動移除。">
            <Input
              value={redeemCode}
              onChange={(e) => setRedeemCode(e.target.value.toUpperCase())}
              onKeyDown={(e) => { if (e.key === "Enter") void redeemCoupon(); }}
              placeholder="例如：NOVA-2026"
              maxLength={40}
              autoFocus
              autoComplete="off"
              spellCheck={false}
              disabled={redeeming}
            />
          </Field>
          <div className="flex flex-col-reverse gap-2 sm:flex-row sm:justify-end">
            <Button variant="ghost" onClick={() => { setRedeemOpen(false); setRedeemCode(""); }} disabled={redeeming}>取消</Button>
            <Button onClick={() => void redeemCoupon()} loading={redeeming} disabled={!redeemCode.trim()}>確認兌換</Button>
          </div>
        </div>
      </Modal>

      <Modal open={notificationPromptStage !== null} onClose={() => setNotificationPromptStage(null)} title={notificationPromptStage === 0 ? "要開啟 StudyNova 通知嗎？" : notificationPromptStage === 1 ? "😢 你確定嗎？" : notificationPromptStage === 2 ? "😠 你確定？" : "好吧，你贏了"}>
        <div className="space-y-4 text-sm">
          {notificationPromptStage === 0 && <><p className="leading-7 text-muted">開啟後可以收到段考提醒、每週小考、學習活動與 Novi 的重要通知。你也可以稍後在個人設定中開啟。</p><div className="flex gap-2"><Button full onClick={async () => { if (await enablePush()) setNotificationPromptStage(null); }}>開啟通知</Button><Button full variant="ghost" onClick={() => setNotificationPromptStage(1)}>不要</Button></div></>}
          {notificationPromptStage === 1 && <><p className="text-center text-4xl" aria-hidden="true">😢</p><p className="text-center leading-7 text-muted">通知可以提醒你段考、學習活動和 Novi 訊息喔。你確定不要嗎？</p><div className="flex gap-2"><Button full onClick={async () => { if (await enablePush()) setNotificationPromptStage(null); }}>好啦，開啟通知</Button><Button full variant="ghost" onClick={() => setNotificationPromptStage(2)}>我還是不要</Button></div></>}
          {notificationPromptStage === 2 && <><p className="text-center text-4xl" aria-hidden="true">😠</p><p className="text-center leading-7 text-muted">你確定？我不會再問一次囉！</p><div className="flex gap-2"><Button full onClick={async () => { if (await enablePush()) setNotificationPromptStage(null); }}>好啦，開啟通知</Button><Button full variant="ghost" onClick={() => setNotificationPromptStage(3)}>就是不要</Button></div></>}
          {notificationPromptStage === 3 && <><p className="text-center text-4xl" aria-hidden="true">😮‍💨</p><p className="leading-7 text-muted">好吧，你贏了，不開就不開。<br />但是如果你隨時想通，都可以到個人設定去開啟喔。<span className="ml-1" aria-hidden="true">♥</span></p><div className="flex gap-2"><Link href="/profile?tab=profile" className="focus-ring flex min-h-11 flex-1 items-center justify-center rounded-xl border border-[#7CC7E8] px-4 text-sm text-[#0B6FA4] hover:bg-[#E3F3FB]" onClick={() => setNotificationPromptStage(null)}>前往個人設定</Link><Button full variant="ghost" onClick={() => setNotificationPromptStage(null)}>我知道了</Button></div></>}
        </div>
      </Modal>
      <Modal open={reinstallPromptOpen && !examMode} onClose={() => { try { localStorage.setItem(PWA_KEYS.snoozeUntil, String(Date.now() + PWA_REINSTALL_SNOOZE_MS)); } catch {} setReinstallPromptOpen(false); }} title="主畫面 LOGO 可能還是舊的">
        <div className="space-y-3 text-sm">
          <div className="flex items-center gap-3 rounded-2xl bg-[#E6F7F3] p-3">
            {/* eslint-disable-next-line @next/next/no-img-element */}
            <img src={`/icon-192.png?v=${PWA_ICON_VERSION}`} alt="StudyNova 新 LOGO" className="h-14 w-14 rounded-2xl" />
            <p className="leading-6 text-muted">網站內容會自動更新，但主畫面的 LOGO 不會。如果你的圖示還不是這個新 LOGO，請重新安裝一次。</p>
          </div>
          <div className="grid gap-2 text-xs text-muted sm:grid-cols-2">
            <div className="glass-soft p-3"><p className="font-semibold text-[#1E293B]">iPhone／iPad</p><p className="mt-1">長按主畫面舊圖示 → 移除 App → 用 Safari 開 StudyNova → 分享 → 加入主畫面。</p></div>
            <div className="glass-soft p-3"><p className="font-semibold text-[#1E293B]">Android</p><p className="mt-1">長按主畫面舊圖示 → 解除安裝 → 用 Chrome 開 StudyNova → ⋮ → 安裝應用程式。</p></div>
          </div>
          <div className="rounded-2xl border border-[#BFE8DC] bg-[#F4FBF8] p-3">
            <p className="text-xs font-semibold text-[#1E293B]">重新安裝時，用瀏覽器開啟這個連結：</p>
            <div className="mt-2 flex items-center gap-2">
              <a href={PWA_REINSTALL_URL} target="_blank" rel="noreferrer" className="min-w-0 flex-1 truncate rounded-xl bg-white px-3 py-2.5 text-xs font-medium text-[#0B6FA4] underline decoration-[#7CC7E8] underline-offset-2">{PWA_REINSTALL_URL}</a>
              <Button variant="ghost" className="shrink-0 whitespace-nowrap" onClick={async () => { try { await navigator.clipboard.writeText(PWA_REINSTALL_URL); setReinstallLinkCopied(true); window.setTimeout(() => setReinstallLinkCopied(false), 2000); } catch { setReinstallLinkCopied(false); } }}>{reinstallLinkCopied ? "已複製 ✓" : "複製連結"}</Button>
            </div>
            <p aria-live="polite" className="mt-1.5 min-h-4 text-[11px] text-[#0F766E]">{reinstallLinkCopied ? "連結已複製，貼到 Safari／Chrome 開啟即可。" : ""}</p>
          </div>
          <p className="text-[11px] text-muted">重新安裝不會刪掉你的帳號和學習紀錄。</p>
          <div className="flex flex-col gap-2 sm:flex-row">
            <Button full onClick={() => { try { localStorage.setItem(PWA_KEYS.dismissedVersion, PWA_ICON_VERSION); localStorage.setItem(PWA_KEYS.iconVersion, PWA_ICON_VERSION); } catch {} setReinstallPromptOpen(false); }}>我的已經是新 LOGO</Button>
            <Button full variant="ghost" onClick={() => { try { localStorage.setItem(PWA_KEYS.snoozeUntil, String(Date.now() + PWA_REINSTALL_SNOOZE_MS)); } catch {} setReinstallPromptOpen(false); }}>稍後提醒我</Button>
          </div>
        </div>
      </Modal>
            {/* First-login PWA and notification guide */}
      <Modal open={installGuideOpen} onClose={() => { localStorage.setItem("sn-install-guide-seen", "1"); setInstallGuideOpen(false); }} title="先把 StudyNova 加到主畫面">
        <div className="space-y-3 text-sm">
          {inAppBrowser && <div className="rounded-xl border-2 border-rose-300/70 bg-[#E5484D]/15 p-3 text-xs leading-5 text-[#E5484D]"><p className="font-black">目前是在 App 內建瀏覽器中</p><p className="mt-1">為了避免安裝失敗或被誤判，請點右上角／右下角的「⋯」或分享按鈕，選擇「在 Chrome／Safari 開啟」，再回到這裡安裝。StudyNova 不會要求下載任何不明檔案。</p></div>}
          {androidDevice && <div className="rounded-xl border-2 border-[#B45309]/40 bg-[#FEF3C7] p-3 text-xs leading-5 text-[#B45309]"><p className="font-black">Android 安裝提醒</p><p className="mt-1">若 Chrome 顯示安全警告，請先點「了解詳細」，確認網址是你的 StudyNova 網站，再按「仍要安裝」。請勿在網址不正確或來源不明時繼續。</p></div>}
          <p className="text-muted">為了即時收到限定功能、每週小考與 Novi 提醒，請先開啟通知，再把網站安裝到手機主畫面。</p>
          {installPrompt && <Button full onClick={async () => { await installPrompt.prompt(); await installPrompt.userChoice; setInstallPrompt(null); }}>📱 把 StudyNova 加到主畫面</Button>}
          {!installPrompt && <p className="rounded-xl border border-[var(--line)] bg-[#F4FAF9] p-3 text-xs text-muted">目前瀏覽器沒有提供可操作的安裝流程。若要安裝，請使用瀏覽器原生的「加入主畫面／安裝應用程式」選單；StudyNova 不會製造假的安裝按鈕。</p>}
          <Button full variant="ghost" onClick={() => void enablePush()}>開啟通知</Button>
          <div className="grid gap-2 text-xs text-muted sm:grid-cols-2">
            <div className="glass-soft p-3"><p className="font-semibold text-[#1E293B]">iPhone／iPad</p><p className="mt-1">使用 Safari 開啟網站 → 點底部分享按鈕 → 選「加入主畫面」→ 按「加入」。請先在 iOS 設定 → 通知 → Safari 開啟通知。</p></div>
            <div className="glass-soft p-3"><p className="font-semibold text-[#1E293B]">Android</p><p className="mt-1">使用 Chrome 開啟網站 → 點右上角 ⋮ → 選「安裝應用程式」或「加到主畫面」→ 確認安裝。出現通知提示時請選「允許」。</p></div>
          </div>
          <p className="text-[11px] text-muted">你也可以稍後在個人設定重新查看教學。網站會在開啟期間每 10 秒同步公告與通知。</p>
        </div>
      </Modal>


      {/* Notifications */}
      <Modal open={notifOpen} onClose={() => setNotifOpen(false)} title="通知">
        <div className="mb-2 flex justify-end">
          <Button
            size="sm"
            variant="ghost"
            onClick={async () => {
              await apiPost("/notifications/read", {});
              await notif.reload();
            }}
          >
            全部標為已讀
          </Button>
        </div>
        <div className="max-h-[60vh] space-y-2 overflow-y-auto scroll-thin">
          {notif.loading && <Skeleton lines={4} />}
          {!notif.loading && !notif.data?.notifications.length && <p className="py-6 text-center text-xs text-muted">目前沒有通知</p>}
          {notif.data?.notifications.map((n) => (
            <Link
              key={n.id}
              href={n.link || "/dashboard"}
              onClick={async () => {
                await apiPost("/notifications/read", { id: n.id });
                setNotifOpen(false);
                await notif.reload();
              }}
              className={`focus-ring block rounded-xl border px-3 py-2.5 text-sm transition hover:bg-[#F4FAF9] ${n.readAt ? "border-[var(--line)] opacity-70" : "border-[#0E9F8A]/40 bg-[#0E9F8A]/5"}`}
            >
              <p className="font-medium">{n.title}</p>
              {n.body && <p className="mt-0.5 text-xs text-muted">{n.body}</p>}
              <p className="mt-1 text-[10px] text-muted">{new Date(n.createdAt).toLocaleString("zh-TW")}</p>
            </Link>
          ))}
        </div>
      </Modal>

      {proClaims.data?.claims[0] && (
        <Modal open onClose={() => undefined} title={proClaims.data.claims[0].title}>
          <div className="space-y-4">
            <div className="rounded-2xl border border-violet-300/35 bg-[#ede9fe] p-5 text-center">
              <p className="text-xs font-bold tracking-[.2em] text-[#0b6fa4]">NOVA PRO REWARD</p>
              <p className="mt-3 text-4xl font-black text-[#1e293b]">{proClaims.data.claims[0].days} 天</p>
              <p className="mt-1 text-sm text-muted">這份資格已準備好，點擊領取後才會正式啟用。</p>
            </div>
            {proClaims.data.claims[0].reason && <p className="text-sm leading-6 text-muted">授予原因：{proClaims.data.claims[0].reason}</p>}
            <Button className="w-full" loading={claimingPro} onClick={async () => {
              setClaimingPro(true);
              try {
                await apiPost(`/pro/claims/${proClaims.data!.claims[0].id}/claim`, {});
                await Promise.all([proClaims.reload(), account.reload()]);
                toast.push("success", "Nova Pro 已啟用");
              } catch (error) {
                toast.push("error", error instanceof Error ? error.message : "Pro 領取失敗");
              } finally {
                setClaimingPro(false);
              }
            }}>立即領取</Button>
          </div>
        </Modal>
      )}
    </div>
  );
}
