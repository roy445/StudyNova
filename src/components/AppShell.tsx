"use client";

import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import { useCallback, useEffect, useMemo, useRef, useState } from "react";
import { LogoMark, NoviAvatar, Wordmark, type NoviState } from "./brand";
import { SymbolIcon, type SymbolName } from "./Symbol";
import { Badge, Button, Field, Input, Modal, Skeleton, useToast } from "./ui";
import { apiDelete, apiGet, apiPatch, apiPost, errorMessage, trackAnalytics, useApi } from "@/lib/api";
import { formatPlanLimits } from "@/lib/plan-limit-text";
import { APP_VERSION } from "@/lib/app-version";
import { MaintenanceNotice } from "@/components/MaintenanceNotice";
import FestivalBanner from "@/components/FestivalBanner";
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
};
type MyExamPkRoom = { id: string; activityId: string; roomCode: string; hostUserId: string; subject: string; scope: string; status: string; maxPlayers: number; durationMinutes: number; activityName: string; participantStatus: string; joinedAt: string };

function vapidKeyToUint8Array(base64String: string): ArrayBuffer {
  const padding = "=".repeat((4 - (base64String.length % 4)) % 4);
  const base64 = (base64String + padding).replace(/-/g, "+").replace(/_/g, "/");
  const raw = window.atob(base64);
  return Uint8Array.from(raw, (char) => char.charCodeAt(0)).buffer as ArrayBuffer;
}

type NavItem = { href: string; label: string; icon: SymbolName; special?: boolean; featured?: boolean; closeAt?: string | null };
const ROTATING_NEW_FEATURES: NavItem[] = [
  { href: "/learning-workspace", label: "AI 教材工作區", icon: "study", featured: true },
  { href: "/learning", label: "影片學習", icon: "book", featured: true },
  { href: "/essay", label: "作文批改", icon: "pen", featured: true },
  { href: "/introduce", label: "v1.2.0 新功能", icon: "spark", featured: true },
];
const NAV: NavItem[] = [
  { href: "/dashboard", label: "首頁", icon: "home" },
  { href: "/study-plan", label: "Nova Plan", icon: "spark", featured: true },
  { href: "/study", label: "學習", icon: "study" },
  { href: "/ai", label: "Novi AI", icon: "nova" },
  { href: "/english-reader", label: "英文閱讀", icon: "study", featured: true },
  { href: "/weekly", label: "小考", icon: "weekly" },
  { href: "/profile", label: "我的", icon: "profile" },
];

const PAGE_PROMPTS: Record<string, string> = {
  "/dashboard": "首頁提供學習紀錄、錯題、單字與公告；請從學習中心選擇要使用的功能。",
  "/learning": "可以先選擇科目，再開啟線上課程、教材、錯題或單字功能。",
  "/study": "可以選擇錯題、單字或專注工具；需要解釋時直接輸入問題。教材整理請進入獨立 AI 教材工作區。",
  "/learning-workspace": "這裡會沿用同一份真實教材，完成摘要、講義、單字、測驗、Novi、朗讀與複習。",
  "/english-reader": "上傳英文文章、圖片或 PDF，分析單字與句子，並逐句朗讀高亮。",
  "/study-plan": "Nova Plan 會依照你的真實學習紀錄、弱點與教材使用狀況，建立個人化讀書安排。",
  "/weekly": "這裡可以查看小考、刷題、單字與解析；要不要先看看本週重點？",
  "/challenge": "挑戰功能會顯示可參加的題目與對戰規則。",
  "/online-pk": "線上 PK 的答案、計時與分數由伺服器驗證。",
  "/grades": "我可以幫你看成績趨勢，找出下一個最值得補強的科目。",
  "/ai": "輸入題目或概念，我會提供步驟、差異比較與解析。",
  "/solve": "其他科目的題目可以放到解題專區，選擇需要的解析模式。",
  "/profile": "可以在這裡調整帳號、學習設定與會員資訊。",
};



const NOVI_MODES = [
  { key: "teacher", label: "學習教練", description: "陪你規劃學習、拆解觀念，讓今天先完成一小步。" },
  { key: "solve", label: "解題模式", description: "一步一步分析題目，不直接跳到答案。" },
  { key: "hint", label: "提示模式", description: "只給剛剛好的提示，保留你自己思考的空間。" },
  { key: "exam", label: "考試模式", description: "用考試節奏練習，先作答再看解析。" },
  { key: "note", label: "筆記模式", description: "把重點整理成清楚、可複習的筆記。" },
  { key: "wrong", label: "錯題模式", description: "找出錯題背後的觀念漏洞，安排補強。" },
  { key: "review", label: "複習模式", description: "依照記憶曲線幫你回顧最容易忘記的內容。" },
  { key: "quick", label: "快速模式", description: "用最短的回答，快速處理一個明確問題。" },
];

const SIDE_NAV: Array<{ href: string; label: string; icon: SymbolName }> = [
  { href: "/dashboard", label: "首頁", icon: "home" },
  { href: "/study-plan", label: "Nova Plan", icon: "spark" },
  { href: "/study", label: "學習中心", icon: "study" },
  { href: "/ai", label: "Novi AI", icon: "nova" },
  { href: "/pk", label: "線上 PK", icon: "duel" },
  { href: "/weekly", label: "小考", icon: "weekly" },
  { href: "/profile", label: "我的 Nova", icon: "profile" },
];
type ExamVocabularyCatalog = { enabled: boolean; totalItems: number };
  const FEATURE_BY_PATH: Record<string, string> = { "/learning": "learning", "/solve": "solve", "/ai": "ai", "/compress": "compress", "/export": "export", "/essay": "essay", "/study": "study", "/learning-workspace": "learning-workspace", "/study-plan": "study-plan", "/english-reader": "english-reader", "/weekly": "weekly", "/challenge": "challenge", "/online-pk": "online-pk", "/grades": "grades", "/report": "report", "/admin": "admin", "/profile": "profile", "/dashboard": "dashboard" };
const FEATURE_GUIDANCE: Record<string, { title: string; text: string }> = {
  learning: { title: "線上學習使用提醒", text: "課程內容依正式教材建立；尚未完成的科目與互動模型會明確顯示開發中，不使用假功能。" },
  dashboard: { title: "首頁使用提醒", text: "今日建議僅供參考，可依時間與狀態自由選擇，不需要全部完成。" },
  ai: { title: "Novi AI 使用提醒", text: "切換模式後請查看用途說明；涉及成績、錯題、計畫或寫入資料時，請先確認授權與動作預覽。" },
  solve: { title: "解題專區使用提醒", text: "解題專區開放各科目；可以貼上文字或上傳題目圖片。AI 解析是學習輔助，請先理解步驟再確認答案。" },
  compress: { title: "智慧壓縮使用提醒", text: "請確認原始檔案、目標大小與輸出格式；批次壓縮後請先預覽內容，再下載 ZIP。" },
  export: { title: "資料匯出使用提醒", text: "只會匯出你的資料。請先查看樣本預覽，正式下載前會兩次確認並扣除對應 Nova。" },
  essay: { title: "作文批改使用提醒", text: "AI 建議僅供學習參考，請自行檢查文意、引用與老師要求後再提交。" },
  study: { title: "學習中心使用提醒", text: "複習與專注紀錄可依你的節奏調整；儲存前請確認日期、範圍與內容。" },
  "learning-workspace": { title: "AI 教材工作區使用提醒", text: "請選取或匯入一份真實教材；摘要、講義、單字、測驗與複習會沿用同一個教材 ID。" },
  "study-plan": { title: "Nova Plan 使用提醒", text: "這裡的計畫、分析與教材限制由你的真實學習紀錄與後台方案設定決定；不要上傳不屬於自己的私人資料。" },
  "english-reader": { title: "英文閱讀器使用提醒", text: "目前限定英文科目與 Nova Pro；AI 只整理你提供的原文，請核對 OCR 與翻譯結果。" },
  weekly: { title: "測驗與刷題使用提醒", text: "提交前請確認答案；測驗結果與獎勵會依系統最後提交紀錄計算。" },
  challenge: { title: "挑戰功能使用提醒", text: "請確認挑戰對象、題目與截止時間；不要分享帳號、密碼或個人敏感資料。" },
  "online-pk": { title: "線上 PK 使用提醒", text: "每題答案、計時與分數都由伺服器驗證；斷線可在短時間內重連，請不要分享私人房間密碼。" },
  grades: { title: "成績分析使用提醒", text: "分析結果是學習參考，不代表正式校務成績；請確認輸入資料正確。" },
  profile: { title: "帳號與 Nova 使用提醒", text: "請妥善保管帳號與兌換碼；Nova 交易與會員變更以系統紀錄為準。" },
  report: { title: "學習報告使用提醒", text: "報告是根據你的學習紀錄產生的趨勢參考，不等同正式校務成績。" },
  admin: { title: "管理後台使用提醒", text: "後台操作會留下 Audit Log；涉及服務開關、資料與獎勵設定時請先確認影響範圍。" },
};
const FEATURE_STEPS: Record<string, string[]> = {
  dashboard: ["先看今日進度與待複習數量。", "選一個現在做得到的任務開始，不必一次完成全部。", "完成後勾選任務，系統會記錄進度與獎勵。"],
  ai: ["Novi 可協助英文學習，也能處理你帶來的其他科目題目。", "英文圖片 OCR 請使用清楚的 JPG、PNG 或 WebP；其他科目請直接使用解題模式或詢問 Novi。", "AI 結果僅供學習參考，寫入教材、筆記或題庫前請先確認預覽。"],
  solve: ["選擇題目科目，再貼上文字或上傳圖片／PDF。", "先選擇引導解題、完整解析或重點整理模式。", "確認 AI 步驟與答案；需要更多協助時可以直接開啟 Novi。"],
  compress: ["選擇圖片或 PDF，確認檔案類型與大小。", "設定目標尺寸或品質後開始處理。", "先預覽結果，再下載單檔或 ZIP。"],
  export: ["選擇要匯出的資料範圍與格式。", "查看樣本與檔案大小估算。", "確認扣除 Nova 後再下載，匯出紀錄會保留。"],
  essay: ["貼上或上傳英文作文，確認題目與字數。", "等待 OCR 與批改完成，查看錯誤分類及修改建議。", "自行複核文意與老師要求，不要直接照抄 AI 結果。"],
  study: ["StudyNova 主要提供英文教材、OCR、測驗、錯題與單字學習。", "圖片 OCR 每次使用前都會提醒：目前只支援英文科目；其他科目請到解題專區或直接詢問 Novi。", "AI 轉成筆記、題目或單字前，先查看辨識內容。"],
  "study-plan": ["先查看今日專屬安排與學習雷達。", "完成任務後勾選區塊，Nova Plan 會依最新紀錄重新規劃。", "上傳教材前查看方案使用狀況；檔案大小、數量、容量與分析額度會由服務端驗證。"],
  weekly: ["開始前查看範圍、時間與答題規則。", "每題作答後確認選項，提交前再檢查一次。", "完成後查看分數、錯題與獎勵紀錄。"],
  challenge: ["選擇娛樂模式或 Nova Stake 模式，確認籌碼與負債規則。", "開始後依速度與正確率作答；已出現的題目與選項不會重複。", "完成後查看比分、錯題數與獎勵結算。"],
  "online-pk": ["先選快速配對、邀請好友或建立自訂房間。", "開始後依照每題倒數作答；答案與計分由伺服器驗證。", "結算後可把錯題加入複習或單字資料夾。"],
  grades: ["確認科目、日期範圍與成績資料。", "查看趨勢、弱點與建議學習方向。", "將建議轉成可執行的複習任務。"],
  profile: ["查看帳號、會員、Nova 與學習偏好。", "修改設定後確認儲存結果。", "遇到問題保留錯誤代碼、Request ID 與發生時間。"],
  report: ["查看英文學習期間、正確率、錯題與弱點趨勢。", "確認單字、句型、閱讀與測驗表現。", "其他科目若需要解答，請使用解題專區或直接詢問 Novi。"],
  admin: ["先查看系統狀態與近期錯誤。", "修改服務開關或功能權限前確認影響範圍。", "完成後到 Audit Log 檢查操作結果與錯誤代碼。"],
};

type SearchResult = { kind: string; id: string; title: string; subject?: string };
type InstallPromptEvent = Event & { prompt: () => Promise<void>; userChoice: Promise<{ outcome: "accepted" | "dismissed" }> };
export function AppShell({ user, children, maintenance }: { user: ShellUser; children: React.ReactNode; maintenance?: MaintenanceState | null }) {
  const pathname = usePathname();
  const router = useRouter();
  const featureKey = Object.entries(FEATURE_BY_PATH).find(([path]) => pathname === path || pathname.startsWith(`${path}/`))?.[1] ?? "all";
  const pagePrompt = Object.entries(PAGE_PROMPTS).find(([path]) => pathname === path || pathname.startsWith(`${path}/`))?.[1] ?? "需要我協助你完成目前這一步嗎？";
  const toast = useToast();
  const [noviOpen, setNoviOpen] = useState(false);
  const [noviMinimized, setNoviMinimized] = useState(false);
  const [searchOpen, setSearchOpen] = useState(false);
  const [notifOpen, setNotifOpen] = useState(false);
  const [query, setQuery] = useState("");
  const [results, setResults] = useState<SearchResult[]>([]);
  const [searching, setSearching] = useState(false);
  const [noviState, setNoviState] = useState<NoviState>("idle");
  const [advice, setAdvice] = useState<string>("");
  const [adviceLoading, setAdviceLoading] = useState(false);
  const [installGuideOpen, setInstallGuideOpen] = useState(false);
  const [notificationPromptStage, setNotificationPromptStage] = useState<0 | 1 | 2 | 3 | null>(null);
  const [usageGuideOpen, setUsageGuideOpen] = useState(false);
  const [inAppBrowser] = useState(() => typeof navigator !== "undefined" && /FBAN|FBAV|Instagram|Line\/|Twitter|MicroMessenger|; wv\)|WebView/i.test(navigator.userAgent || ""));
  const [androidDevice] = useState(() => typeof navigator !== "undefined" && /Android/i.test(navigator.userAgent || ""));
  const [installPrompt, setInstallPrompt] = useState<InstallPromptEvent | null>(null);
  const [accountMenuOpen, setAccountMenuOpen] = useState(false);
  const [redeemOpen, setRedeemOpen] = useState(false);
  const [redeemCode, setRedeemCode] = useState("");
  const [redeeming, setRedeeming] = useState(false);
  const [pkRoomOpen, setPkRoomOpen] = useState(false);
  const [pkRoomCode, setPkRoomCode] = useState("");
  const [myPkRooms, setMyPkRooms] = useState<MyExamPkRoom[]>([]);
  const [pkRoomLoading, setPkRoomLoading] = useState(false);
  const [pkRoomJoining, setPkRoomJoining] = useState(false);
  const [now, setNow] = useState(() => Date.now());
  const [rotatingFeatureIndex, setRotatingFeatureIndex] = useState(0);
  const [quickChatId, setQuickChatId] = useState<string | null>(null);
  const [quickChatMode, setQuickChatMode] = useState("teacher");
  const [quickChatInput, setQuickChatInput] = useState("");
  const [quickChatReply, setQuickChatReply] = useState("");
  const [quickChatSending, setQuickChatSending] = useState(false);
  const [usageRules, setUsageRules] = useState<{ required: boolean; document: { version: string; title: string; body: string } | null } | null>(null);
  const [usageRulesRead, setUsageRulesRead] = useState(false);
  const [usageRulesAccepted, setUsageRulesAccepted] = useState(false);
  const [claimingPro, setClaimingPro] = useState(false);
  const usageRulesRef = useRef<HTMLDivElement>(null);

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
  const summary = useApi<{ nova: number; novi: { level: number; xp: number; skin: string; core: string; effect: string; float: string } | null; greeting: string; dueWrong: number; tasks: Array<{ id: string; title: string; progress: number; target: number }>; announcements?: Array<{ id: string; title: string; body: string; link: string; pinned: boolean; targetFeature?: string; category?: string; image?: string }> }>(
    "/dashboard",
  );
  const examPrep = useApi<{ activities: Array<{ id: string; closeAt: string | null; effectiveStatus: string }>; profile: { schoolLevel: string | null; grade: number | null } | null }>("/exam-prep/available");
  const examVocabulary = useApi<ExamVocabularyCatalog>("/exam-vocabulary/catalog");
  const account = useApi<{ membership: { tier: string; expiresAt: string | null } | null }>("/account/overview");
  // 方案額度只在帳號選單打開時才抓，選單關著不浪費請求。
  const quotas = useApi<{ quotas: Array<{ feature: string; label: string; enabled: boolean; proOnly: boolean; limit: number; used: number; remaining: number; unlimited: boolean; novaCost: number }>; isPro: boolean; isAdmin?: boolean; planLimits?: Array<{ feature: string; label: string; enabled: boolean; proOnly: boolean; freeDailyLimit: number; proDailyLimit: number }> }>(accountMenuOpen ? "/quotas" : null);
  // 額度列：只顯示有每日上限或不限量的啟用項目，用量最高的排前面，最多 5 項。
  const quotaRows = (quotas.data?.quotas ?? [])
    .filter((q) => q.enabled && (q.unlimited || q.limit > 0))
    .map((q) => ({ ...q, pct: q.unlimited ? 0 : q.limit > 0 ? Math.min(100, Math.round((q.used / q.limit) * 100)) : 0 }))
    .sort((a, b) => b.pct - a.pct || a.label.localeCompare(b.label, "zh-TW"));
  // 管理員預覽：管理員帳號本身不受限制，自己的額度永遠是「不限量」；改顯示 DB 裡設定的學生方案額度。
  const planLimitRows = (quotas.data?.planLimits ?? [])
    .filter((p) => p.enabled)
    .map((p) => ({ ...p, text: formatPlanLimits(p.freeDailyLimit, p.proDailyLimit, p.proOnly) }))
    .sort((a, b) => a.label.localeCompare(b.label, "zh-TW"));
  const showAdminPlanLimits = Boolean(quotas.data?.isAdmin && planLimitRows.length > 0);
  const proClaims = useApi<{ claims: Array<{ id: string; title: string; days: number; reason: string; status: string; grantedAt: string; claimedAt: string | null }> }>("/pro/claims/pending");
  const presence = useApi<{ online: number; asOf: string }>("/pk/presence/summary");
  const proDays = account.data?.membership?.expiresAt ? Math.max(0, Math.ceil((new Date(account.data.membership.expiresAt).getTime() - now) / 86400000)) : null;

  useEffect(() => {
    const timer = window.setInterval(() => setNow(Date.now()), 60000);
    return () => window.clearInterval(timer);
  }, []);
  useEffect(() => {
    const timer = window.setInterval(() => setRotatingFeatureIndex((value) => (value + 1) % ROTATING_NEW_FEATURES.length), 300000);
    return () => window.clearInterval(timer);
  }, []);

  useEffect(() => {
    const timer = window.setInterval(() => { if (document.visibilityState === "visible") void presence.reload(); }, 120_000);
    return () => window.clearInterval(timer);
  }, [presence.reload]);

  useEffect(() => {
    let registration: ServiceWorkerRegistration | undefined;
    if ("serviceWorker" in navigator) {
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
    }
    const syncOfflineQueue = () => {
      registration?.active?.postMessage({ type: "STUDYNOVA_SYNC_NOW" });
      navigator.serviceWorker.controller?.postMessage({ type: "STUDYNOVA_SYNC_NOW" });
    };
    window.addEventListener("online", syncOfflineQueue);
    const standalone = window.matchMedia("(display-mode: standalone)").matches || Boolean((navigator as Navigator & { standalone?: boolean }).standalone);
    const newAccountPending = sessionStorage.getItem("sn-new-account-notification-pending") === "1";
    const guideTimer = !newAccountPending && !standalone && !localStorage.getItem("sn-install-guide-seen") ? window.setTimeout(() => setInstallGuideOpen(true), 0) : undefined;
    const notificationTimer = newAccountPending ? window.setTimeout(() => {
      sessionStorage.removeItem("sn-new-account-notification-pending");
      if ("Notification" in window && Notification.permission !== "granted") setNotificationPromptStage(0);
    }, 240) : undefined;
    const onInstall = (event: Event) => { event.preventDefault(); setInstallPrompt(event as InstallPromptEvent); };
    window.addEventListener("beforeinstallprompt", onInstall);
    return () => { if (guideTimer) window.clearTimeout(guideTimer); if (notificationTimer) window.clearTimeout(notificationTimer); window.removeEventListener("beforeinstallprompt", onInstall); window.removeEventListener("online", syncOfflineQueue); };
  }, []);

  useEffect(() => {
    if (typeof window === "undefined" || installGuideOpen) return;
    const key = `sn-feature-guide-seen:${featureKey}`;
    if (!FEATURE_STEPS[featureKey] || localStorage.getItem(key)) return;
    const timer = window.setTimeout(() => setUsageGuideOpen(true), 120);
    return () => window.clearTimeout(timer);
  }, [featureKey, installGuideOpen]);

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



  const touchNovi = useCallback(() => {
    setNoviMinimized(false);
    setNoviOpen(true);
  }, []);

  useEffect(() => {
    const timer = window.setTimeout(() => {
      setNoviOpen(false);
      setNoviMinimized(true);
    }, 90_000);
    return () => window.clearTimeout(timer);
  }, [noviOpen, quickChatReply, advice]);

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
      timer = setTimeout(sync, 60_000);
    };
    timer = setTimeout(sync, 60_000);
    return () => clearTimeout(timer);
  }, []);

  useEffect(() => {
    if (typeof window === "undefined") return;
    const storageKey = "studynova:pk-presence-session";
    const sessionKey = sessionStorage.getItem(storageKey) ?? (window.crypto?.randomUUID?.() ?? `${Date.now()}-${Math.random().toString(36).slice(2)}`);
    sessionStorage.setItem(storageKey, sessionKey);
    let timer: ReturnType<typeof setTimeout>;
    let lastHeartbeatAt = 0;
    const heartbeat = () => {
      const now = Date.now();
      if (now - lastHeartbeatAt < 10_000) return;
      lastHeartbeatAt = now;
      const visible = document.visibilityState === "visible";
      void apiPost("/pk/presence/heartbeat", { sessionKey, state: visible ? "online" : "recently_active", metadata: { route: pathname, visibility: document.visibilityState } }).catch(() => {});
      timer = setTimeout(heartbeat, 120_000);
    };
    const onVisibility = () => heartbeat();
    heartbeat();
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

  const askQuick = useCallback(
    async (kind: "weak_focus") => {
      setAdviceLoading(true);
      setNoviState("thinking");
      try {
        const res = await apiPost<{ text: string }>("/ai/quick", { kind });
        setAdvice(res.text);
        setNoviState("happy");
      } catch (err) {
        setNoviState("error");
        toast.push("error", err instanceof Error ? err.message : "Novi 暫時無法回應");
      } finally {
        setAdviceLoading(false);
      }
    },
    [toast],
  );

  const sendQuickChat = useCallback(async () => {
    const content = quickChatInput.trim();
    if (!content || quickChatSending) return;
    setQuickChatSending(true);
    setNoviState("thinking");
    setQuickChatInput("");
    try {
      let conversationId = quickChatId;
      if (!conversationId) {
        const created = await apiPost<{ conversation: { id: string } }>("/ai/conversations", { mode: quickChatMode, allowContext: ["settings", "grades", "wrong", "plan"] });
        conversationId = created.conversation.id;
        setQuickChatId(conversationId);
      }
      const result = await apiPost<{ message: { content: string } }>(`/ai/conversations/${conversationId}/messages`, { content });
      setQuickChatReply(result.message.content);
      setNoviState("happy");
    } catch (err) {
      setNoviState("error");
      toast.push("error", errorMessage(err));
    } finally {
      setQuickChatSending(false);
    }
  }, [quickChatInput, quickChatSending, quickChatId, quickChatMode, toast]);

  const changeQuickMode = useCallback(async (mode: string) => {
    setQuickChatMode(mode);
    const selected = NOVI_MODES.find((item) => item.key === mode);
    if (selected) setQuickChatReply(`已切換至「${selected.label}」：${selected.description}`);
    if (quickChatId) await apiPatch(`/ai/conversations/${quickChatId}`, { mode });
  }, [quickChatId]);

  const logout = useCallback(async () => {
    setAccountMenuOpen(false);
    await apiPost("/auth/logout");
    router.replace("/login");
    router.refresh();
  }, [router]);

  const openPkRooms = useCallback(async () => {
    setAccountMenuOpen(false);
    setPkRoomOpen(true);
    setPkRoomLoading(true);
    try {
      const result = await apiGet<{ rooms: MyExamPkRoom[] }>("/exam-pk/rooms/mine", { fresh: true });
      setMyPkRooms(result.rooms);
    } catch (error) {
      toast.push("error", errorMessage(error));
    } finally {
      setPkRoomLoading(false);
    }
  }, [toast]);
  const joinPkRoomByCode = useCallback(async () => {
    const code = pkRoomCode.trim();
    if (!/^\d{6}$/.test(code)) {
      toast.push("error", "請輸入 6 位數房號");
      return;
    }
    setPkRoomJoining(true);
    try {
      const result = await apiPost<{ roomId: string; activityId: string }>(`/exam-pk/room-codes/${code}/join`, {});
      setPkRoomCode("");
      setPkRoomOpen(false);
      router.push(`/exam-prep/${result.activityId}/pk?roomId=${result.roomId}`);
    } catch (error) {
      toast.push("error", errorMessage(error));
    } finally {
      setPkRoomJoining(false);
    }
  }, [pkRoomCode, router, toast]);
  const openMyPkRoom = useCallback((room: MyExamPkRoom) => {
    setPkRoomOpen(false);
    router.push(`/exam-prep/${room.activityId}/pk?roomId=${room.id}`);
  }, [router]);
  const deleteMyPkRoom = useCallback(async (room: MyExamPkRoom) => {
    if (room.hostUserId !== user.userId || !window.confirm(`確定要刪除房間「${room.roomCode}」嗎？`)) return;
    try {
      await apiDelete(`/exam-pk/rooms/${room.id}`);
      toast.push("success", "PK 房已刪除");
      await openPkRooms();
    } catch (error) {
      toast.push("error", errorMessage(error));
    }
  }, [openPkRooms, toast, user.userId]);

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
  const nova = summary.data?.nova ?? 0;
  const level = summary.data?.novi?.level ?? 1;
  const featureNotices = Array.from(new Map((summary.data?.announcements ?? []).filter((item) => item.pinned && (item.targetFeature === "all" || item.targetFeature === featureKey)).map((item) => [`${item.title}|${item.body}`, item])).values()).slice(0, 3);

  const kindLabel = useMemo(
    () => ({ material: "教材", note: "筆記", quiz: "測驗", question: "題目", activity: "活動" }) as Record<string, string>,
    [],
  );

  return (
    <div className="min-h-dvh lg:flex">
      {usageRules?.required && usageRules.document && <div className="fixed inset-0 z-[120] flex items-center justify-center bg-[#060915]/95 p-3 backdrop-blur-md sm:p-5"><div className="flex max-h-[calc(100dvh-1.5rem)] w-full max-w-2xl flex-col overflow-hidden rounded-3xl border border-[#37d3ff]/30 bg-[#0b1226] shadow-[0_0_60px_rgba(55,211,255,.18)] sm:max-h-[calc(100dvh-2.5rem)]"><div className="shrink-0 border-b border-white/10 p-5 pb-4"><p className="text-xs tracking-widest text-[#37d3ff]">StudyNova 使用規章 · v{usageRules.document.version}</p><h2 className="mt-2 text-xl font-bold sm:text-2xl">{usageRules.document.title}</h2><p className="mt-1 text-xs leading-5 text-muted">請在上方內容區滑動閱讀至最底部，閱讀完成後即可勾選同意。</p></div><div ref={usageRulesRef} onScroll={markUsageRulesRead} tabIndex={0} className="min-h-[220px] flex-1 touch-pan-y overflow-y-auto overscroll-contain whitespace-pre-wrap px-5 py-4 text-sm leading-8 text-slate-200 outline-none sm:px-7 sm:text-base">{usageRules.document.body}</div><div className="shrink-0 border-t border-white/10 bg-[#0b1226] p-5 pt-4"><label className="flex cursor-pointer items-start gap-3 text-sm leading-6"><input type="checkbox" disabled={!usageRulesRead} checked={usageRulesAccepted} onChange={(event) => setUsageRulesAccepted(event.target.checked)} className="mt-1 h-4 w-4 shrink-0 accent-[#7c5cff]" /><span>{usageRulesRead ? "我已完整閱讀並同意遵守 StudyNova 使用規章" : "請先將上方規章滑動閱讀到底部"}</span></label><Button full className="mt-4" disabled={!usageRulesRead || !usageRulesAccepted} onClick={async () => { await apiPost("/auth/usage-rules/consent", { version: usageRules.document?.version, readComplete: usageRulesRead, accepted: usageRulesAccepted }); setUsageRules({ ...usageRules, required: false }); window.location.reload(); }}>開始使用 StudyNova</Button></div></div></div>}
      {maintenance?.enabled && <MaintenanceNotice state={maintenance} />}
      {/* Desktop sidebar */}
      <aside className="print:hidden sticky top-0 hidden h-dvh w-64 shrink-0 flex-col gap-1 border-r border-[var(--line)] bg-black/20 px-3 py-4 lg:flex">
        <Link href="/dashboard" className="focus-ring mb-4 rounded-xl px-2 py-1">
          <Wordmark size={42} />
        </Link>
        <nav className="flex-1 space-y-1 overflow-y-auto scroll-thin">
          {([...SIDE_NAV, ...(examPrep.data?.activities.some((activity) => activity.effectiveStatus === "open") ? [{ href: "/exam-prep", label: "段考衝刺中心", icon: "weekly" as SymbolName }] : []), ...(examVocabulary.data?.enabled ? [{ href: "/exam-vocabulary", label: "段考總單字", icon: "study" as SymbolName }] : [])]).map((item) => {
            const active = pathname === item.href || pathname.startsWith(`${item.href}/`);
            const isPk = item.href === "/pk";
            const isExamPrep = item.href === "/exam-prep";
            const isExamVocabulary = item.href === "/exam-vocabulary";
            return (
              <Link
                key={item.href}
                href={item.href}
                className={`focus-ring flex items-center gap-3 rounded-xl px-3 py-2.5 text-sm transition ${isPk ? "pk-side-nav" : ""} ${
                  active ? "bg-gradient-to-r from-[#7c5cff]/30 to-[#37d3ff]/10 text-[var(--text)] shadow-inner" : "text-muted hover:bg-white/5 hover:text-[var(--text)]"
                }`}
              >
                {isPk ? <img src="/brand/pk-icon-beta.webp" alt="PK" className="pk-side-icon" /> : isExamPrep ? <img src="/brand/exam-prep-icon.png" alt="段考衝刺中心" className="h-10 w-10 rounded-2xl object-contain shadow-[0_0_20px_rgba(55,211,255,.48)]" /> : isExamVocabulary ? <img src="/brand/exam-vocabulary-icon.png" alt="段考總單字" className="h-11 w-11 rounded-2xl object-contain shadow-[0_0_20px_rgba(55,211,255,.48)]" /> : <SymbolIcon name={item.icon} size={19} active={active} />}
                {isExamPrep || isExamVocabulary ? null : <span className="truncate">{item.label}</span>}
                {isPk && <span className="pk-beta-badge">BETA</span>}
              </Link>
            );
          })}
          {(user.role === "admin" || user.role === "owner") && (
            <Link href="/admin" className="focus-ring mt-2 flex items-center gap-3 rounded-xl border border-[#ffc857]/30 px-3 py-2.5 text-sm text-[#ffd98a] hover:bg-[#ffc857]/10">
              <SymbolIcon name="admin" size={19} /> <span>管理後台</span>
            </Link>
          )}
          {user.isTester && (
            <Link href="/tester" className="focus-ring tester-side-nav mt-2 flex items-center gap-3 rounded-xl border px-3 py-2.5 text-sm">
              <span aria-hidden="true">✦</span><span>測試員控制台</span><span className="tester-beta-badge">BETA</span>
            </Link>
          )}
        </nav>
        <div className="glass-soft p-3 text-xs">
          <p className={`truncate font-medium ${user.isPro ? "pro-name" : ""} ${user.isTester ? "tester-name" : ""}`}>{user.displayName}</p>
          <p className="truncate text-muted">{user.novaId}</p>
          <div className="mt-2 flex items-center gap-1.5">
            {user.isPro && <Badge tone="gold">Nova Pro</Badge>}
            <Badge tone="cyan">Lv.{level}</Badge>
          </div>
          <button onClick={logout} className="focus-ring mt-3 w-full rounded-lg border border-[var(--line)] py-1.5 text-muted hover:text-[var(--text)]">
            登出
          </button>
          <p className="mt-3 text-[10px] tracking-wide text-muted">StudyNova v{APP_VERSION}</p>
        </div>
      </aside>

      <div className="min-w-0 flex-1">
        {/* Header */}
        <header className="print:hidden sticky top-0 z-40 border-b border-[var(--line)] bg-[color:var(--bg)]/85 backdrop-blur-xl">
          <div className="mx-auto flex max-w-6xl items-center gap-1.5 px-2 py-2.5 min-[480px]:gap-2 min-[480px]:px-3 sm:px-5">
            <Link href="/dashboard" className="focus-ring flex min-w-0 items-center gap-2 lg:hidden">
              <LogoMark size={62} />
              <span className="online-presence-badge" title="目前正在 StudyNova 一起學習的人數"><span className="online-presence-dot" />{presence.data?.online ?? "—"}<span className="max-[479px]:hidden"> 人在線</span></span>
            </Link>
            <div className="flex-1" />
            <button onClick={() => setSearchOpen(true)} aria-label="搜尋" className="focus-ring rounded-xl border border-[var(--line)] px-2.5 py-2 text-sm hover:bg-white/5">
              <SymbolIcon name="search" size={18} />
            </button>
            <Link href="/features" aria-label="開啟功能總覽" className="focus-ring rounded-xl border border-[#37d3ff]/30 px-2.5 py-2 text-xs text-[#b9f2ff] hover:bg-[#37d3ff]/10 max-[359px]:hidden">
              功能總覽
            </Link>
            <Link href="/profile?tab=nova" className="focus-ring hidden items-center gap-1 rounded-xl border border-[#ffc857]/30 px-2.5 py-2 text-xs text-[#ffd98a] sm:flex">
              <SymbolIcon name="nova" size={15} /> {nova}
            </Link>
            <button onClick={() => setNotifOpen(true)} aria-label="通知" className="focus-ring relative rounded-xl border border-[var(--line)] px-2.5 py-2 text-sm hover:bg-white/5">
              <SymbolIcon name="bell" size={18} />
              {unread > 0 && <span className="absolute -right-1 -top-1 rounded-full bg-rose-500 px-1.5 text-[10px] font-bold text-white">{unread > 9 ? "9+" : unread}</span>}
            </button>
            <div className="relative">
              <button
                type="button"
                onClick={() => setAccountMenuOpen((open) => !open)}
                aria-label="開啟帳號選單"
                aria-expanded={accountMenuOpen}
                aria-haspopup="menu"
                className={`focus-ring flex items-center gap-2 rounded-xl border px-2 py-1.5 text-left text-xs transition hover:bg-white/5 ${user.isPro ? "pro-frame" : "border-[var(--line)]"}`}
              >
                <span className={`grid h-6 w-6 place-items-center rounded-full border text-[11px] font-bold text-white shadow-sm ${user.isTester ? "tester-avatar" : user.isPro ? "border-amber-200/80 bg-gradient-to-br from-[#ffc857] to-[#ff9f43] text-black" : "border-cyan-200/40 bg-gradient-to-br from-[#7c5cff] to-[#20c5e8]"}`}>
                  {user.displayName.slice(0, 1)}
                </span>
                <span className={`hidden max-w-[90px] truncate sm:inline ${user.isPro ? "pro-name font-semibold" : ""} ${user.isTester ? "tester-name" : ""}`}>{user.displayName}</span>
                <span className="text-[10px] text-muted" aria-hidden="true">⌄</span>
              </button>
              {accountMenuOpen && (
                <div role="menu" aria-label="帳號選單" className="glass anim-pop absolute right-0 top-[calc(100%+0.5rem)] z-50 max-h-[calc(100dvh-4.5rem)] w-56 max-w-[calc(100vw-1rem)] scroll-thin overflow-y-auto rounded-2xl border border-[var(--line)] bg-[var(--surface-solid)] p-1.5 shadow-[0_18px_45px_rgba(0,0,0,0.35)] sm:w-64">
                  <div className="px-3 py-2.5">
                    <p className={`truncate text-sm font-semibold ${user.isPro ? "pro-name" : ""} ${user.isTester ? "tester-name" : ""}`}>{user.displayName}</p>
                    {user.isTester && <p className="mt-1 text-[11px] tester-name">✦ 測試員</p>}
                    <p className="mt-0.5 truncate text-[11px] text-muted">{user.novaId}</p>
                  </div>
                  <div className="border-t border-[var(--line)] pt-1.5">
                    <Link
                      href="/profile"
                      role="menuitem"
                      onClick={() => setAccountMenuOpen(false)}
                      className="focus-ring flex w-full items-center justify-between rounded-xl px-3 py-2.5 text-sm text-muted transition hover:bg-white/5 hover:text-[var(--text)]"
                    >
                      <span>個人設定</span><span aria-hidden="true">→</span>
                    </Link>
                    <button
                      type="button"
                      role="menuitem"
                      onClick={() => { setAccountMenuOpen(false); setRedeemOpen(true); }}
                      className="focus-ring flex w-full items-center justify-between rounded-xl px-3 py-2.5 text-left text-sm text-[#d9d0ff] transition hover:bg-[#7c5cff]/10"
                    >
                      <span className="flex items-center gap-2"><span aria-hidden="true">✦</span>輸入兌換碼</span><span aria-hidden="true">→</span>
                    </button>
                    <Link
                      href="/challenge"
                      role="menuitem"
                      onClick={() => setAccountMenuOpen(false)}
                      className="focus-ring flex w-full items-center justify-between rounded-xl px-3 py-2.5 text-sm text-muted transition hover:bg-white/5 hover:text-[var(--text)]"
                    >
                      <span>加好友</span><span aria-hidden="true">→</span>
                    </Link>
                    <Link
                      href="/study?tab=my-vocabulary"
                      role="menuitem"
                      onClick={() => setAccountMenuOpen(false)}
                      className="focus-ring flex w-full items-center justify-between rounded-xl px-3 py-2.5 text-sm text-muted transition hover:bg-white/5 hover:text-[var(--text)]"
                    >
                      <span>我的單字</span><span aria-hidden="true">→</span>
                    </Link>
                    {user.isPro && <div className="px-3 py-2 text-xs text-[#ffd98a]">PRO 剩餘 {proDays === null ? "∞" : `${proDays} 天`}</div>}
                    <button
                      type="button"
                      role="menuitem"
                      onClick={() => void openPkRooms()}
                      className="focus-ring flex w-full items-center justify-between rounded-xl px-3 py-2.5 text-left text-sm text-cyan-100 transition hover:bg-cyan-400/10"
                    >
                      <span>加入 PK 房／我的房間</span><span aria-hidden="true">→</span>
                    </button>

                    <Link href="/export?dataset=vocabulary" role="menuitem" onClick={() => setAccountMenuOpen(false)} className="focus-ring flex w-full items-center justify-between rounded-xl px-3 py-2.5 text-left text-sm text-muted transition hover:bg-white/5 hover:text-[var(--text)]"><span>我的單字匯出（選格式）</span><span aria-hidden="true">↓</span></Link>
                    {showAdminPlanLimits && (
                      <>
                        <div className="my-1.5 border-t border-[var(--line)]" />
                        <div className="px-3 py-2">
                          <div className="flex items-center justify-between gap-2">
                            <p className="text-xs font-semibold">方案額度 · {quotas.data?.isPro ? "Nova Pro" : "免費方案"}</p>
                            <Link href="/admin/features" role="menuitem" onClick={() => setAccountMenuOpen(false)} className="shrink-0 text-[11px] text-[#8be9fd] underline">用量限制</Link>
                          </div>
                          <p className="mt-1 text-[11px] text-muted">管理員帳號本身不限量，以下是學生的方案額度</p>
                          {planLimitRows.slice(0, 5).map((p) => (
                            <div key={p.feature} className="mt-2.5">
                              <div className="flex items-center justify-between gap-2 text-[11px]">
                                <span className="min-w-0 truncate text-muted">{p.label}{p.proOnly ? " · Pro" : ""}</span>
                                <span className="shrink-0 tabular-nums">{p.text}</span>
                              </div>
                            </div>
                          ))}
                          {planLimitRows.length > 5 && <p className="mt-2 text-[10px] text-muted">共 {planLimitRows.length} 項額度，其餘請到用量限制調整</p>}
                        </div>
                      </>
                    )}
                    {!showAdminPlanLimits && quotaRows.length > 0 && (
                      <>
                        <div className="my-1.5 border-t border-[var(--line)]" />
                        <div className="px-3 py-2">
                          <div className="flex items-center justify-between gap-2">
                            <p className="text-xs font-semibold">方案額度 · {quotas.data?.isPro ? "Nova Pro" : "免費方案"}</p>
                            <Link href="/profile" role="menuitem" onClick={() => setAccountMenuOpen(false)} className="shrink-0 text-[11px] text-[#8be9fd] underline">查看全部</Link>
                          </div>
                          {quotaRows.slice(0, 5).map((q) => (
                            <div key={q.feature} className="mt-2.5">
                              <div className="flex items-center justify-between gap-2 text-[11px]">
                                <span className="min-w-0 truncate text-muted">{q.label}{q.proOnly ? " · Pro" : ""}</span>
                                <span className="shrink-0 tabular-nums">{q.unlimited ? "不限量" : `${q.used}/${q.limit} · ${q.pct}%`}</span>
                              </div>
                              {!q.unlimited && (
                                <div className="mt-1 h-1.5 overflow-hidden rounded-full bg-white/10">
                                  <div className={`h-full rounded-full ${q.pct >= 90 ? "bg-rose-400" : q.pct >= 70 ? "bg-amber-300" : "bg-gradient-to-r from-[#37d3ff] to-[#7c5cff]"}`} style={{ width: `${q.pct}%` }} />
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
                      className="focus-ring flex w-full items-center justify-between rounded-xl px-3 py-2.5 text-left text-sm text-rose-200 transition hover:bg-rose-500/10"
                    >
                      <span>登出</span><span aria-hidden="true">↗</span>
                    </button>
                  </div>
                </div>
              )}
            </div>
          </div>
        </header>

        <FestivalBanner />
        <GiftRain />

        <main className="app-main mx-auto min-w-0 max-w-6xl overflow-x-clip px-3 py-4 sm:px-5 sm:py-6 print:p-0 print:m-0 print:max-w-none">
          {featureNotices.length > 0 && <section aria-label="功能公告" className="print:hidden mb-3 space-y-2">{featureNotices.map((notice) => <div key={notice.id} className="rounded-2xl border-2 border-[#ffc857]/70 bg-gradient-to-r from-[#ffc857]/20 via-[#7c5cff]/10 to-[#37d3ff]/10 p-4 shadow-[0_0_24px_rgba(255,200,87,0.12)]"><div className="flex items-start gap-3"><span className="mt-0.5 text-lg text-[#ffd98a]" aria-hidden="true">⚠</span><div className="min-w-0 flex-1"><p className="text-sm font-black text-[#ffe7ad]">{notice.title}</p>{notice.image ? <img src={notice.image} alt="英文雜誌閱讀器主視覺" className="mt-3 max-h-72 w-full rounded-2xl border border-cyan-200/30 object-cover object-top shadow-[0_0_28px_rgba(55,211,255,.22)]" /> : null}<p className="mt-1 whitespace-pre-wrap text-xs font-semibold leading-5 text-[var(--text)]">{notice.body}</p>{notice.link ? <Link href={notice.link} className="mt-2 inline-block text-xs font-bold text-[#7dd3fc] underline">查看詳細說明 →</Link> : null}</div></div></div>)}</section>}
          {FEATURE_GUIDANCE[featureKey] && <div className="print:hidden mb-4 rounded-xl border border-[#37d3ff]/35 bg-[#37d3ff]/8 px-3 py-2.5 text-xs leading-5"><span className="font-black text-[#7dd3fc]">{FEATURE_GUIDANCE[featureKey].title}：</span><span className="text-muted"> {FEATURE_GUIDANCE[featureKey].text}</span></div>}
          {children}
          <footer aria-label="網站資訊" className="print:hidden mt-8 flex flex-wrap items-center justify-center gap-3 border-t border-[var(--line)] pt-4 text-[11px] text-muted">
            <Link href="/faq" className="underline">常見問題</Link>
            <Link href="/support" className="underline">回報問題</Link>
            <Link href="/privacy" className="underline">隱私條款</Link>
            <Link href="/terms" className="underline">使用條款</Link>
            <span>StudyNova AI</span>
          </footer>
        </main>
      </div>

      {/* Mobile bottom nav */}
      <nav aria-label="手機主要導覽" className="print:hidden bottom-nav fixed inset-x-0 bottom-0 z-50 border-t border-[var(--line)] bg-[color:var(--bg)]/95 backdrop-blur-xl lg:hidden">
        <ul className="mx-auto flex max-w-lg items-stretch justify-start gap-0.5 overflow-x-auto overscroll-contain px-1.5 py-1.5 touch-pan-x sm:px-2">
          {([...NAV, ROTATING_NEW_FEATURES[rotatingFeatureIndex], ...(examPrep.data?.activities.some((activity) => activity.effectiveStatus === "open") ? [{ href: "/exam-prep", label: "段考衝刺中心", icon: "weekly" as SymbolName, special: true, closeAt: examPrep.data.activities.find((activity) => activity.effectiveStatus === "open")?.closeAt }] : []), ...(examVocabulary.data?.enabled ? [{ href: "/exam-vocabulary", label: "段考總單字", icon: "study" as SymbolName }] : [])]).map((item) => {
            const active = pathname === item.href || pathname.startsWith(`${item.href}/`);
            const isPk = item.href === "/pk";
            const isEnglishReader = item.href === "/english-reader";
            const isExamPrep = item.href === "/exam-prep";
            const isExamVocabulary = item.href === "/exam-vocabulary";
            const closingSoon = Boolean(item.special && item.closeAt && new Date(item.closeAt).getTime() - now < 3 * 24 * 60 * 60 * 1000);
            return (
              <li key={item.href} className="min-w-[68px] shrink-0 flex-1">
                <Link
                  href={item.href}
                  aria-label={item.label}
                  className={`mobile-nav-item focus-ring relative flex min-h-[52px] flex-col items-center justify-center gap-1 rounded-xl px-0.5 py-1 text-[10px] font-medium leading-none sm:px-1 sm:text-[11px] ${active ? "bg-white/10 text-[#37d3ff]" : "text-muted"} ${isEnglishReader ? "english-reader-nav-item" : isPk ? "pk-nav-item" : item.special ? "exam-nav-item" : isExamVocabulary ? "vocabulary-nav-item" : ""} ${active && isEnglishReader ? "english-reader-nav-item-active" : ""} ${active && isPk ? "pk-nav-item-active" : ""} ${active && item.special && !isPk ? "exam-nav-item-active" : ""} ${active && isExamVocabulary ? "vocabulary-nav-item-active" : ""}`}
                >
                  {isExamVocabulary && <span className="vocabulary-nav-sparkle" aria-hidden="true">✦</span>}
                  {isEnglishReader ? <img src="/brand/english-reader-feature.png" alt="英文雜誌閱讀器" className="english-reader-nav-image" /> : isPk ? <img src="/brand/pk-icon-beta.webp" alt="PK" className="pk-nav-image" /> : isExamPrep ? <img src="/brand/exam-prep-icon.png" alt="段考衝刺中心" className="h-11 w-11 rounded-2xl object-contain shadow-[0_0_20px_rgba(55,211,255,.52)]" /> : isExamVocabulary ? <img src="/brand/exam-vocabulary-icon.png" alt="段考總單字" className="h-11 w-11 rounded-2xl object-contain shadow-[0_0_20px_rgba(55,211,255,.52)]" /> : <span className={item.special ? "exam-nav-icon" : ""}><SymbolIcon name={item.icon} size={18} active={active} className="shrink-0 sm:h-5 sm:w-5" /></span>}
                  {isExamPrep || isExamVocabulary ? null : <span className="max-w-full truncate">{item.label}</span>}{(item.featured && !isEnglishReader) && <span className="absolute right-1 top-0 rounded-full bg-rose-400 px-1 text-[8px] font-black text-slate-950">NEW</span>}{isExamVocabulary && <span className="vocabulary-nav-hint">新內容</span>}
                  {isEnglishReader && <span className="english-reader-nav-badge">PRO・朗讀</span>}
                  {isPk && <span className="pk-beta-badge pk-beta-mobile">BETA</span>}
                  {closingSoon && !isExamPrep && <span className="exam-nav-countdown">即將結束</span>}
                </Link>
              </li>
            );
          })}
        </ul>
      </nav>

      {/* Novi dock */}
      <div className="print:hidden novi-dock fixed right-3 z-[60] flex max-w-[calc(100vw-1.5rem)] flex-col items-end gap-2 sm:right-5">
        {noviOpen && (
          <div className="glass novi-mobile-panel anim-pop w-[min(92vw,340px)] p-3">
            <div className="flex items-start gap-2">
              <NoviAvatar size={54} state={noviState} level={level} />
              <div className="min-w-0 flex-1">
                <p className="text-sm font-semibold">Novi 小助理</p>
                <p className="text-[11px] text-muted">Lv.{level}・你的專屬 AI 學習夥伴</p>
                <p className="mt-1 text-[11px] text-[#7dd3fc]">{pagePrompt}</p>
              </div>
              <button onClick={() => setNoviOpen(false)} aria-label="收起 Novi" className="focus-ring rounded-lg px-1.5 text-muted hover:bg-white/10">
                ✕
              </button>
            </div>
            <div className="mt-3 rounded-xl border border-[#37d3ff]/20 bg-[#37d3ff]/5 p-2.5">
              <div className="flex items-center gap-2">
                <label htmlFor="novi-quick-mode" className="shrink-0 text-[10px] font-semibold text-[#7dd3fc]">對話模式</label>
                <select id="novi-quick-mode" value={quickChatMode} onChange={(event) => void changeQuickMode(event.target.value)} className="min-w-0 flex-1 rounded-lg border border-[var(--line)] bg-black/25 px-2 py-1.5 text-xs text-[var(--text)]">
                  {NOVI_MODES.map((mode) => <option key={mode.key} value={mode.key}>{mode.label}</option>)}
                </select>
              </div>
              <p className="mt-1.5 text-[10px] leading-4 text-muted">{NOVI_MODES.find((mode) => mode.key === quickChatMode)?.description}</p>
              {quickChatReply && <div className="mt-2 max-h-24 overflow-y-auto rounded-lg bg-black/25 p-2 text-xs leading-relaxed">{quickChatReply}</div>}
              <div className="mt-2 flex gap-1.5">
                <Input value={quickChatInput} onChange={(event) => setQuickChatInput(event.target.value)} onFocus={touchNovi} onKeyDown={(event) => { if (event.key === "Enter" && !event.shiftKey) { event.preventDefault(); void sendQuickChat(); } }} placeholder="直接問 Novi…" disabled={quickChatSending} className="min-w-0" />
                <Button size="sm" onClick={() => void sendQuickChat()} loading={quickChatSending} disabled={!quickChatInput.trim()}>送出</Button>
              </div>
            </div>
            <div className="mt-2 max-h-40 overflow-y-auto scroll-thin rounded-xl bg-black/25 p-2.5 text-xs leading-relaxed">
              {adviceLoading ? <Skeleton lines={2} /> : advice || pagePrompt || "請輸入問題，我會提供學習解析。"}
            </div>
            <div role="menu" aria-label="Novi 快速功能" className="mt-2 grid grid-cols-2 gap-1.5">
              <Button size="sm" variant="ghost" onClick={() => askQuick("weak_focus")}>
                弱點分析
              </Button>
              <Button size="sm" variant="ghost" onClick={() => router.push("/ai")}>
                問 AI
              </Button>
              <Button size="sm" variant="ghost" onClick={() => router.push("/study?tab=wrong")}>
                最近錯題{summary.data?.dueWrong ? `（${summary.data.dueWrong}）` : ""}
              </Button>
            </div>

          </div>
        )}
        <div className="flex items-center gap-1.5">
          {noviMinimized ? (
            <button onClick={() => setNoviMinimized(false)} className="focus-ring glass rounded-full px-3 py-2 text-xs" aria-label="展開 Novi">
              ✦
            </button>
          ) : (
            <>
              <button
                onClick={() => setNoviMinimized(true)}
                className="focus-ring glass rounded-full px-2 py-1 text-[10px] text-muted"
                aria-label="縮小 Novi"
                title="縮小"
              >
                －
              </button>
              <button onClick={() => { touchNovi(); setQuickChatReply((current) => current || "嗨！點下面的輸入框就能直接和我聊天。你不一定要完美，我們先完成下一步。\n\n我會固定在右下角，方便你隨時找到我。 "); }} className="focus-ring rounded-full" aria-label="開啟 Novi 小助理">
                <NoviAvatar size={58} state={noviOpen ? "happy" : "idle"} level={level} />
              </button>
            </>
          )}
        </div>
      </div>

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
          <div className="rounded-2xl border border-[#7c5cff]/25 bg-[#7c5cff]/10 p-3.5">
            <p className="text-sm font-medium text-[#e9e3ff]">解鎖你的專屬獎勵</p>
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

      <Modal open={pkRoomOpen} onClose={() => { if (!pkRoomJoining) { setPkRoomOpen(false); setPkRoomCode(""); } }} title="段考 PK 房">
        <div className="space-y-4">
          <div className="rounded-2xl border border-cyan-300/25 bg-cyan-300/[.07] p-4">
            <p className="text-sm font-semibold text-cyan-100">加入同學的房間</p>
            <p className="mt-1 text-xs leading-5 text-muted">輸入六位數房號；加入後會直接進入該房的等待室。</p>
            <div className="mt-3 flex gap-2">
              <Input inputMode="numeric" maxLength={6} value={pkRoomCode} onChange={(event) => setPkRoomCode(event.target.value.replace(/\D/g, "").slice(0, 6))} placeholder="例如 482193" />
              <Button loading={pkRoomJoining} disabled={pkRoomCode.length !== 6} onClick={() => void joinPkRoomByCode()}>加入</Button>
            </div>
          </div>
          <div>
            <div className="flex items-center justify-between"><p className="text-sm font-semibold">我的房間</p><Button size="sm" variant="ghost" onClick={() => void openPkRooms()} loading={pkRoomLoading}>重新整理</Button></div>
            {pkRoomLoading && <Skeleton lines={3} />}
            {!pkRoomLoading && myPkRooms.length === 0 && <p className="mt-3 rounded-xl border border-[var(--line)] p-4 text-center text-xs text-muted">目前沒有已建立或已加入的段考 PK 房。</p>}
            <div className="mt-2 max-h-64 space-y-2 overflow-y-auto">{myPkRooms.map((room) => <div key={room.id} className="rounded-xl border border-[var(--line)] bg-white/[.03] p-3 transition hover:border-cyan-300/50 hover:bg-cyan-300/[.06]"><div className="flex items-start justify-between gap-3"><div className="min-w-0"><p className="truncate text-sm font-semibold">{room.activityName}・{room.subject}</p><p className="mt-1 text-xs text-muted">房號 {room.roomCode}・{room.hostUserId === user.userId ? "我建立" : "我已加入"}</p></div><Badge tone={room.status === "RUNNING" ? "green" : room.status === "WAITING" ? "gold" : "muted"}>{room.status === "RUNNING" ? "進行中" : room.status === "WAITING" ? "等待中" : "已結束"}</Badge></div><div className="mt-3 flex flex-wrap gap-2"><Button size="sm" variant="outline" onClick={() => openMyPkRoom(room)}>查看房間</Button>{room.hostUserId === user.userId && ["WAITING", "RUNNING"].includes(room.status) && <Button size="sm" variant="danger" onClick={() => void deleteMyPkRoom(room)}>刪除房間</Button>}</div></div>)}</div>
          </div>
        </div>
      </Modal>
      <Modal open={notificationPromptStage !== null} onClose={() => setNotificationPromptStage(null)} title={notificationPromptStage === 0 ? "要開啟 StudyNova 通知嗎？" : notificationPromptStage === 1 ? "😢 你確定嗎？" : notificationPromptStage === 2 ? "😠 你確定？" : "好吧，你贏了"}>
        <div className="space-y-4 text-sm">
          {notificationPromptStage === 0 && <><p className="leading-7 text-muted">開啟後可以收到段考提醒、每週小考、學習活動與 Novi 的重要通知。你也可以稍後在個人設定中開啟。</p><div className="flex gap-2"><Button full onClick={async () => { if (await enablePush()) setNotificationPromptStage(null); }}>開啟通知</Button><Button full variant="ghost" onClick={() => setNotificationPromptStage(1)}>不要</Button></div></>}
          {notificationPromptStage === 1 && <><p className="text-center text-4xl" aria-hidden="true">😢</p><p className="text-center leading-7 text-muted">通知可以提醒你段考、學習活動和 Novi 訊息喔。你確定不要嗎？</p><div className="flex gap-2"><Button full onClick={async () => { if (await enablePush()) setNotificationPromptStage(null); }}>好啦，開啟通知</Button><Button full variant="ghost" onClick={() => setNotificationPromptStage(2)}>我還是不要</Button></div></>}
          {notificationPromptStage === 2 && <><p className="text-center text-4xl" aria-hidden="true">😠</p><p className="text-center leading-7 text-muted">你確定？我不會再問一次囉！</p><div className="flex gap-2"><Button full onClick={async () => { if (await enablePush()) setNotificationPromptStage(null); }}>好啦，開啟通知</Button><Button full variant="ghost" onClick={() => setNotificationPromptStage(3)}>就是不要</Button></div></>}
          {notificationPromptStage === 3 && <><p className="text-center text-4xl" aria-hidden="true">😮‍💨</p><p className="leading-7 text-muted">好吧，你贏了，不開就不開。<br />但是如果你隨時想通，都可以到個人設定去開啟喔。<span className="ml-1" aria-hidden="true">♥</span></p><div className="flex gap-2"><Link href="/profile?tab=profile" className="focus-ring flex min-h-11 flex-1 items-center justify-center rounded-xl border border-cyan-300/30 px-4 text-sm text-cyan-100 hover:bg-cyan-300/10" onClick={() => setNotificationPromptStage(null)}>前往個人設定</Link><Button full variant="ghost" onClick={() => setNotificationPromptStage(null)}>我知道了</Button></div></>}
        </div>
      </Modal>
            {/* First-login PWA and notification guide */}
      <Modal open={installGuideOpen} onClose={() => { localStorage.setItem("sn-install-guide-seen", "1"); setInstallGuideOpen(false); window.setTimeout(() => setUsageGuideOpen(true), 120); }} title="先把 StudyNova 加到主畫面">
        <div className="space-y-3 text-sm">
          {inAppBrowser && <div className="rounded-xl border-2 border-rose-300/70 bg-rose-400/15 p-3 text-xs leading-5 text-rose-50"><p className="font-black">目前是在 App 內建瀏覽器中</p><p className="mt-1">為了避免安裝失敗或被誤判，請點右上角／右下角的「⋯」或分享按鈕，選擇「在 Chrome／Safari 開啟」，再回到這裡安裝。StudyNova 不會要求下載任何不明檔案。</p></div>}
          {androidDevice && <div className="rounded-xl border-2 border-[#ffc857]/70 bg-[#ffc857]/10 p-3 text-xs leading-5 text-[#fff1c7]"><p className="font-black">Android 安裝提醒</p><p className="mt-1">若 Chrome 顯示安全警告，請先點「了解詳細」，確認網址是你的 StudyNova 網站，再按「仍要安裝」。請勿在網址不正確或來源不明時繼續。</p></div>}
          <p className="text-muted">為了即時收到限定功能、每週小考與 Novi 提醒，請先開啟通知，再把網站安裝到手機主畫面。</p>
          {installPrompt && <Button full onClick={async () => { await installPrompt.prompt(); await installPrompt.userChoice; setInstallPrompt(null); }}>📱 把 StudyNova 加到主畫面</Button>}
          {!installPrompt && <p className="rounded-xl border border-[var(--line)] bg-white/5 p-3 text-xs text-muted">目前瀏覽器沒有提供可操作的安裝流程。若要安裝，請使用瀏覽器原生的「加入主畫面／安裝應用程式」選單；StudyNova 不會製造假的安裝按鈕。</p>}
          <Button full variant="ghost" onClick={() => void enablePush()}>開啟通知</Button>
          <div className="grid gap-2 text-xs text-muted sm:grid-cols-2">
            <div className="glass-soft p-3"><p className="font-semibold text-white">iPhone／iPad</p><p className="mt-1">使用 Safari 開啟網站 → 點底部分享按鈕 → 選「加入主畫面」→ 按「加入」。請先在 iOS 設定 → 通知 → Safari 開啟通知。</p></div>
            <div className="glass-soft p-3"><p className="font-semibold text-white">Android</p><p className="mt-1">使用 Chrome 開啟網站 → 點右上角 ⋮ → 選「安裝應用程式」或「加到主畫面」→ 確認安裝。出現通知提示時請選「允許」。</p></div>
          </div>
          <p className="text-[11px] text-muted">你也可以稍後在個人設定重新查看教學。網站會在開啟期間每 10 秒同步公告與通知。</p>
        </div>
      </Modal>

      <Modal open={usageGuideOpen} onClose={() => { localStorage.setItem("sn-usage-guide-seen", "1"); localStorage.setItem(`sn-feature-guide-seen:${featureKey}`, "1"); setUsageGuideOpen(false); }} title={FEATURE_GUIDANCE[featureKey]?.title ?? "StudyNova 使用方法與重要注意事項"}>
        <div className="max-h-[68vh] space-y-3 overflow-y-auto pr-1 text-sm">
          <div className="rounded-xl border-2 border-[#ffc857]/60 bg-[#ffc857]/10 p-3"><p className="font-black text-[#ffe7ad]">先記住：StudyNova 是你的學習助手，不是壓力來源。</p><p className="mt-1 text-xs leading-5 text-muted">每日建議都可以跳過、調整或重新安排；請依自己的時間與狀態使用。</p></div>
          {FEATURE_GUIDANCE[featureKey] && <div className="rounded-xl border border-[#37d3ff]/30 bg-[#37d3ff]/5 p-3"><p className="font-semibold text-[#b9f2ff]">{FEATURE_GUIDANCE[featureKey].text}</p><ol className="mt-2 list-decimal space-y-1 pl-5 text-xs text-muted">{FEATURE_STEPS[featureKey]?.map((step) => <li key={step}>{step}</li>)}</ol></div>}
          <p className="text-[11px] text-muted">你可以在個人設定重新查看本說明；遇到異常請保留畫面與錯誤代碼，再到「回報問題」提交。</p>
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
              className={`focus-ring block rounded-xl border px-3 py-2.5 text-sm transition hover:bg-white/5 ${n.readAt ? "border-[var(--line)] opacity-70" : "border-[#37d3ff]/40 bg-[#37d3ff]/5"}`}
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
            <div className="rounded-2xl border border-violet-300/35 bg-gradient-to-br from-violet-400/15 to-cyan-300/10 p-5 text-center">
              <p className="text-xs font-bold tracking-[.2em] text-cyan-200">NOVA PRO REWARD</p>
              <p className="mt-3 text-4xl font-black text-white">{proClaims.data.claims[0].days} 天</p>
              <p className="mt-1 text-sm text-muted">這份資格已準備好，點擊領取後才會正式啟用。</p>
            </div>
            {proClaims.data.claims[0].reason && <p className="text-sm leading-6 text-muted">授予原因：{proClaims.data.claims[0].reason}</p>}
            <Button className="w-full !bg-gradient-to-r !from-violet-400 !to-cyan-300 !text-slate-950" loading={claimingPro} onClick={async () => {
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
