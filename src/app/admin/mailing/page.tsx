"use client";

import Link from "next/link";
import { useCallback, useEffect, useMemo, useRef, useState } from "react";
import { Badge, Button, Card, EmptyState, ErrorState, Field, Input, Modal, Select, Skeleton, Stat, Tabs, Textarea, useToast } from "@/components/ui";
import { apiDelete, apiGet, apiPatch, apiPost, errorMessage, useApi } from "@/lib/api";
import { formatTaipeiDate, formatTaipeiDateTime, parseTaipeiDateTimeInput } from "@/lib/date-time";
import {
  BULK_SEND_POLL_FRESH_WINDOW_MS,
  BULK_SEND_POLL_INTERVAL_MS,
  bulkSendOutcome,
  bulkSendStatusLabel,
  isBulkSendTerminal,
  shouldPollBulkSend,
} from "@/lib/mailing-send-status";
import { buildMailingVariables, extractTemplateVariables, mailingTemplateFields, manualMailingFields } from "@/lib/mailing-template-fields";
import { PendingRegistrationsPanel } from "./PendingRegistrationsPanel";
import { DeletionCasesPanel } from "./DeletionCasesPanel";

/* ------------------------------------------------------------------ types */

type Overview = {
  smtpConfigured: boolean;
  pushConfigured: boolean;
  counts: { reminderCandidates: number; inReminderWindow: number; deletionCandidates: number; totalInactive30d: number };
  staleAutoScheduleCount: number;
  recentBulkSends: Array<{ id: string; scenario: string; channel: string; status: string; total: number; sent: number; failed: number; createdAt: string }>;
  templatesCount: number;
};

type InactiveUser = {
  id: string; name: string; email: string; novaId: string;
  grade: number; schoolLevel: string; tier: string; status: string;
  lastActivity: string; daysInactive: number;
  inactiveFirstNotifiedAt: string | null; inactiveReminderCount: number;
  daysSinceReminder: number | null; deletionScheduledAt: string | null;
  flag: "reminder-candidate" | "in-window" | "deletion-candidate";
  userUrl: string;
};

type InactiveResponse = {
  users: InactiveUser[];
  total: number; page: number; pageSize: number;
  counts: { reminderCandidates: number; inReminderWindow: number; deletionCandidates: number };
};

type MailingTemplate = {
  id: string; name: string; scenario: string; subject: string; body: string;
  variables: string[]; createdAt: string; updatedAt: string;
};

type RecipientSample = { id: string; name: string; email: string; novaId: string };
type RecipientPreview = { count: number; sample: RecipientSample[]; smtpConfigured: boolean; warnings?: string[] };

type GenerateResult = { subject: string; body: string; html: string; missingVariables: string[] };

type LogItem = Record<string, unknown>;
type CommunicationLogs = { links: LogItem[]; emails: LogItem[]; generatedAt: string };

type BulkSendStatus = {
  id: string; scenario: string; channel: string; status: string;
  total: number; sent: number; failed: number; skipped: number;
  cap: number; error: string; createdAt: string; completedAt: string | null;
};

type AnnouncementItem = { id: string; title: string; link: string; status: string };

const FLAG_TABS: Array<[string, string]> = [
  ["all", "全部"],
  ["reminder", "待提醒"],
  ["window", "寬限期內"],
  ["deletion", "刪除候選人"],
];

const FLAG_LABEL: Record<InactiveUser["flag"], string> = {
  "reminder-candidate": "待提醒",
  "in-window": "寬限期內",
  "deletion-candidate": "刪除候選人",
};

const FLAG_TONE: Record<InactiveUser["flag"], "gold" | "cyan" | "rose"> = {
  "reminder-candidate": "gold",
  "in-window": "cyan",
  "deletion-candidate": "rose",
};

const SCENARIO_LABEL: Record<string, string> = {
  inactivity_warning: "不活躍提醒",
  general: "一般通知",
  announcement: "公告轉寄",
  custom: "自訂",
  redesign_announcement: "大改版全員信",
  welcome: "新用戶歡迎信",
  new_paper: "新考卷上架通知",
  exam_reminder: "段考提醒",
  pro_notice: "Nova Pro 通知",
  study_reminder: "學習提醒",
  maintenance: "系統維護通知",
  festival: "節慶問候",
  nova_reward: "Nova 點數獎勵通知",
  invite_friends: "邀請好友",
};

type CampaignTotals = { recipients: number; sent: number; failed: number; opened: number; clicked: number; loggedInAfter: number; claimed: number };
type CampaignItem = { id: string; bulkSendId: string | null; scenario: string; claimDays: number; linkExpiresAt: string | null; trackingWindowDays: number; isTest: boolean; createdAt: string; totals: CampaignTotals };
type CampaignRecipient = { id: string; userId: string; name: string; novaId: string; email: string; sendStatus: string; sentAt: string | null; openedAt: string | null; openCount: number; clickedAt: string | null; clickCount: number; firstLoginAfterAt: string | null; loginCountAfter: number; claimedAt: string | null; claimedByNovaId: string | null };
type CampaignStats = { campaign: CampaignItem; totals: CampaignTotals; rates: { sentRate: number | null; openRate: number | null; clickRate: number | null; loginRate: number | null; claimRate: number | null; clickToClaimRate: number | null }; page: number; pageSize: number; recipients: CampaignRecipient[] };

const GRADE_LABEL: Record<number, string> = { 1: "國一", 2: "國二", 3: "國三", 4: "高一", 5: "高二", 6: "高三" };

/* 寄送紀錄：每一封信（自動＋手動）都在這裡，種類與狀態一律中文顯示。 */
const EMAIL_KIND_LABEL: Record<string, string> = {
  mailing_bulk: "大量寄送",
  inactivity_warning: "刪除警告信",
  deletion_pre_notice: "刪除前通知信（30 分鐘）",
  account_deleted: "帳號刪除完成信",
  email_verification: "註冊驗證碼",
  password_reset: "密碼重設",
  pending_registration_reminder: "未完成註冊提醒",
  announcement_email: "公告信",
  pro_renewal_letter: "Pro 續約信",
  pro_reward: "Pro 獎勵信",
  account_reactivate: "帳號重新啟動",
  reactivate: "帳號重新啟動",
  tester_feedback: "測試員回饋通知",
  account: "帳號通知",
  system: "系統信",
};

const EMAIL_STATUS_LABEL: Record<string, string> = {
  sent: "已寄出",
  failed: "寄送失敗",
  not_configured: "SMTP 未設定，未寄出",
  pending: "寄送中／待確認",
};

const EMAIL_ORIGIN_LABEL: Record<string, string> = {
  automatic: "自動",
  manual: "手動",
  unknown: "未標記（舊紀錄）",
};

/** 預設的大聲版不活躍提醒範本（正式版，與後端 DEFAULT_TEMPLATES 的 inactivity_warning 相同內容）。後端首次開頁會寫入相同內容；這裡只在表為空時提供一鍵建立。 */
const LOUD_TEMPLATE = {
  name: "不活躍提醒（大聲版）",
  scenario: "inactivity_warning",
  subject: "⚠️ 你的 StudyNova 帳號將被刪除 — 請在 {{deadlineDate}} 前登入",
  body: `<div style="background:#e5484d;color:#fff;text-align:center;padding:20px 16px;border-radius:12px;font-size:26px;font-weight:800">⚠️ 帳號即將刪除</div><p style="font-size:26px;font-weight:800;line-height:1.4;margin:24px 0 8px">請在 {{deadlineDate}} 前重新登入</p><p style="color:#334155;line-height:1.8">{{name}}，您好：</p><p style="color:#334155;line-height:1.8">感謝您使用 StudyNova。我們注意到您的帳號已經 {{daysInactive}} 天沒有登入（上次活動：{{lastActiveDate}}）。您的帳號內保存了您的學習紀錄、作答進度與 Nova 點數，為了避免這些資料遺失，我們特此來信提醒您。</p><p style="line-height:1.8"><strong>如果您在 {{deadlineDate}} 前沒有回來登入，您的帳號與全部學習資料可能會被永久刪除，且無法復原。是否刪除由 StudyNova 管理員決定。</strong></p><p style="color:#334155;line-height:1.8">只要在期限前登入一次，您的帳號就會恢復正常，所有的學習紀錄都會完整保留。登入只需要不到一分鐘，請點擊下方按鈕：</p><div style="text-align:center;margin:28px 0"><a href="{{loginLink}}" style="display:inline-block;padding:14px 24px;background:#0e9f8a;color:white;text-decoration:none;border-radius:12px;font-weight:700">立即登入，保住我的帳號</a></div><p style="color:#64748b;font-size:13px;line-height:1.7">按鈕打不開時，點這裡：<a href="{{loginLink}}" style="color:#0b7a6b;font-weight:700">開啟登入頁</a></p><p style="color:#334155;line-height:1.8">如果您已經不再需要這個帳號，可以忽略這封信。若您有任何疑問，或認為這封信有誤，請透過 <a href="{{supportLink}}" style="color:#0e9f8a">StudyNova 客服中心</a> 聯絡我們，我們會盡快協助您。</p><p style="color:#334155;line-height:1.8">敬祝 學業進步</p>`,
  variables: ["name", "daysInactive", "lastActiveDate", "deadlineDate", "loginLink", "supportLink"],
};

/** 台北時間 YYYY-MM-DD（提醒日＋7 天 = 預設寬限截止日）。 */
function taipeiDatePlusDays(days: number): string {
  const now = new Date(Date.now() + days * 86400000);
  return new Intl.DateTimeFormat("en-CA", { timeZone: "Asia/Taipei", year: "numeric", month: "2-digit", day: "2-digit" }).format(now);
}

async function copyText(value: string, toast: ReturnType<typeof useToast>, okMessage = "已複製"): Promise<void> {
  try {
    await navigator.clipboard.writeText(value);
    toast.push("success", okMessage);
  } catch {
    toast.push("error", "複製失敗，請手動選取複製");
  }
}

function gradeLabel(grade: number, schoolLevel: string): string {
  if (GRADE_LABEL[grade]) return GRADE_LABEL[grade];
  return schoolLevel === "junior" ? `國中 ${grade} 年級` : `高中 ${grade} 年級`;
}

export default function AdminMailingPage() {
  const toast = useToast();
  const [category, setCategory] = useState<"send"|"templates"|"links"|"lists"|"records">("send");
  const [linkAudience, setLinkAudience] = useState<"all"|"specific">("specific");
  const overview = useApi<Overview>("/admin/mailing/overview");
  const templatesQuery = useApi<{ templates: MailingTemplate[] }>("/admin/mailing/templates");
  const announcements = useApi<{ announcements: AnnouncementItem[] }>("/admin/announcements");
  const inviteCode = useApi<{ code?: string; referralCode?: string }>("/referrals/mine");

  /* 寄送區共用的範本選擇（收件人預覽也要帶 templateId，狀態放前面）。 */
  const [selectedTemplateId, setSelectedTemplateId] = useState("");
  const selectedTemplateIdRef = useRef<string | null>(null);
  useEffect(() => {
    selectedTemplateIdRef.current = selectedTemplateId || null;
  }, [selectedTemplateId]);

  /* ------------------------------------------------------- 不活躍名單 */
  const [flag, setFlag] = useState("all");
  const [search, setSearch] = useState("");
  const [searchInput, setSearchInput] = useState("");
  const [page, setPage] = useState(1);
  const inactivePath = useMemo(
    () => `/admin/mailing/inactive?flag=${flag}&q=${encodeURIComponent(search)}&page=${page}&pageSize=25`,
    [flag, search, page],
  );
  const inactive = useApi<InactiveResponse>(inactivePath, [inactivePath]);
  const [selectedIds, setSelectedIds] = useState<string[]>([]);
  const [deleteTarget, setDeleteTarget] = useState<InactiveUser | null>(null);
  const [deleteReason, setDeleteReason] = useState("久未登入，經提醒後仍未回來，由管理員決定刪除");

  const toggleSelect = (id: string) =>
    setSelectedIds((prev) => (prev.includes(id) ? prev.filter((item) => item !== id) : [...prev, id]));
  const selectAllOnPage = () => {
    const ids = inactive.data?.users.map((user) => user.id) ?? [];
    setSelectedIds((prev) => Array.from(new Set([...prev, ...ids])));
  };

  const jumpToDeletion = () => {
    setCategory("lists");
    setFlag("deletion");
    setPage(1);
    document.getElementById("inactive-list")?.scrollIntoView({ behavior: "smooth" });
  };

  /* ------------------------------------------------- 收件人（寄送區共用） */
  type AudienceMode = "all" | "pro" | "users" | "grade" | "specific" | "single" | "inactive";
  const [audienceMode, setAudienceMode] = useState<AudienceMode>("all");
  const [gradePick, setGradePick] = useState("4");
  const [specificQuery, setSpecificQuery] = useState("");
  const [specificUsers, setSpecificUsers] = useState<RecipientSample[]>([]);
  const [singleEmail, setSingleEmail] = useState("");
  const [singleUser, setSingleUser] = useState<RecipientSample | null>(null);
  const [preview, setPreview] = useState<RecipientPreview | null>(null);
  const [previewLoading, setPreviewLoading] = useState(false);

  /** 依目前收件人選擇，算出要送進 preview／send endpoint 的 audience／userIds。 */
  const resolveRecipients = useCallback(async (): Promise<{ audience?: string; audienceIds?: string[]; userIds?: string[] }> => {
    if (audienceMode === "all") return { audience: "all" };
    if (audienceMode === "pro") return { audience: "pro" };
    if (audienceMode === "users") return { audience: "users" };
    // 只寄指定使用者時，明確帶 audience: "users" + 空 audienceIds：後端只取
    // userIds，不會把 audience 預設解析成全體使用者。
    if (audienceMode === "specific") return { audience: "users", audienceIds: [], userIds: specificUsers.map((user) => user.id) };
    if (audienceMode === "single") {
      if (!singleUser) throw new Error("請先輸入 Email 並查詢帳號，確認收件人");
      return { audience: "users", audienceIds: [], userIds: [singleUser.id] };
    }
    // 年級與不活躍名單：合約裡唯一帶年級的清單就是不活躍名單，分頁撈取後在前端篩年級。
    // 每頁 50 人、最多 8 頁（400 人，剛好是單輪 Gmail 上限）。
    const wantedGrade = audienceMode === "grade" ? Number(gradePick) : null;
    const wantedFlag = audienceMode === "inactive" ? flag : "all";
    const ids: string[] = [];
    if (audienceMode === "inactive" && selectedIds.length > 0) return { audience: "users", audienceIds: [], userIds: selectedIds };
    for (let p = 1; p <= 8; p += 1) {
      const chunk = await apiGet<InactiveResponse>(`/admin/mailing/inactive?flag=${wantedFlag}&page=${p}&pageSize=50`, { fresh: true });
      const kept = wantedGrade == null ? chunk.users : chunk.users.filter((user) => user.grade === wantedGrade);
      ids.push(...kept.map((user) => user.id));
      if (chunk.users.length < 50) break;
    }
    return { audience: "users", audienceIds: [], userIds: ids };
  }, [audienceMode, gradePick, specificUsers, singleUser, flag, selectedIds]);

  const refreshPreview = useCallback(async () => {
    setPreviewLoading(true);
    try {
      const recipients = await resolveRecipients();
      const result = await apiPost<RecipientPreview>("/admin/mailing/recipients/preview", {
        ...recipients,
        templateId: selectedTemplateIdRef.current ?? undefined,
      });
      setPreview(result);
    } catch (error) {
      setPreview(null);
      toast.push("error", errorMessage(error));
    } finally {
      setPreviewLoading(false);
    }
  }, [resolveRecipients, toast]);

  const previewTimer = useRef<ReturnType<typeof setTimeout> | null>(null);
  useEffect(() => {
    if (previewTimer.current) clearTimeout(previewTimer.current);
    previewTimer.current = setTimeout(() => void refreshPreview(), 500);
    return () => {
      if (previewTimer.current) clearTimeout(previewTimer.current);
    };
  }, [audienceMode, gradePick, specificUsers, singleUser, selectedIds, flag, refreshPreview]);

  const searchSpecific = async () => {
    if (!specificQuery.trim()) return;
    try {
      const result = await apiGet<{ users: Array<{ userId: string; displayName: string; email: string; novaId: string }> }>(
        `/admin/users?q=${encodeURIComponent(specificQuery.trim())}&pageSize=5`,
        { fresh: true },
      );
      const found = result.users.map((user) => ({ id: user.userId, name: user.displayName, email: user.email, novaId: user.novaId }));
      if (!found.length) {
        toast.push("error", "找不到符合的使用者");
        return;
      }
      setSpecificUsers((prev) => Array.from(new Map([...prev, ...found].map((user) => [user.id, user])).values()));
      setSpecificQuery("");
    } catch (error) {
      toast.push("error", errorMessage(error));
    }
  };

  const lookupSingleEmail = async () => {
    const email = singleEmail.trim();
    if (!email) {
      toast.push("error", "請先輸入 Email");
      return;
    }
    try {
      const result = await apiGet<{ users: Array<{ userId: string; displayName: string; email: string; novaId: string }> }>(
        `/admin/users?q=${encodeURIComponent(email)}&pageSize=5`,
        { fresh: true },
      );
      const exact = result.users.find((user) => user.email.toLowerCase() === email.toLowerCase());
      if (!exact) {
        setSingleUser(null);
        toast.push("error", "找不到這個 Email 對應的使用者，請確認對方已註冊");
        return;
      }
      setSingleUser({ id: exact.userId, name: exact.displayName, email: exact.email, novaId: exact.novaId });
      toast.push("success", `已找到 ${exact.displayName}（${exact.novaId}）`);
    } catch (error) {
      toast.push("error", errorMessage(error));
    }
  };

  /* ------------------------------------------------------------- 寄送區 */
  const selectedTemplate = templatesQuery.data?.templates.find((item) => item.id === selectedTemplateId) ?? null;
  const [emailSubject, setEmailSubject] = useState("");
  const [emailBody, setEmailBody] = useState("");
  const [emailVariables, setEmailVariables] = useState<Record<string, string>>({});
  const [sendAt, setSendAt] = useState("");
  const [sendChannel, setSendChannel] = useState<"email" | "notification" | "both">("email");
  const [notifTitle, setNotifTitle] = useState("");
  const [notifBody, setNotifBody] = useState("");
  const [notifLink, setNotifLink] = useState("/dashboard");
  const [notifPush, setNotifPush] = useState(true);
  const [confirmSend, setConfirmSend] = useState(false);
  /* 大改版全員信：Wei 自己產生的體驗連結貼在這裡，寄送前先檢查。 */
  const [experienceLink, setExperienceLink] = useState("");
  const [claimExpiresAt, setClaimExpiresAt] = useState("");
  const [trackingWindowDays, setTrackingWindowDays] = useState("30");
  const [experienceCheck, setExperienceCheck] = useState<{ ok: boolean; message: string; warnings: string[] } | null>(null);
  const [experienceCheckBusy, setExperienceCheckBusy] = useState(false);
  const isRedesignTemplate = selectedTemplate?.scenario === "redesign_announcement";
  const campaignsQuery = useApi<{ campaigns: CampaignItem[] }>("/admin/mailing/campaigns");
  const [selectedCampaignId, setSelectedCampaignId] = useState("");
  const campaignStatsPath = selectedCampaignId ? `/admin/mailing/campaigns/${selectedCampaignId}/stats?page=1&pageSize=100` : null;
  const campaignStats = useApi<CampaignStats>(campaignStatsPath, [campaignStatsPath]);
  const [sendResult, setSendResult] = useState<{ bulkSendId: string; total: number; capped?: boolean; message?: string; scheduledAt?: string; track?: boolean } | null>(null);
  const [bulkStatus, setBulkStatus] = useState<BulkSendStatus | null>(null);
  const [resumeBusy, setResumeBusy] = useState(false);
  /* 自動追蹤寄送狀態：寄出後每 5 秒查一次，直到終態或次數用完；刷新後
   * 從最近一筆任務恢復（見下方的追蹤／恢復 effect）。 */
  const pollTimer = useRef<ReturnType<typeof setInterval> | null>(null);
  const pollRounds = useRef(0);
  const pollTargetId = useRef<string | null>(null);
  const restoredLatestRef = useRef(false);

  // 選範本時把主旨／內文帶入編輯器（事件處理內同步，不用 effect）；連結預設為登入頁。
  const selectTemplate = (id: string) => {
    setSelectedTemplateId(id);
    const template = templatesQuery.data?.templates.find((item) => item.id === id);
    if (!template) return;
    setEmailSubject(template.subject);
    setEmailBody(template.body);
    // 只帶入這個範本用得到的欄位預設值；上一封的殘留值不混進來
    // （選 Pro 通知不會再冒出寬限截止日）。
    setEmailVariables((prev) => {
      const next: Record<string, string> = {};
      for (const field of manualMailingFields(template.subject, template.body)) {
        if (prev[field.name]) next[field.name] = prev[field.name];
        else if (field.name === "deadlineDate") next[field.name] = taipeiDatePlusDays(7);
        else if (field.name === "loginLink") next[field.name] = `${window.location.origin}/login`;
        else if (field.name === "questionBankLink") next[field.name] = `${window.location.origin}/question-bank`;
      }
      return next;
    });
  };

  const deadlineDate = emailVariables.deadlineDate || taipeiDatePlusDays(7);
  const loginLink = emailVariables.loginLink || `${typeof window === "undefined" ? "" : window.location.origin}/login`;
  /* 目前範本（以編輯中的主旨／內文為準）對應的欄位：手填的才出現輸入框，
     自動帶入的只列出來告知，不用填。 */
  const templateFields = useMemo(
    () => (selectedTemplate ? mailingTemplateFields(emailSubject, emailBody) : []),
    [selectedTemplate, emailSubject, emailBody],
  );
  const manualFields = templateFields.filter((field) => field.kind === "manual");
  const autoFields = templateFields.filter((field) => field.kind !== "manual");
  const composeVariables = () =>
    buildMailingVariables({
      subject: emailSubject,
      body: emailBody,
      values: emailVariables,
      origin: window.location.origin,
      todayPlusDays: taipeiDatePlusDays,
    });

  /** 大聲版即時預覽：用變數值把紅色橫幅＋大字截止日＋登入按鈕畫出來。 */
  const loudPreview = useMemo(() => {
    if (selectedTemplate?.scenario !== "inactivity_warning") return null;
    const name = emailVariables.name || "同學";
    const days = emailVariables.daysInactive || "—";
    const last = emailVariables.lastActiveDate || "—";
    return { name, days, last, deadlineDate, loginLink };
  }, [selectedTemplate, emailVariables, deadlineDate, loginLink]);

  /** 寄送前檢查 Wei 貼上的體驗連結（用目前收件人預覽人數驗證可領次數夠不夠）。 */
  const checkExperienceLink = async () => {
    if (!experienceLink.trim()) {
      setExperienceCheck({ ok: false, message: "請先貼上你產生的 30 天 PRO 體驗連結。", warnings: [] });
      return;
    }
    setExperienceCheckBusy(true);
    try {
      const result = await apiPost<{ ok: boolean; message: string; warnings: string[] }>("/admin/mailing/campaigns/validate-experience", {
        experienceLink: experienceLink.trim(),
        recipientCount: preview?.count ?? undefined,
        ...(claimExpiresAt ? { claimExpiresAt: parseTaipeiDateTimeInput(claimExpiresAt) ?? undefined } : {}),
      });
      setExperienceCheck({ ok: true, message: result.message, warnings: result.warnings ?? [] });
    } catch (error) {
      setExperienceCheck({ ok: false, message: errorMessage(error), warnings: [] });
    } finally {
      setExperienceCheckBusy(false);
    }
  };

  const downloadCampaignCsv = async (campaignId: string) => {
    try {
      const res = await fetch(`/api/v1/admin/mailing/campaigns/${campaignId}/export.csv`, { credentials: "same-origin" });
      if (!res.ok) throw new Error("CSV 下載失敗，請重新整理後再試");
      const blob = await res.blob();
      const url = URL.createObjectURL(blob);
      const a = document.createElement("a");
      a.href = url;
      a.download = `studynova-campaign-${campaignId.slice(0, 8)}.csv`;
      a.click();
      URL.revokeObjectURL(url);
    } catch (error) {
      toast.push("error", errorMessage(error));
    }
  };

  const submitSend = async () => {
    try {
      const recipients = await resolveRecipients();
      const { variables, missing } = composeVariables();
      if (sendChannel !== "notification" && missing.length > 0) {
        throw new Error(`這個範本還缺欄位沒填：${missing.map((f) => f.label).join("、")}`);
      }
      if (sendChannel === "notification") {
        if (!notifTitle.trim()) throw new Error("請輸入通知標題");
        const result = await apiPost<{ bulkSendId: string; queued: boolean; total: number; status: string }>(
          "/admin/mailing/send-notification",
          { title: notifTitle.trim(), body: notifBody, link: notifLink || "/dashboard", ...recipients, push: notifPush, confirm: true },
        );
        setSendResult({ bulkSendId: result.bulkSendId, total: result.total, message: `已排入通知佇列，共 ${result.total} 位收件人` });
        toast.push("success", "通知已排入佇列");
      } else {
        if (!selectedTemplate) throw new Error("請先選擇信件範本");
        const scheduledAtMs = sendAt ? Date.parse(parseTaipeiDateTimeInput(sendAt) ?? "") : NaN;
        const isScheduled = Number.isFinite(scheduledAtMs) && scheduledAtMs > Date.now();
        const result = await apiPost<{ bulkSendId: string; campaignId?: string | null; warnings?: string[]; queued: boolean; total: number; capped: boolean; status: string; message: string }>(
          "/admin/mailing/send-email",
          {
            templateId: selectedTemplate.id,
            subject: emailSubject,
            body: emailBody,
            ...recipients,
            variables,
            ...(sendAt ? { sendAt: parseTaipeiDateTimeInput(sendAt) ?? undefined } : {}),
            ...(isRedesignTemplate
              ? {
                  experienceLink: experienceLink.trim(),
                  ...(claimExpiresAt ? { claimExpiresAt: parseTaipeiDateTimeInput(claimExpiresAt) ?? undefined } : {}),
                  trackingWindowDays: Number(trackingWindowDays) || 30,
                }
              : {}),
            confirm: true,
          },
        );
        if (result.campaignId) {
          setSelectedCampaignId(result.campaignId);
          void campaignsQuery.reload();
        }
        result.warnings?.forEach((warning) => toast.push("error", warning));
        setSendResult({
          bulkSendId: result.bulkSendId,
          total: result.total,
          capped: result.capped,
          message: isScheduled ? `已排程，將於 ${sendAt.replace("T", " ")}（台北時間）寄出，共 ${result.total} 位收件人` : result.message,
          ...(isScheduled ? { scheduledAt: sendAt } : {}),
          track: true,
        });
        toast.push("success", isScheduled ? `已排程，將於 ${sendAt.replace("T", " ")} 寄出` : result.message || "已排入寄送佇列");
        if (sendChannel === "both") {
          await apiPost("/admin/mailing/send-notification", {
            title: notifTitle.trim() || emailSubject,
            body: notifBody || emailBody.slice(0, 800),
            link: notifLink || "/dashboard",
            ...recipients,
            push: notifPush,
            confirm: true,
          });
        }
      }
      setConfirmSend(false);
      await overview.reload();
    } catch (error) {
      toast.push("error", errorMessage(error));
    }
  };

  /** 寄一封測試信給自己：用「單一 Email」欄位查到的帳號，只寄給那一個人。 */
  const sendTestToSelf = async () => {
    if (!selectedTemplate) {
      toast.push("error", "請先選擇信件範本");
      return;
    }
    if (!singleUser) {
      toast.push("error", "請先在「單一 Email」輸入你的 Email 並查詢帳號");
      return;
    }
    const { variables: testVariables, missing: testMissing } = composeVariables();
    if (testMissing.length > 0) {
      toast.push("error", `這個範本還缺欄位沒填：${testMissing.map((f) => f.label).join("、")}`);
      return;
    }
    try {
      const result = await apiPost<{ bulkSendId: string; campaignId?: string | null; total: number; message: string }>("/admin/mailing/send-email", {
        templateId: selectedTemplate.id,
        subject: emailSubject,
        body: emailBody,
        audience: "users",
        audienceIds: [],
        userIds: [singleUser.id],
        variables: testVariables,
        ...(isRedesignTemplate
          ? {
              experienceLink: experienceLink.trim(),
              ...(claimExpiresAt ? { claimExpiresAt: parseTaipeiDateTimeInput(claimExpiresAt) ?? undefined } : {}),
              trackingWindowDays: Number(trackingWindowDays) || 30,
              isTest: true,
            }
          : {}),
        confirm: true,
      });
      if (result.campaignId) {
        setSelectedCampaignId(result.campaignId);
        void campaignsQuery.reload();
      }
      toast.push("success", result.message || `測試信已排入佇列（${singleUser.email}）`);
      setSendResult({ bulkSendId: result.bulkSendId, total: result.total, message: result.message, track: true });
    } catch (error) {
      toast.push("error", errorMessage(error));
    }
  };

  const fetchBulkStatus = useCallback(async (id: string): Promise<BulkSendStatus | null> => {
    try {
      const result = await apiGet<BulkSendStatus>(`/admin/mailing/bulk-sends/${id}`, { fresh: true });
      setBulkStatus(result);
      return result;
    } catch (error) {
      toast.push("error", errorMessage(error));
      return null;
    }
  }, [toast]);

  /** 從狀態面板跳到寄送紀錄（#send-logs）：帶任務編號查該任務的逐封紀錄。
   *  重新整理後也能用，因為任務編號來自伺服器的任務狀態，不是頁面暫存。 */
  const showLogsForBulk = (id: string) => {
    setCategory("records");
    setLogBulkId(id);
    setLogQuery({ kind: "mailing_bulk", origin: "", bulkId: id, recipient: "" });
    document.getElementById("send-logs")?.scrollIntoView({ behavior: "smooth" });
  };

  const reloadOverview = overview.reload;

  /** 停掉自動追蹤（到終態、次數用完、換任務或離開頁面時）。 */
  const stopBulkStatusPolling = useCallback(() => {
    if (pollTimer.current) {
      clearInterval(pollTimer.current);
      pollTimer.current = null;
    }
    pollTargetId.current = null;
  }, []);

  /** 開始自動追蹤一個任務：每 5 秒查一次狀態，到終態就停下來報真實結果。
   *  排程寄送（未到時間）不會無限輪詢：次數用完就停，畫面保留手動查詢。 */
  const startBulkStatusPolling = useCallback((id: string, createdAtMs: number) => {
    stopBulkStatusPolling();
    pollTargetId.current = id;
    pollRounds.current = 0;
    pollTimer.current = setInterval(() => {
      // Hidden tab: skip this round entirely (not counted) so a backgrounded
      // admin tab does not burn function invocations; polling resumes on return.
      if (document.visibilityState !== "visible") return;
      void (async () => {
        const status = await fetchBulkStatus(id);
        if (!status) {
          stopBulkStatusPolling();
          return;
        }
        pollRounds.current += 1;
        if (isBulkSendTerminal(status.status)) {
          stopBulkStatusPolling();
          const outcome = bulkSendOutcome(status.status, status.sent, status.failed, status.cap, status.error);
          if (outcome) toast.push(outcome.tone, outcome.text);
          await reloadOverview();
          return;
        }
        if (!shouldPollBulkSend(status.status, pollRounds.current, createdAtMs, Date.now())) {
          stopBulkStatusPolling();
          toast.push("success", "仍在寄送中，請稍後再按「查詢任務狀態」確認結果");
        }
      })();
    }, BULK_SEND_POLL_INTERVAL_MS);
  }, [fetchBulkStatus, reloadOverview, stopBulkStatusPolling, toast]);

  /* 寄出後自動追蹤：排程寄送（有未來時間）不輪詢，畫面直接顯示排程時間；
   * 立即寄送才輪詢，終態時用真實結果（已寄／失敗數）報給使用者。
   * track === false 是刷新後恢復的終態／過期任務：面板照常顯示，但不再輪詢。 */
  useEffect(() => {
    if (!sendResult || sendResult.scheduledAt || sendResult.track === false) return;
    if (pollTargetId.current === sendResult.bulkSendId && pollTimer.current) return;
    void fetchBulkStatus(sendResult.bulkSendId);
    startBulkStatusPolling(sendResult.bulkSendId, Date.now());
    return () => {
      stopBulkStatusPolling();
    };
  }, [sendResult, fetchBulkStatus, startBulkStatusPolling, stopBulkStatusPolling]);

  /* 重新整理後恢復：從伺服器的最近寄送任務把狀態找回來（不是頁面暫存），
   * 讓「查詢任務狀態」與「查看寄送紀錄」在刷新後還能用；進行中的任務繼續追蹤。 */
  useEffect(() => {
    if (restoredLatestRef.current) return;
    const latest = overview.data?.recentBulkSends?.[0];
    if (!latest) return;
    restoredLatestRef.current = true;
    if (sendResult || bulkStatus) return;
    void (async () => {
      const status = await fetchBulkStatus(latest.id);
      if (!status) return;
      /* 終態／過期的任務只顯示面板（track: false，不再輪詢也不重報結果）；
       * 進行中且新鮮的任務才繼續追蹤。 */
      const track =
        !isBulkSendTerminal(status.status)
        && Date.now() - new Date(status.createdAt).getTime() <= BULK_SEND_POLL_FRESH_WINDOW_MS;
      setSendResult({ bulkSendId: latest.id, total: latest.total, track });
      if (track) startBulkStatusPolling(status.id, new Date(status.createdAt).getTime());
    })();
  }, [overview.data, sendResult, bulkStatus, fetchBulkStatus, startBulkStatusPolling]);

  /** 續寄：partial_capped／failed 的任務從同一 bulkSendId 續寄剩餘收件人（已寄過的
   *  不重寄）。續寄時不帶變數：提醒信的寬限截止日以續寄當天重算（提醒日＋7 天）。 */
  const resumeBulkSend = async (id: string) => {
    setResumeBusy(true);
    try {
      const result = await apiPost<{ bulkSendId: string; queued: boolean; total: number; status: string }>(
        `/admin/mailing/bulk-sends/${id}/resume`,
        {},
      );
      toast.push("success", result.queued ? "已重新排入佇列，續寄剩餘收件人" : "續寄已在佇列中，稍後再查詢狀態");
      await fetchBulkStatus(id);
      startBulkStatusPolling(id, Date.now());
      await overview.reload();
    } catch (error) {
      toast.push("error", errorMessage(error));
    } finally {
      setResumeBusy(false);
    }
  };

  /* ----------------------------------------------------------- 範本管理 */
  const [templateForm, setTemplateForm] = useState({ id: "", name: "", scenario: "general", subject: "", body: "", variables: "" });
  const [templateBusy, setTemplateBusy] = useState(false);
  /* 每張範本卡片自己的預覽（展開在卡片內，不再共用格子下方那個框）。 */
  const [templatePreviews, setTemplatePreviews] = useState<Record<string, GenerateResult>>({});
  const [previewLoadingId, setPreviewLoadingId] = useState("");

  const startNewTemplate = (scenario = "general") => {
    setTemplateForm({ id: "", name: "", scenario, subject: "", body: "", variables: "" });
  };

  const createLoudTemplate = async () => {
    try {
      setTemplateBusy(true);
      const created = await apiPost<{ template: MailingTemplate }>("/admin/mailing/templates", LOUD_TEMPLATE);
      toast.push("success", "已建立大聲版不活躍提醒範本");
      await templatesQuery.reload();
      selectTemplate(created.template.id);
    } catch (error) {
      toast.push("error", errorMessage(error));
    } finally {
      setTemplateBusy(false);
    }
  };

  const saveTemplate = async () => {
    if (!templateForm.name.trim()) {
      toast.push("error", "請輸入範本名稱");
      return;
    }
    try {
      setTemplateBusy(true);
      const payload = {
        name: templateForm.name.trim(),
        scenario: templateForm.scenario,
        subject: templateForm.subject,
        body: templateForm.body,
        variables: extractTemplateVariables(templateForm.subject, templateForm.body),
      };
      if (templateForm.id) {
        await apiPatch(`/admin/mailing/templates/${templateForm.id}`, payload);
        toast.push("success", "範本已更新");
      } else {
        const created = await apiPost<{ template: MailingTemplate }>("/admin/mailing/templates", payload);
        toast.push("success", "範本已建立");
        setSelectedTemplateId(created.template.id);
        setEmailSubject(created.template.subject);
        setEmailBody(created.template.body);
      }
      setTemplateForm({ id: "", name: "", scenario: "general", subject: "", body: "", variables: "" });
      await templatesQuery.reload();
    } catch (error) {
      toast.push("error", errorMessage(error));
    } finally {
      setTemplateBusy(false);
    }
  };

  const deleteTemplate = async (id: string, name: string) => {
    if (!window.confirm(`確定刪除範本「${name}」嗎？已寄出的紀錄不受影響。`)) return;
    try {
      await apiDelete(`/admin/mailing/templates/${id}`);
      toast.push("success", "範本已刪除");
      if (selectedTemplateId === id) setSelectedTemplateId("");
      await templatesQuery.reload();
    } catch (error) {
      toast.push("error", errorMessage(error));
    }
  };

  const runGenerate = async (template: MailingTemplate, variables: Record<string, string>, userId?: string) => {
    try {
      return await apiPost<GenerateResult>(`/admin/mailing/templates/${template.id}/generate`, {
        ...(userId ? { userId } : {}),
        variables,
      });
    } catch (error) {
      toast.push("error", errorMessage(error));
      return null;
    }
  };

  /** 範本卡片內的預覽：打同一支 generate endpoint（和真正寄送同一條渲染
   *  路徑），結果展開在該卡片內。已展開時再按一次就收起。 */
  const toggleTemplatePreview = async (template: MailingTemplate) => {
    if (templatePreviews[template.id]) {
      setTemplatePreviews((prev) => {
        const next = { ...prev };
        delete next[template.id];
        return next;
      });
      return;
    }
    setPreviewLoadingId(template.id);
    try {
      const result = await runGenerate(template, {
        deadlineDate: taipeiDatePlusDays(7),
        loginLink,
        daysInactive: "42",
        lastActiveDate: formatTaipeiDate(new Date(Date.now() - 42 * 86400000)),
      });
      if (result) setTemplatePreviews((prev) => ({ ...prev, [template.id]: result }));
    } finally {
      setPreviewLoadingId("");
    }
  };

  /* ----------------------------------------------------------- 文案產生器 */
  const [copyTemplateId, setCopyTemplateId] = useState("");
  const [copyVariables, setCopyVariables] = useState<Record<string, string>>({});
  const [copyResult, setCopyResult] = useState<GenerateResult | null>(null);
  const copyTemplate = templatesQuery.data?.templates.find((item) => item.id === copyTemplateId) ?? null;
  const copyFields = useMemo(
    () => (copyTemplate ? manualMailingFields(copyTemplate.subject, copyTemplate.body) : []),
    [copyTemplate],
  );

  const runCopyGenerate = async () => {
    if (!copyTemplate) {
      toast.push("error", "請先選擇範本");
      return;
    }
    const { variables, missing } = buildMailingVariables({
      subject: copyTemplate.subject,
      body: copyTemplate.body,
      values: copyVariables,
      origin: window.location.origin,
      todayPlusDays: taipeiDatePlusDays,
    });
    if (missing.length > 0) {
      toast.push("error", `這個範本還缺欄位沒填：${missing.map((f) => f.label).join("、")}`);
      return;
    }
    const result = await runGenerate(copyTemplate, variables, singleUser?.id);
    if (result) setCopyResult(result);
  };

  const bringCopyToComposer = () => {
    if (!copyTemplate) return;
    setSelectedTemplateId(copyTemplate.id);
    setEmailSubject(copyTemplate.subject);
    setEmailBody(copyTemplate.body);
    setEmailVariables((prev) => ({ ...prev, ...copyVariables }));
    document.getElementById("send-zone")?.scrollIntoView({ behavior: "smooth" });
    setCategory("send");
    toast.push("success", "已帶入寄送區，請確認收件對象後寄出");
  };

  /* ------------------------------------------- 行政工具（自 support 頁搬入） */
  const [emailForm, setEmailForm] = useState({ to: "", displayName: "", kind: "reactivate", link: "", note: "", expiresText: "" });
  const [emailResult, setEmailResult] = useState<string | null>(null);
  const [linkForm, setLinkForm] = useState({ kind: "password_reset", email: "", value: "30", expiresValue: "60", expiresUnit: "minutes" as "minutes" | "days", maxRedemptions: "1", reason: "" });
  /* 連結產生器欄位依分類出現：密碼重設／測試員只要 Email＋期限，
     申訴／重新啟動是固定入口，Pro／Nova 才有獎勵數值與可領人數。 */
  const linkIsReward = linkForm.kind === "pro_reward" || linkForm.kind === "nova_reward";
  const linkNeedsEmail = ["password_reset", "tester_approved", "tester_rejected"].includes(linkForm.kind);
  const linkIsFixedEntry = linkForm.kind === "appeal" || linkForm.kind === "reactivate";
  const [linkResult, setLinkResult] = useState<{ link: string; code?: string; label: string; expiresAt?: string | null; maxRedemptions?: number; customerMessage: string } | null>(null);
  const [paperGrade, setPaperGrade] = useState("4");
  const [paperSemester, setPaperSemester] = useState("1");

  const origin = typeof window === "undefined" ? "" : window.location.origin;
  const inviteLink = inviteCode.data?.code || inviteCode.data?.referralCode
    ? `${origin}/register?ref=${inviteCode.data.code ?? inviteCode.data.referralCode}`
    : "";
  const paperLink = `${origin}/question-bank?grade=${paperGrade}&semester=${paperSemester}`;
  const loginPageLink = `${origin}/login`;

  /* ------------------------------------------------------------- 寄送紀錄 */
  const [logKind, setLogKind] = useState("");
  const [logOrigin, setLogOrigin] = useState("");
  const [logBulkId, setLogBulkId] = useState("");
  const [logRecipient, setLogRecipient] = useState("");
  const [logQuery, setLogQuery] = useState<{ kind: string; origin: string; bulkId: string; recipient: string } | null>(null);
  const logsPath = useMemo(() => {
    if (!logQuery) return null;
    const params = new URLSearchParams({ limit: "100" });
    if (logQuery.kind) params.set("kind", logQuery.kind);
    if (logQuery.origin) params.set("origin", logQuery.origin);
    if (logQuery.bulkId) params.set("mailingBulkSendId", logQuery.bulkId);
    if (logQuery.recipient) params.set("recipient", logQuery.recipient);
    return `/admin/communication-logs?${params.toString()}`;
  }, [logQuery]);
  const filteredLogs = useApi<CommunicationLogs>(logsPath, [logsPath]);
  const [bulkLookupId, setBulkLookupId] = useState("");

  const hasLoudTemplate = (templatesQuery.data?.templates ?? []).some((t) => t.scenario === "inactivity_warning");

  /** 任務狀態面板（寄送區與最近任務共用）：終態顯示真實結果，否則顯示中文狀態；
   *  「查看寄送紀錄」帶任務編號跳到寄送紀錄，刷新後也還能用。 */
  const renderBulkStatusPanel = () => {
    if (!bulkStatus) return null;
    const outcome = bulkSendOutcome(bulkStatus.status, bulkStatus.sent, bulkStatus.failed, bulkStatus.cap, bulkStatus.error);
    return (
      <div className="mt-3 rounded-xl border border-[#e2e8f0] p-3 text-xs leading-6">
        {outcome && <p className={outcome.tone === "success" ? "font-bold text-[#0b6fa4]" : "font-bold text-rose-600"}>{outcome.text}</p>}
        <p><b>任務狀態：</b>{bulkSendStatusLabel(bulkStatus.status)}・共 {bulkStatus.total} 人・已寄 {bulkStatus.sent}・失敗 {bulkStatus.failed}・跳過 {bulkStatus.skipped}（上限 {bulkStatus.cap}）</p>
        {bulkStatus.error && <p className="text-rose-600">{bulkStatus.error}</p>}
        {bulkStatus.completedAt && <p className="text-slate-500">完成：{formatTaipeiDateTime(bulkStatus.completedAt)}</p>}
        <div className="mt-2 flex flex-wrap gap-2">
          <Button size="sm" variant="ghost" onClick={() => void fetchBulkStatus(bulkStatus.id)}>重新查詢狀態</Button>
          <Button size="sm" variant="ghost" onClick={() => showLogsForBulk(bulkStatus.id)}>查看寄送紀錄</Button>
        </div>
        {(bulkStatus.status === "partial_capped" || bulkStatus.status === "failed") && (
          <div className="mt-2 flex flex-wrap items-center gap-2">
            <Button size="sm" onClick={() => void resumeBulkSend(bulkStatus.id)} loading={resumeBusy}>續寄剩餘收件人</Button>
            <span className="text-slate-500">已寄過的不會重寄；提醒信續寄時寬限截止日以續寄當天重算。</span>
          </div>
        )}
      </div>
    );
  };

  return (
    <div className="space-y-6">
      <header className="rounded-3xl border border-teal-300/20 bg-[#E3F3FB] p-5 sm:p-7">
        <div className="flex flex-wrap items-start justify-between gap-4">
          <div>
            <div className="flex items-center gap-2 text-[11px] font-bold uppercase tracking-[.2em] text-[#0b6fa4]">
              <span className="size-2 rounded-full bg-teal-300" />Mailing Center
            </div>
            <h1 className="mt-2 text-2xl font-black tracking-tight sm:text-3xl">寄件專區</h1>
            <p className="mt-2 max-w-2xl text-sm leading-6 text-slate-600">
              寄信與站內通知都在這裡處理：選範本、選收件人、確認後寄出。不活躍使用者只列名單，由你在這裡手動提醒、自己決定是否刪除。
            </p>
          </div>
          <Button variant="outline" onClick={() => void Promise.all([overview.reload(), inactive.reload(), templatesQuery.reload()])}>
            重新整理
          </Button>
        </div>
        {overview.loading && <Skeleton lines={2} />}
        {overview.error && <ErrorState message={overview.error} onRetry={overview.reload} />}
        {overview.data && (
          <div className="mt-6 grid grid-cols-2 gap-3 sm:grid-cols-5">
            <Stat label="待提醒" value={overview.data.counts.reminderCandidates} tone="gold" hint="30 天沒登入" />
            <Stat label="寬限期內" value={overview.data.counts.inReminderWindow} tone="cyan" hint="已提醒，等回來" />
            <Stat label="刪除候選人" value={overview.data.counts.deletionCandidates} tone="violet" hint="提醒滿 7 天未回來" />
            <Stat label="30 天未登入" value={overview.data.counts.totalInactive30d} hint="名單總數" />
            <Stat label="信件範本" value={overview.data.templatesCount} hint={overview.data.smtpConfigured ? "SMTP 已設定" : "SMTP 未設定"} />
          </div>
        )}
        {overview.data && (
          <div className="mt-4 flex flex-wrap gap-2 text-xs">
            <Badge tone={overview.data.smtpConfigured ? "green" : "rose"}>
              {overview.data.smtpConfigured ? "Gmail SMTP 已設定，可以寄信" : "Gmail SMTP 未設定，寄信按鈕已停用"}
            </Badge>
            <Badge tone={overview.data.pushConfigured ? "green" : "muted"}>
              {overview.data.pushConfigured ? "推播已設定" : "推播未設定，通知僅站內顯示"}
            </Badge>
            {overview.data.staleAutoScheduleCount > 0 && (
              <Badge tone="gold">舊自動排程（已失效）{overview.data.staleAutoScheduleCount} 人，僅顯示、不會觸發任何動作</Badge>
            )}
          </div>
        )}
      </header>

      <nav aria-label="寄件專區分類" className="flex gap-2 overflow-x-auto rounded-3xl border border-[#e2e8f0] bg-white p-2">
        {([["send","✉️ 寄信"],["templates","📄 範本與文案"],["links","🔗 連結產生器"],["lists","👥 名單與待刪除"],["records","🧾 紀錄與成效"]] as const).map(([key,label])=>(
          <button key={key} type="button" onClick={()=>setCategory(key)} className={`whitespace-nowrap rounded-2xl px-4 py-2.5 text-sm font-black ${category===key?"bg-[#0B3D36] text-white":"bg-[#E6F4F1] text-[#0B3D36]"}`}>{label}</button>
        ))}
      </nav>
      {category==="lists" && (<>
      <PendingRegistrationsPanel smtpConfigured={overview.data?.smtpConfigured ?? false} />

      <DeletionCasesPanel smtpConfigured={overview.data?.smtpConfigured ?? false} />

      {overview.data && overview.data.counts.deletionCandidates > 0 && (
        <section aria-label="刪除候選人警告" className="rounded-3xl border-2 border-[#e5484d] bg-[#e5484d] p-5 text-white shadow-[0_4px_0_#1e293b] sm:p-6">
          <p className="text-2xl font-black leading-9 sm:text-3xl">⚠️ 有 {overview.data.counts.deletionCandidates} 位使用者提醒後滿 7 天未回來</p>
          <p className="mt-2 max-w-2xl text-sm leading-6 text-white/90">
            是否刪除由你決定——系統不會自動刪除任何帳號。請逐一確認後，再到會員管理刪除，或先再寄一次提醒。
          </p>
          <div className="mt-4 flex flex-wrap gap-2">
            <Button variant="secondary" onClick={jumpToDeletion}>查看刪除候選人名單</Button>
          </div>
        </section>
      )}

      {/* ------------------------------------------------------- 不活躍名單 */}
      <section id="inactive-list" className="overflow-hidden rounded-3xl border border-[#e2e8f0] bg-white shadow-[0_2px_0_#e2e8f0,0_8px_24px_rgba(30,41,59,0.06)]">
        <div className="border-b border-[#e2e8f0] px-4 py-4 sm:px-6">
          <div className="flex flex-wrap items-center justify-between gap-3">
            <div>
              <p className="text-xs font-bold uppercase tracking-[.18em] text-[#0b6fa4]/75">Inactive users</p>
              <h2 className="mt-1 text-xl font-bold">久未登入名單</h2>
              <p className="mt-1 text-xs leading-5 text-slate-500">
                30 天沒登入即列入名單；手動提醒後 7 天內是寬限期，滿 7 天未回來列為刪除候選人，由你決定是否刪除。名單只列學生帳號。
              </p>
            </div>
            <div className="flex w-full gap-2 sm:w-auto">
              <Input value={searchInput} onChange={(event) => setSearchInput(event.target.value)} placeholder="搜尋 Nova ID／Email／姓名" className="min-w-0 flex-1 sm:w-64" />
              <Button size="sm" variant="outline" onClick={() => { setSearch(searchInput.trim()); setPage(1); }}>搜尋</Button>
            </div>
          </div>
          <div className="mt-4 overflow-x-auto">
            <Tabs
              tabs={FLAG_TABS.map(([key, label]) => ({
                key,
                label: `${label}${key === "all" ? "" : ` ${inactive.data?.counts[key === "reminder" ? "reminderCandidates" : key === "window" ? "inReminderWindow" : "deletionCandidates"] ?? 0}`}`,
              }))}
              active={flag}
              onChange={(key) => { setFlag(key); setPage(1); }}
            />
          </div>
        </div>

        <div className="p-4 sm:p-6">
          {inactive.loading && <Skeleton lines={5} />}
          {inactive.error && <ErrorState message={inactive.error} onRetry={inactive.reload} />}
          {!inactive.loading && !inactive.data?.users.length && (
            <EmptyState icon="✓" title="目前沒有符合條件的使用者" hint="30 天內都有活動，或提醒後已回來登入的使用者不會出現在名單上。" />
          )}

          {/* 桌面：表格 */}
          <div className="hidden overflow-x-auto sm:block">
            <table className="w-full min-w-[720px] text-left text-sm">
              <thead>
                <tr className="border-b border-[#e2e8f0] text-xs text-slate-500">
                  <th className="w-10 py-2"><span className="sr-only">勾選</span></th>
                  <th className="py-2">使用者</th>
                  <th className="py-2">年級／方案</th>
                  <th className="py-2">最後活動</th>
                  <th className="py-2">未登入</th>
                  <th className="py-2">提醒狀態</th>
                  <th className="py-2">旗標</th>
                  <th className="py-2 text-right">操作</th>
                </tr>
              </thead>
              <tbody>
                {inactive.data?.users.map((user) => (
                  <tr key={user.id} className="border-b border-[#e2e8f0] align-top last:border-0">
                    <td className="py-3 pr-2">
                      <input type="checkbox" aria-label={`勾選 ${user.name}`} checked={selectedIds.includes(user.id)} onChange={() => toggleSelect(user.id)} className="mt-1 size-4" />
                    </td>
                    <td className="py-3 pr-2">
                      <p className="font-bold text-[#1e293b]">{user.name}</p>
                      <p className="mt-0.5 break-all font-mono text-xs text-slate-500">{user.novaId}</p>
                      <p className="break-all text-xs text-slate-500">{user.email}</p>
                    </td>
                    <td className="py-3 pr-2">{gradeLabel(user.grade, user.schoolLevel)}<br /><span className="text-xs text-slate-500">{user.tier === "pro" ? "Pro" : "一般"}</span></td>
                    <td className="py-3 pr-2 whitespace-nowrap">{formatTaipeiDateTime(user.lastActivity)}</td>
                    <td className="py-3 pr-2 font-bold tabular-nums">{user.daysInactive} 天</td>
                    <td className="py-3 pr-2 text-xs leading-5 text-slate-600">
                      {user.inactiveReminderCount > 0 ? (
                        <>已提醒 {user.inactiveReminderCount} 次<br />上次：{formatTaipeiDate(user.inactiveFirstNotifiedAt)}{user.daysSinceReminder != null && user.flag === "in-window" ? <><br />剩餘寬限 {7 - user.daysSinceReminder} 天</> : null}</>
                      ) : (
                        "尚未提醒"
                      )}
                      {user.deletionScheduledAt && <><br /><span className="text-amber-700">舊自動排程（已失效）</span></>}
                    </td>
                    <td className="py-3 pr-2"><Badge tone={FLAG_TONE[user.flag]}>{FLAG_LABEL[user.flag]}</Badge></td>
                    <td className="py-3 text-right">
                      <div className="flex flex-wrap justify-end gap-1">
                        <Button size="sm" variant="ghost" onClick={() => { setSelectedIds([user.id]); setAudienceMode("inactive"); document.getElementById("send-zone")?.scrollIntoView({ behavior: "smooth" }); }}>寄提醒</Button>
                        <Link href={user.userUrl} className="focus-ring inline-flex min-h-[36px] items-center rounded-full px-3 py-1.5 text-xs font-extrabold text-[#1e293b] hover:bg-[#f4faf9]">查看</Link>
                        {user.flag === "deletion-candidate" && (
                          <Button size="sm" variant="danger" onClick={() => setDeleteTarget(user)}>刪除</Button>
                        )}
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>

          {/* 手機：卡片 */}
          <div className="space-y-3 sm:hidden">
            {inactive.data?.users.map((user) => (
              <article key={user.id} className={`rounded-2xl border-2 p-4 ${user.flag === "deletion-candidate" ? "border-[#e5484d] bg-[#fff5f5]" : "border-[#e2e8f0] bg-white"}`}>
                <div className="flex items-start justify-between gap-2">
                  <label className="flex min-w-0 items-start gap-2">
                    <input type="checkbox" aria-label={`勾選 ${user.name}`} checked={selectedIds.includes(user.id)} onChange={() => toggleSelect(user.id)} className="mt-1 size-4 shrink-0" />
                    <span className="min-w-0">
                      <span className="block truncate font-bold text-[#1e293b]">{user.name}</span>
                      <span className="mt-0.5 block break-all font-mono text-xs text-slate-500">{user.novaId}</span>
                      <span className="block break-all text-xs text-slate-500">{user.email}</span>
                    </span>
                  </label>
                  <Badge tone={FLAG_TONE[user.flag]}>{FLAG_LABEL[user.flag]}</Badge>
                </div>
                <dl className="mt-3 space-y-1 border-t border-[#e2e8f0] pt-3 text-xs leading-5 text-slate-600">
                  <div className="flex justify-between gap-2"><dt className="text-slate-400">年級／方案</dt><dd className="text-right font-semibold text-[#1e293b]">{gradeLabel(user.grade, user.schoolLevel)}・{user.tier === "pro" ? "Pro" : "一般"}</dd></div>
                  <div className="flex justify-between gap-2"><dt className="text-slate-400">最後活動</dt><dd className="text-right">{formatTaipeiDateTime(user.lastActivity)}</dd></div>
                  <div className="flex justify-between gap-2"><dt className="text-slate-400">未登入天數</dt><dd className="text-right font-bold text-[#1e293b]">{user.daysInactive} 天</dd></div>
                  <div className="flex justify-between gap-2"><dt className="text-slate-400">提醒狀態</dt><dd className="text-right">{user.inactiveReminderCount > 0 ? `已提醒 ${user.inactiveReminderCount} 次・${formatTaipeiDate(user.inactiveFirstNotifiedAt)}${user.daysSinceReminder != null && user.flag === "in-window" ? `・剩 ${7 - user.daysSinceReminder} 天` : ""}` : "尚未提醒"}</dd></div>
                  {user.deletionScheduledAt && <div className="flex justify-between gap-2"><dt className="text-slate-400">舊排程</dt><dd className="text-right text-amber-700">舊自動排程（已失效）</dd></div>}
                </dl>
                {user.flag === "deletion-candidate" && (
                  <p className="mt-3 rounded-xl bg-[#e5484d] px-3 py-2 text-xs font-bold leading-5 text-white">已提醒滿 7 天未回來，是否刪除由你決定——系統不會自動刪除。</p>
                )}
                <div className="mt-3 flex flex-wrap gap-2">
                  <Button size="sm" onClick={() => { setSelectedIds([user.id]); setAudienceMode("inactive"); document.getElementById("send-zone")?.scrollIntoView({ behavior: "smooth" }); }}>寄提醒</Button>
                  <Link href={user.userUrl} className="focus-ring inline-flex min-h-[36px] items-center rounded-full border-2 border-[#1e293b] bg-white px-3 py-1.5 text-xs font-extrabold text-[#1e293b]">查看帳號</Link>
                  {user.flag === "deletion-candidate" && (
                    <Button size="sm" variant="danger" onClick={() => setDeleteTarget(user)}>刪除帳號</Button>
                  )}
                </div>
              </article>
            ))}
          </div>

          <div className="mt-4 flex flex-wrap items-center justify-between gap-2">
            <p className="text-xs text-slate-500">
              共 {inactive.data?.total ?? 0} 人
              {selectedIds.length > 0 ? `・已勾選 ${selectedIds.length} 人` : ""}
            </p>
            <div className="flex flex-wrap gap-2">
              <Button size="sm" variant="outline" onClick={selectAllOnPage}>全選本頁</Button>
              <Button size="sm" variant="outline" onClick={() => setSelectedIds([])} disabled={selectedIds.length === 0}>清除勾選</Button>
              <Button
                size="sm"
                disabled={selectedIds.length === 0}
                onClick={() => {
                  setAudienceMode("inactive");
                  document.getElementById("send-zone")?.scrollIntoView({ behavior: "smooth" });
                  setCategory("send"); toast.push("success", `已選取 ${selectedIds.length} 人，請在寄送區確認後寄出`);
                }}
              >
                寄提醒給已選取（{selectedIds.length}）
              </Button>
              <Button size="sm" variant="ghost" disabled={page <= 1} onClick={() => setPage((p) => Math.max(1, p - 1))}>上一頁</Button>
              <Button size="sm" variant="ghost" disabled={!inactive.data || page * 25 >= inactive.data.total} onClick={() => setPage((p) => p + 1)}>下一頁</Button>
            </div>
          </div>
        </div>
      </section>

      </>)}
      {category==="send" && (<>
      {/* ----------------------------------------------------------- 寄送區 */}
      <section id="send-zone" className="space-y-4 rounded-3xl border border-[#e2e8f0] bg-white p-4 shadow-[0_2px_0_#e2e8f0,0_8px_24px_rgba(30,41,59,0.06)] sm:p-6">
        <div>
          <p className="text-xs font-bold uppercase tracking-[.18em] text-[#0b6fa4]/75">Send</p>
          <h2 className="mt-1 text-xl font-bold">寄送區</h2>
          <p className="mt-1 text-xs leading-5 text-slate-500">選範本、選收件人、看預覽人數，確認後才寄出。大量寄送走背景佇列，單輪最多 400 封，超過的請隔天續寄。</p>
        </div>

        <div className="grid gap-4 lg:grid-cols-2">
          <Card title="信件範本與內容" subtitle="主旨與內文可直接改，改完只影響這次寄送，不會改到範本本身。">
            <Field label="信件範本" required>
              <Select value={selectedTemplateId} onChange={(event) => selectTemplate(event.target.value)}>
                <option value="">請選擇範本…</option>
                {(templatesQuery.data?.templates ?? []).map((template) => (
                  <option key={template.id} value={template.id}>
                    {template.name}（{SCENARIO_LABEL[template.scenario] ?? template.scenario}）
                  </option>
                ))}
              </Select>
            </Field>
            {isRedesignTemplate && (
              <div className="mt-3 space-y-3 rounded-2xl border-2 border-[#0e9f8a] bg-[#f4faf9] p-4">
                <p className="text-sm font-black text-[#0B3D36]">大改版全員信：貼上你產生的 30 天 PRO 體驗連結</p>
                <ol className="list-decimal space-y-1 pl-5 text-xs leading-5 text-slate-600">
                  <li>先在下方「連結產生器」選「Pro 資格」，獎勵數值填 <b>30</b>、「可領人數」填至少等於收件人數（全員信不要填 1，不然只有第一個人領得到）、有效期限選「天」填 30（也可以選分鐘），按「產生連結」。</li>
                  <li>把產生的連結貼到下面欄位，按「檢查連結」確認可領次數夠。</li>
                  <li>收件對象選「全部使用者」，看收件人預覽人數，確認後寄出。每位收件人信裡的領取連結都是逐人的，開信／點連結／登入／領取都會記錄到下方「大改版活動成效」。</li>
                </ol>
                <Field label="會員體驗連結（必填）" hint="貼完整連結或兌換碼都可以；系統會驗證是 PRO 30 天、未過期、可領次數夠，不合格會擋下不寄。">
                  <Input value={experienceLink} onChange={(event) => { setExperienceLink(event.target.value); setExperienceCheck(null); }} placeholder="https://study-nova-psi.vercel.app/profile?tab=pro&coupon=SN-PRO-…" />
                </Field>
                <div className="grid gap-3 sm:grid-cols-2">
                  <Field label="領取截止（選填）" hint="台北時間；留空以兌換碼到期日為準">
                    <Input type="datetime-local" value={claimExpiresAt} onChange={(event) => setClaimExpiresAt(event.target.value)} />
                  </Field>
                  <Field label="成效追蹤天數" hint="寄出後幾天內的登入算「寄信後登入」">
                    <Input type="number" min={1} max={180} value={trackingWindowDays} onChange={(event) => setTrackingWindowDays(event.target.value)} />
                  </Field>
                </div>
                <div className="flex flex-wrap items-center gap-2">
                  <Button size="sm" variant="outline" loading={experienceCheckBusy} onClick={() => void checkExperienceLink()}>檢查連結</Button>
                  <span className="text-xs text-slate-500">目前收件人預覽：{preview ? `${preview.count} 人` : "計算中…"}</span>
                </div>
                {experienceCheck && (
                  <div className={`rounded-xl p-3 text-xs leading-5 ${experienceCheck.ok ? "bg-emerald-50 text-emerald-800" : "bg-rose-50 text-rose-700"}`} role="status">
                    <p className="font-bold">{experienceCheck.ok ? "✓ " : "✕ "}{experienceCheck.message}</p>
                    {experienceCheck.warnings.map((warning) => <p key={warning} className="mt-1 font-bold text-amber-700">⚠ {warning}</p>)}
                  </div>
                )}
              </div>
            )}
            {!hasLoudTemplate && (
              <div className="mt-3 rounded-xl border border-amber-300/25 bg-amber-300/[.07] p-3 text-xs leading-5 text-[#92400e]">
                還沒有「不活躍提醒」範本。
                <Button size="sm" variant="ghost" className="ml-2" loading={templateBusy} onClick={createLoudTemplate}>建立大聲版提醒範本</Button>
              </div>
            )}
            <div className="mt-3 grid gap-3">
              <Field label="主旨"><Input value={emailSubject} onChange={(event) => setEmailSubject(event.target.value)} placeholder="信件主旨" /></Field>
              <Field label="內文"><Textarea value={emailBody} onChange={(event) => setEmailBody(event.target.value)} className="!min-h-[140px]" placeholder="信件內文，可用 {{name}} 等變數；用到的變數會在下方出現對應欄位" /></Field>
              {selectedTemplate && manualFields.length > 0 && (
                <div className="rounded-2xl border border-[#e2e8f0] bg-[#F4FAF9] p-3">
                  <p className="text-xs font-bold text-[#0B3D36]">這個範本要填的欄位</p>
                  <div className="mt-2 grid gap-3 sm:grid-cols-2">
                    {manualFields.map((field) => (
                      <Field key={field.name} label={field.label} required={field.required} hint={field.hint}>
                        <Input
                          type={field.input}
                          min={field.input === "number" ? 1 : undefined}
                          value={emailVariables[field.name] ?? ""}
                          onChange={(event) => setEmailVariables((prev) => ({ ...prev, [field.name]: event.target.value }))}
                          placeholder={field.placeholder}
                        />
                      </Field>
                    ))}
                  </div>
                </div>
              )}
              {selectedTemplate && autoFields.length > 0 && (
                <p className="text-xs leading-5 text-slate-500">
                  自動帶入、不用填：{autoFields.map((field) => field.label).join("、")}。
                </p>
              )}
              <Field label="排程寄送（選填）" hint="留空 = 立即寄送"><Input type="datetime-local" value={sendAt} onChange={(event) => setSendAt(event.target.value)} /></Field>
            </div>
            <div className="mt-3">
              <Field label="寄送管道">
                <Select value={sendChannel} onChange={(event) => setSendChannel(event.target.value as "email" | "notification" | "both")}>
                  <option value="email">只寄 Email</option>
                  <option value="notification">只發站內通知（＋推播）</option>
                  <option value="both">Email＋站內通知都寄</option>
                </Select>
              </Field>
            </div>
            {(sendChannel === "notification" || sendChannel === "both") && (
              <div className="mt-3 grid gap-3 rounded-xl border border-[#e2e8f0] bg-[#F4FAF9] p-3">
                <Field label="通知標題" required><Input value={notifTitle} onChange={(event) => setNotifTitle(event.target.value)} placeholder="站內通知標題（1–160 字）" /></Field>
                <Field label="通知內文"><Textarea value={notifBody} onChange={(event) => setNotifBody(event.target.value)} className="!min-h-[80px]" placeholder="通知內文（≤800 字），留空時用信件內文前 800 字" /></Field>
                <Field label="通知連結"><Input value={notifLink} onChange={(event) => setNotifLink(event.target.value)} placeholder="/dashboard" /></Field>
                <label className="flex items-center gap-2 text-sm">
                  <input type="checkbox" checked={notifPush} onChange={(event) => setNotifPush(event.target.checked)} />
                  同時推播（未設定推播時僅站內通知）
                </label>
              </div>
            )}
            <div className="mt-4 flex flex-wrap gap-2">
              <Button variant="outline" onClick={sendTestToSelf} disabled={!selectedTemplate || !overview.data?.smtpConfigured}>
                寄一封測試信給自己
              </Button>
              {!overview.data?.smtpConfigured && <span className="self-center text-xs text-rose-600">SMTP 未設定，無法寄信</span>}
            </div>
          </Card>

          <Card title="收件對象" subtitle="人數即時計算，寄出前請再看一次抽樣名單。">
            <Field label="收件對象">
              <Select value={audienceMode} onChange={(event) => setAudienceMode(event.target.value as typeof audienceMode)}>
                <option value="all">全部使用者</option>
                <option value="pro">Pro 會員</option>
                <option value="users">一般使用者</option>
                <option value="grade">指定年級（久未登入名單內）</option>
                <option value="specific">指定帳號</option>
                <option value="single">單一 Email</option>
                <option value="inactive">久未登入名單（已勾選／目前篩選）</option>
              </Select>
            </Field>
            {audienceMode === "grade" && (
              <div className="mt-3">
                <Field label="年級" hint="合約裡唯一帶年級的清單就是久未登入名單，所以年級收件人只取自名單內的使用者。">
                  <Select value={gradePick} onChange={(event) => setGradePick(event.target.value)}>
                    {[1, 2, 3, 4, 5, 6].map((g) => <option key={g} value={String(g)}>{GRADE_LABEL[g]}</option>)}
                  </Select>
                </Field>
              </div>
            )}
            {audienceMode === "specific" && (
              <div className="mt-3">
                <div className="flex gap-2">
                  <Input value={specificQuery} onChange={(event) => setSpecificQuery(event.target.value)} placeholder="輸入 Nova ID／Email／姓名搜尋" className="min-w-0 flex-1" />
                  <Button size="sm" variant="outline" onClick={searchSpecific}>加入</Button>
                </div>
                <div className="mt-2 flex flex-wrap gap-2">
                  {specificUsers.map((user) => (
                    <span key={user.id} className="inline-flex items-center gap-1 rounded-full border border-[#e2e8f0] bg-[#F4FAF9] px-3 py-1 text-xs">
                      {user.name}・{user.novaId}
                      <button aria-label={`移除 ${user.name}`} onClick={() => setSpecificUsers((prev) => prev.filter((item) => item.id !== user.id))} className="font-bold text-slate-500">✕</button>
                    </span>
                  ))}
                  {specificUsers.length === 0 && <span className="text-xs text-slate-400">尚未加入任何帳號</span>}
                </div>
              </div>
            )}
            {audienceMode === "single" && (
              <div className="mt-3">
                <div className="flex gap-2">
                  <Input type="email" value={singleEmail} onChange={(event) => setSingleEmail(event.target.value)} placeholder="student@example.com" className="min-w-0 flex-1" />
                  <Button size="sm" variant="outline" onClick={lookupSingleEmail}>查詢帳號</Button>
                </div>
                {singleUser && <p className="mt-2 text-xs text-slate-600">收件人：{singleUser.name}（{singleUser.novaId}）・{singleUser.email}</p>}
                <p className="mt-2 text-xs leading-5 text-slate-500">「寄一封測試信給自己」也是用這裡查到的帳號：輸入你自己的 Email、查詢後再按測試信按鈕。</p>
              </div>
            )}
            {audienceMode === "inactive" && (
              <p className="mt-3 rounded-xl bg-[#F4FAF9] p-3 text-xs leading-5 text-slate-600">
                {selectedIds.length > 0
                  ? `使用名單上已勾選的 ${selectedIds.length} 人。`
                  : `未勾選時，使用目前名單篩選（${FLAG_TABS.find(([key]) => key === flag)?.[1] ?? "全部"}）的全部使用者。`}
              </p>
            )}
            <div className="mt-4 rounded-xl border border-[#e2e8f0] p-3">
              <div className="flex items-center justify-between gap-2">
                <p className="text-sm font-bold">收件人預覽</p>
                <Button size="sm" variant="ghost" onClick={() => void refreshPreview()}>重新計算</Button>
              </div>
              {previewLoading && <Skeleton lines={2} />}
              {!previewLoading && preview && (
                <>
                  <p className="mt-2 text-2xl font-black tabular-nums">{preview.count} <span className="text-sm font-bold text-slate-500">人</span></p>
                  {preview.sample.length > 0 && (
                    <ul className="mt-2 space-y-1 text-xs text-slate-600">
                      {preview.sample.map((user) => <li key={user.id} className="break-all">{user.name}・{user.novaId}・{user.email}</li>)}
                      {preview.count > preview.sample.length && <li className="text-slate-400">…等 {preview.count} 人</li>}
                    </ul>
                  )}
                  {preview.warnings?.map((warning) => <p key={warning} className="mt-2 text-xs font-bold text-amber-700">{warning}</p>)}
                  {!preview.smtpConfigured && sendChannel !== "notification" && (
                    <p className="mt-2 text-xs font-bold text-rose-600">SMTP 未設定，現在寄出會被拒絕，請先設定 Gmail SMTP。</p>
                  )}
                </>
              )}
              {!previewLoading && !preview && <p className="mt-2 text-xs text-slate-400">尚無預覽資料。</p>}
            </div>
            <Button
              full
              className="mt-4"
              disabled={(sendChannel !== "notification" && !overview.data?.smtpConfigured) || (preview?.count ?? 0) === 0}
              onClick={() => setConfirmSend(true)}
            >
              確認並寄出{preview ? `（${preview.count} 人）` : ""}
            </Button>
            {sendResult && (
              <div className="mt-3 space-y-2 rounded-xl border border-teal-300/25 bg-teal-300/[.06] p-3 text-xs leading-5">
                <p className="font-bold text-[#0b6fa4]">{sendResult.message ?? "已排入佇列"}</p>
                <p className="break-all text-slate-500">任務編號：{sendResult.bulkSendId}</p>
                {sendResult.capped && <p className="font-bold text-amber-700">已達 Gmail 單輪上限 400 封，剩餘收件人請明天再從同一任務續寄。</p>}
                <div className="flex flex-wrap gap-2">
                  <Button size="sm" variant="ghost" onClick={() => void fetchBulkStatus(sendResult.bulkSendId)}>查詢任務狀態</Button>
                  <Button size="sm" variant="ghost" onClick={() => showLogsForBulk(sendResult.bulkSendId)}>查看寄送紀錄</Button>
                </div>
              </div>
            )}
            {renderBulkStatusPanel()}
          </Card>
        </div>

        {/* 大聲版即時預覽 */}
        {loudPreview && (
          <Card title="大聲版預覽" subtitle="這就是收件人會看到的樣子：紅色橫幅、大字截止日、登入按鈕。">
            <div className="overflow-hidden rounded-2xl border border-[#e2e8f0]">
              <div className="bg-[#e5484d] px-4 py-4 text-center text-2xl font-black text-white sm:text-3xl">⚠️ 帳號即將刪除</div>
              <div className="space-y-3 bg-white p-4 sm:p-6">
                <p className="text-center text-xl font-black leading-8 text-[#1e293b] sm:text-2xl">請在 {loudPreview.deadlineDate} 前重新登入</p>
                <p className="text-sm leading-7 text-slate-600">
                  {loudPreview.name}，你已經 {loudPreview.days} 天沒有登入 StudyNova（上次活動：{loudPreview.last}）。
                </p>
                <p className="text-sm font-bold leading-7 text-[#1e293b]">
                  如果你在 {loudPreview.deadlineDate} 前沒有回來登入，你的帳號與全部學習資料可能會被永久刪除，且無法復原。是否刪除由 StudyNova 管理員決定。
                </p>
                <div className="pt-1 text-center">
                  <a href={loudPreview.loginLink} className="focus-ring inline-block rounded-full bg-[#e5484d] px-6 py-3 text-base font-black text-white">立即登入，保住我的帳號</a>
                  <p className="mt-2 break-all text-xs text-slate-400">{loudPreview.loginLink}</p>
                </div>
                <p className="text-xs leading-5 text-slate-400">登入後帳號即恢復正常；如有問題請聯絡客服。此信由 StudyNova 系統發送，請勿直接回覆。</p>
              </div>
            </div>
            <p className="mt-3 text-xs leading-5 text-slate-500">
              提醒信寄出成功後，該使用者的提醒紀錄會更新（提醒次數＋1、寬限期重設為新的 7 天）；寄送失敗時不寫提醒紀錄。
            </p>
          </Card>
        )}
      </section>

      </>)}
      {category==="records" && (<>
      {/* ------------------------------------------------- 大改版活動成效 */}
      <section id="campaign-stats" className="space-y-4 rounded-3xl border border-[#e2e8f0] bg-white p-4 shadow-[0_2px_0_#e2e8f0,0_8px_24px_rgba(30,41,59,0.06)] sm:p-6">
        <div className="flex flex-wrap items-start justify-between gap-3">
          <div>
            <p className="text-xs font-bold uppercase tracking-[.18em] text-[#0b6fa4]/75">Campaign results</p>
            <h2 className="mt-1 text-xl font-bold">大改版活動成效</h2>
            <p className="mt-1 max-w-3xl text-xs leading-5 text-slate-500">
              寄出／開信／點連結／寄信後登入／領取 30 天，每個人都有紀錄。開信是信中追蹤圖被載入才算：圖片被擋會低估、部分信箱預載會高估，只能當參考；「寄信後登入」只證明登入時間在寄信之後，不證明是這封信造成的。
            </p>
          </div>
          <Button size="sm" variant="outline" onClick={() => { void campaignsQuery.reload(); void campaignStats.reload(); }}>重新整理成效</Button>
        </div>

        {campaignsQuery.loading && <Skeleton lines={3} />}
        {campaignsQuery.error && <ErrorState message={campaignsQuery.error} onRetry={campaignsQuery.reload} />}
        {!campaignsQuery.loading && !(campaignsQuery.data?.campaigns.length) && (
          <EmptyState icon="✉" title="還沒有大改版活動" hint="用「大改版全員信」範本寄出後，這裡會出現成效統計。" />
        )}

        {(campaignsQuery.data?.campaigns.length ?? 0) > 0 && (
          <div className="grid gap-3 lg:grid-cols-[320px_1fr]">
            <div className="space-y-2">
              {(campaignsQuery.data?.campaigns ?? []).map((campaign) => (
                <button
                  key={campaign.id}
                  type="button"
                  onClick={() => setSelectedCampaignId(campaign.id)}
                  className={`w-full rounded-2xl border-2 p-3 text-left text-xs leading-5 ${selectedCampaignId === campaign.id ? "border-[#0e9f8a] bg-[#f4faf9]" : "border-[#e2e8f0] bg-white"}`}
                >
                  <span className="flex flex-wrap items-center gap-2">
                    <b className="text-sm text-[#1e293b]">{formatTaipeiDateTime(campaign.createdAt)}</b>
                    {campaign.isTest && <Badge tone="gold">測試寄送</Badge>}
                  </span>
                  <span className="mt-1 block text-slate-500">
                    收件 {campaign.totals.recipients}・已寄 {campaign.totals.sent}・開信 {campaign.totals.opened}・點連結 {campaign.totals.clicked}・登入 {campaign.totals.loggedInAfter}・領取 {campaign.totals.claimed}
                  </span>
                  <span className="block text-slate-400">追蹤 {campaign.trackingWindowDays} 天{campaign.linkExpiresAt ? `・領取截止 ${formatTaipeiDate(campaign.linkExpiresAt)}` : ""}</span>
                </button>
              ))}
            </div>

            <div className="min-w-0">
              {!selectedCampaignId && <EmptyState icon="👈" title="選一次寄送看成效" hint="左邊選一筆活動，這裡會顯示總數、比率與逐人名單。" />}
              {selectedCampaignId && campaignStats.loading && <Skeleton lines={5} />}
              {selectedCampaignId && campaignStats.error && <ErrorState message={campaignStats.error} onRetry={campaignStats.reload} />}
              {campaignStats.data && (
                <div className="space-y-4">
                  <div className="grid grid-cols-2 gap-3 sm:grid-cols-4">
                    <Stat label="已寄出" value={`${campaignStats.data.totals.sent}/${campaignStats.data.totals.recipients}`} hint={`寄出率 ${campaignStats.data.rates.sentRate ?? "—"}%・失敗 ${campaignStats.data.totals.failed}`} />
                    <Stat label="已開信（參考）" value={campaignStats.data.totals.opened} hint={`開信率 ${campaignStats.data.rates.openRate ?? "—"}%（以已寄出計）`} />
                    <Stat label="已點領取連結" value={campaignStats.data.totals.clicked} hint={`點擊率 ${campaignStats.data.rates.clickRate ?? "—"}%`} />
                    <Stat label="已領 30 天 PRO" value={campaignStats.data.totals.claimed} hint={`領取率 ${campaignStats.data.rates.claimRate ?? "—"}%・點了有領 ${campaignStats.data.rates.clickToClaimRate ?? "—"}%`} />
                  </div>
                  <p className="text-xs leading-5 text-slate-500">
                    寄信後 {campaignStats.data.campaign.trackingWindowDays} 天內登入：<b>{campaignStats.data.totals.loggedInAfter} 人</b>（{campaignStats.data.rates.loginRate ?? "—"}%，以已寄出計）。逐封寄送紀錄在下方「寄送紀錄」也查得到（kind = mailing_bulk）。
                  </p>
                  <div className="flex flex-wrap gap-2">
                    <Button size="sm" variant="outline" onClick={() => void downloadCampaignCsv(campaignStats.data!.campaign.id)}>匯出 CSV（全部收件人）</Button>
                    {campaignStats.data.campaign.bulkSendId && (
                      <Button size="sm" variant="ghost" onClick={() => showLogsForBulk(campaignStats.data!.campaign.bulkSendId!)}>查看寄送紀錄</Button>
                    )}
                  </div>

                  {/* 桌面：逐人表格 */}
                  <div className="hidden overflow-x-auto sm:block">
                    <table className="w-full min-w-[860px] text-left text-xs">
                      <thead>
                        <tr className="border-b border-[#e2e8f0] text-slate-500">
                          <th className="py-2 pr-2">收件人</th><th className="py-2 pr-2">寄出</th><th className="py-2 pr-2">開信</th>
                          <th className="py-2 pr-2">點連結</th><th className="py-2 pr-2">寄信後登入</th><th className="py-2">領取 30 天</th>
                        </tr>
                      </thead>
                      <tbody>
                        {campaignStats.data.recipients.map((r) => (
                          <tr key={r.id} className="border-b border-[#e2e8f0] align-top last:border-0">
                            <td className="py-2 pr-2"><b>{r.name}</b><span className="block break-all text-slate-500">{r.novaId}・{r.email}</span></td>
                            <td className="py-2 pr-2">{r.sentAt ? formatTaipeiDateTime(r.sentAt) : r.sendStatus === "failed" ? "失敗" : "未寄出"}</td>
                            <td className="py-2 pr-2">{r.openedAt ? `${formatTaipeiDateTime(r.openedAt)}（${r.openCount} 次）` : "—"}</td>
                            <td className="py-2 pr-2">{r.clickedAt ? `${formatTaipeiDateTime(r.clickedAt)}（${r.clickCount} 次）` : "—"}</td>
                            <td className="py-2 pr-2">{r.firstLoginAfterAt ? `${formatTaipeiDateTime(r.firstLoginAfterAt)}（${r.loginCountAfter} 次）` : "—"}</td>
                            <td className="py-2">{r.claimedAt ? <span className="font-bold text-emerald-700">✓ {formatTaipeiDateTime(r.claimedAt)}{r.claimedByNovaId && r.claimedByNovaId !== r.novaId ? `（由 ${r.claimedByNovaId} 領取）` : ""}</span> : "—"}</td>
                          </tr>
                        ))}
                      </tbody>
                    </table>
                  </div>

                  {/* 手機：逐人卡片 */}
                  <div className="space-y-2 sm:hidden">
                    {campaignStats.data.recipients.map((r) => (
                      <article key={r.id} className="rounded-2xl border border-[#e2e8f0] p-3 text-xs leading-5">
                        <p className="font-bold text-[#1e293b]">{r.name} <span className="font-normal text-slate-500">{r.novaId}</span></p>
                        <p className="break-all text-slate-500">{r.email}</p>
                        <dl className="mt-2 space-y-1 text-slate-600">
                          <div className="flex justify-between gap-2"><dt>寄出</dt><dd className="text-right">{r.sentAt ? formatTaipeiDateTime(r.sentAt) : r.sendStatus === "failed" ? "失敗" : "未寄出"}</dd></div>
                          <div className="flex justify-between gap-2"><dt>開信</dt><dd className="text-right">{r.openedAt ? `${formatTaipeiDateTime(r.openedAt)}（${r.openCount}）` : "—"}</dd></div>
                          <div className="flex justify-between gap-2"><dt>點連結</dt><dd className="text-right">{r.clickedAt ? `${formatTaipeiDateTime(r.clickedAt)}（${r.clickCount}）` : "—"}</dd></div>
                          <div className="flex justify-between gap-2"><dt>寄信後登入</dt><dd className="text-right">{r.firstLoginAfterAt ? `${formatTaipeiDateTime(r.firstLoginAfterAt)}（${r.loginCountAfter}）` : "—"}</dd></div>
                          <div className="flex justify-between gap-2"><dt>領取 30 天</dt><dd className="text-right">{r.claimedAt ? `✓ ${formatTaipeiDateTime(r.claimedAt)}` : "—"}</dd></div>
                        </dl>
                      </article>
                    ))}
                  </div>
                  {campaignStats.data.totals.recipients > campaignStats.data.recipients.length && (
                    <p className="text-xs text-slate-400">名單先顯示 {campaignStats.data.recipients.length} 人（共 {campaignStats.data.totals.recipients} 人），全部名單請匯出 CSV。</p>
                  )}
                </div>
              )}
            </div>
          </div>
        )}
      </section>

      </>)}
      {category==="templates" && (<>
      {/* --------------------------------------------------------- 範本管理 */}
      <section className="space-y-4 rounded-3xl border border-[#e2e8f0] bg-white p-4 shadow-[0_2px_0_#e2e8f0,0_8px_24px_rgba(30,41,59,0.06)] sm:p-6">
        <div className="flex flex-wrap items-start justify-between gap-3">
          <div>
            <p className="text-xs font-bold uppercase tracking-[.18em] text-[#0b6fa4]/75">Templates</p>
            <h2 className="mt-1 text-xl font-bold">範本管理</h2>
            <p className="mt-1 text-xs leading-5 text-slate-500">範本支援 {"{{name}}"}、{"{{novaId}}"}、{"{{email}}"}、{"{{daysInactive}}"}、{"{{lastActiveDate}}"}、{"{{deadlineDate}}"}、{"{{loginLink}}"}、{"{{reason}}"} 等變數。</p>
          </div>
          <div className="flex flex-wrap gap-2">
            <Button size="sm" variant="outline" onClick={() => startNewTemplate("general")}>新增範本</Button>
            
          </div>
        </div>
        {templatesQuery.loading && <Skeleton lines={3} />}
        {templatesQuery.error && <ErrorState message={templatesQuery.error} onRetry={templatesQuery.reload} />}
        {!templatesQuery.loading && !(templatesQuery.data?.templates.length) && (
          <EmptyState icon="✉" title="還沒有任何範本" hint="先建立一個範本，或建立大聲版不活躍提醒範本。" />
        )}
        <div className="grid gap-3 lg:grid-cols-2">
          {(templatesQuery.data?.templates ?? []).map((template) => (
            <article key={template.id} className="min-w-0 rounded-2xl border border-[#e2e8f0] p-4">
              <div className="flex flex-wrap items-start justify-between gap-2">
                <div className="min-w-0">
                  <p className="truncate font-bold text-[#1e293b]">{template.name}</p>
                  <p className="mt-0.5 text-xs text-slate-500">{SCENARIO_LABEL[template.scenario] ?? template.scenario}・更新於 {formatTaipeiDate(template.updatedAt)}</p>
                </div>
                <Badge tone={template.scenario === "inactivity_warning" ? "rose" : "muted"}>{SCENARIO_LABEL[template.scenario] ?? template.scenario}</Badge>
              </div>
              <p className="mt-2 break-words text-sm font-semibold leading-6">{template.subject}</p>
              <p className="mt-1 line-clamp-3 whitespace-pre-wrap break-words text-xs leading-5 text-slate-500">{template.body}</p>
              <div className="mt-3 flex flex-wrap gap-2">
                <Button size="sm" variant="outline" onClick={() => { setCategory("send"); selectTemplate(template.id); document.getElementById("send-zone")?.scrollIntoView({ behavior: "smooth" }); }}>用這個寄送</Button>
                <Button size="sm" variant="ghost" loading={previewLoadingId === template.id} onClick={() => void toggleTemplatePreview(template)}>
                  {templatePreviews[template.id] ? "收起預覽" : "預覽"}
                </Button>
                <Button size="sm" variant="ghost" onClick={() => { setTemplateForm({ id: template.id, name: template.name, scenario: template.scenario, subject: template.subject, body: template.body, variables: template.variables.join(", ") }); }}>編輯</Button>
                <Button size="sm" variant="ghost" onClick={() => void deleteTemplate(template.id, template.name)}>刪除</Button>
              </div>
              {templatePreviews[template.id] && (
                <div className="mt-3 min-w-0 rounded-xl border border-[#e2e8f0] bg-[#F4FAF9] p-3">
                  <p className="break-words text-sm font-bold">預覽：{template.name}</p>
                  <p className="mt-2 break-words text-sm font-semibold">主旨：{templatePreviews[template.id].subject}</p>
                  {templatePreviews[template.id].missingVariables.length > 0 && (
                    <p className="mt-1 break-words text-xs font-bold text-amber-700">缺少變數：{templatePreviews[template.id].missingVariables.join("、")}（已保留原文，未靜默刪除）</p>
                  )}
                  <div className="mt-2 max-h-80 min-w-0 overflow-auto rounded-xl border border-[#e2e8f0] bg-white">
                    <div dangerouslySetInnerHTML={{ __html: templatePreviews[template.id].html }} />
                  </div>
                  <p className="mt-2 text-xs leading-5 text-slate-500">範例值預覽（陳小明、42 天未登入）；真正寄出時會帶入收件人自己的資料。</p>
                </div>
              )}
            </article>
          ))}
        </div>

        <Card title={templateForm.id ? "編輯範本" : "新增範本"} subtitle="在主旨／內文寫 {{變數}}，寄送時會自動出現對應欄位">
          <div className="grid gap-3 sm:grid-cols-2">
            <Field label="範本名稱" required><Input value={templateForm.name} onChange={(event) => setTemplateForm({ ...templateForm, name: event.target.value })} placeholder="例如：不活躍提醒（大聲版）" /></Field>
            <Field label="情境">
              <Select value={templateForm.scenario} onChange={(event) => setTemplateForm({ ...templateForm, scenario: event.target.value })}>
                {Object.entries(SCENARIO_LABEL).map(([value, label]) => (
                  <option key={value} value={value}>{label}</option>
                ))}
              </Select>
            </Field>
          </div>
          <div className="mt-3 grid gap-3">
            <Field label="主旨"><Input value={templateForm.subject} onChange={(event) => setTemplateForm({ ...templateForm, subject: event.target.value })} /></Field>
            <Field label="內文"><Textarea value={templateForm.body} onChange={(event) => setTemplateForm({ ...templateForm, body: event.target.value })} className="!min-h-[140px]" /></Field>
            <p className="text-xs leading-5 text-slate-500">
              這個範本用到的變數（依主旨／內文自動判斷，不用手打）：
              {extractTemplateVariables(templateForm.subject, templateForm.body).map((name) => `{{${name}}}`).join("、") || "（目前沒有）"}
              。寄送時只會出現這些變數對應的欄位。
            </p>
          </div>
          <div className="mt-3 flex flex-wrap gap-2">
            <Button onClick={saveTemplate} loading={templateBusy}>{templateForm.id ? "儲存修改" : "建立範本"}</Button>
            {templateForm.id && <Button variant="outline" onClick={() => startNewTemplate("general")}>取消編輯</Button>}
          </div>
        </Card>
      </section>

      {/* --------------------------------------------------------- 文案產生器 */}
      <section className="space-y-4 rounded-3xl border border-[#e2e8f0] bg-white p-4 shadow-[0_2px_0_#e2e8f0,0_8px_24px_rgba(30,41,59,0.06)] sm:p-6">
        <div>
          <p className="text-xs font-bold uppercase tracking-[.18em] text-[#0b6fa4]/75">Copy generator</p>
          <h2 className="mt-1 text-xl font-bold">文案產生器</h2>
          <p className="mt-1 text-xs leading-5 text-slate-500">選情境範本、填變數，產生純文字版與 Email 版文案：複製後貼給使用者，或帶入寄送區直接寄出。</p>
        </div>
        <div className="grid gap-3 sm:grid-cols-2">
          <Field label="範本">
            <Select value={copyTemplateId} onChange={(event) => { setCopyTemplateId(event.target.value); setCopyVariables({}); setCopyResult(null); }}>
              <option value="">請選擇範本…</option>
              {(templatesQuery.data?.templates ?? []).map((template) => (
                <option key={template.id} value={template.id}>{template.name}（{SCENARIO_LABEL[template.scenario] ?? template.scenario}）</option>
              ))}
            </Select>
          </Field>
          <Field label="帶入指定使用者（選填）" hint="有選時，{{name}} 等變數會用該使用者的資料">
            <Select value={singleUser?.id ?? ""} onChange={(event) => {
              const found = specificUsers.find((u) => u.id === event.target.value) ?? (singleUser?.id === event.target.value ? singleUser : null);
              if (found) setSingleUser(found);
            }}>
              <option value="">用範例值</option>
              {singleUser && <option value={singleUser.id}>{singleUser.name}・{singleUser.novaId}</option>}
              {specificUsers.filter((u) => u.id !== singleUser?.id).map((u) => <option key={u.id} value={u.id}>{u.name}・{u.novaId}</option>)}
            </Select>
          </Field>
        </div>
        {copyTemplate && copyFields.length > 0 && (
          <div className="grid gap-3 sm:grid-cols-2">
            {copyFields.map((field) => (
              <Field key={field.name} label={field.label} required={field.required} hint={field.hint}>
                <Input
                  type={field.input}
                  min={field.input === "number" ? 1 : undefined}
                  value={copyVariables[field.name] ?? ""}
                  onChange={(event) => setCopyVariables((prev) => ({ ...prev, [field.name]: event.target.value }))}
                  placeholder={field.placeholder}
                />
              </Field>
            ))}
          </div>
        )}
        <div className="flex flex-wrap gap-2">
          <Button onClick={runCopyGenerate} disabled={!copyTemplate}>產生文案</Button>
          <Button variant="outline" onClick={bringCopyToComposer} disabled={!copyTemplate}>帶入寄送區寄出</Button>
        </div>
        {copyResult && (
          <div className="grid gap-3 lg:grid-cols-2">
            <div className="min-w-0 rounded-2xl border border-[#e2e8f0] p-4">
              <div className="flex items-center justify-between gap-2">
                <p className="text-sm font-bold">純文字版</p>
                <Button size="sm" variant="ghost" onClick={() => void copyText(`${copyResult.subject}\n\n${copyResult.body}`, toast, "已複製純文字版")}>複製純文字版</Button>
              </div>
              <pre className="mt-2 max-h-80 overflow-auto whitespace-pre-wrap break-words rounded-xl bg-[#f1f5f9] p-3 text-xs leading-6 text-slate-600">{copyResult.subject}{"\n\n"}{copyResult.body}</pre>
            </div>
            <div className="min-w-0 rounded-2xl border border-[#e2e8f0] p-4">
              <div className="flex items-center justify-between gap-2">
                <p className="text-sm font-bold">Email 版</p>
                <Button size="sm" variant="ghost" onClick={() => void copyText(copyResult.html, toast, "已複製 Email 版 HTML")}>複製 Email 版</Button>
              </div>
              {copyResult.html
                ? <div className="mt-2 max-h-80 overflow-auto rounded-xl border border-[#e2e8f0]"><div dangerouslySetInnerHTML={{ __html: copyResult.html }} /></div>
                : <p className="mt-2 text-xs text-slate-400">此範本沒有 Email 版 HTML，請用純文字版。</p>}
            </div>
          </div>
        )}
      </section>

      </>)}
      {category==="links" && (<>
      {/* 連結產生器（去重後唯一入口） */}
      <section className="space-y-4 rounded-3xl border border-[#e2e8f0] bg-white p-4 shadow-[0_2px_0_#e2e8f0,0_8px_24px_rgba(30,41,59,0.06)] sm:p-6">
        <div>
          <p className="text-xs font-bold uppercase tracking-[.18em] text-[#0b6fa4]/75">Admin tools</p>
          <h2 className="mt-1 text-xl font-bold">連結產生器</h2>
          <p className="mt-1 text-xs leading-5 text-slate-500">所有連結只在這裡產生：先選對象（全部人或指定對象），再選分類。紀錄統一在「紀錄與成效」查看，不再重複顯示。</p>
        </div>

        <Card title="連結產生器" subtitle="產生 Pro、Nova、申訴與測試員相關的限時連結。">
            {linkIsReward && (
              <Field label="對象" hint="全部人：任何人可用；指定對象：填 Email。可領人數照你填的數字，不會被改成 1。">
                <Select value={linkAudience} onChange={(event)=>setLinkAudience(event.target.value as "all"|"specific")}>
                  <option value="specific">指定對象（填 Email）</option>
                  <option value="all">全部人（公開連結）</option>
                </Select>
              </Field>
            )}
            <div className="mt-3 grid gap-3 sm:grid-cols-2">
              <Field label="連結分類">
                <Select value={linkForm.kind} onChange={(event) => setLinkForm({ ...linkForm, kind: event.target.value })}>
                  <option value="password_reset">密碼重設</option>
                  <option value="appeal">帳號申訴</option>
                  <option value="reactivate">帳號重新啟動</option>
                  <option value="pro_reward">Pro 資格</option>
                  <option value="nova_reward">Nova 獎勵</option>
                  <option value="tester_approved">測試員通過</option>
                  <option value="tester_rejected">測試員不通過</option>
                </Select>
              </Field>
              {!linkIsFixedEntry && (
                <Field label="有效期限" hint={linkForm.expiresUnit === "days" ? `= ${Number(linkForm.expiresValue || 0) * 1440} 分鐘（最多 90 天）` : "最少 10 分鐘；也可以切換成天"}>
                  <div className="flex gap-2"><Input type="number" min={1} value={linkForm.expiresValue} onChange={(event) => setLinkForm({ ...linkForm, expiresValue: event.target.value })} /><Select value={linkForm.expiresUnit} onChange={(event) => setLinkForm({ ...linkForm, expiresUnit: event.target.value as "minutes" | "days" })}><option value="days">天</option><option value="minutes">分鐘</option></Select></div>
                </Field>
              )}
            </div>
            <div className="mt-3 grid gap-3 sm:grid-cols-2">
              {(linkNeedsEmail || (linkIsReward && linkAudience === "specific")) && (
                <Field label="使用者 Email" required><Input type="email" value={linkForm.email} onChange={(event) => setLinkForm({ ...linkForm, email: event.target.value })} placeholder="student@example.com" /></Field>
              )}
              {linkIsReward && (
                <>
                  <Field label={linkForm.kind === "pro_reward" ? "Pro 資格天數" : "Nova 點數"} required><Input type="number" min={1} value={linkForm.value} onChange={(event) => setLinkForm({ ...linkForm, value: event.target.value })} /></Field>
                  <Field label="可領人數" hint="單人獎勵填 1；大改版全員信填至少等於收件人數"><Input type="number" min={1} max={100000} value={linkForm.maxRedemptions} onChange={(event) => setLinkForm({ ...linkForm, maxRedemptions: event.target.value })} /></Field>
                </>
              )}
            </div>
            <div className="mt-3"><Field label="原因"><Input value={linkForm.reason} onChange={(event) => setLinkForm({ ...linkForm, reason: event.target.value })} placeholder="例如：申訴審核通過" /></Field></div>
            <Button className="mt-3" onClick={async () => { try { if ((linkNeedsEmail || (linkIsReward && linkAudience === "specific")) && !linkForm.email.trim()) throw new Error("請先填使用者 Email"); const expiresMinutes = Math.round(Number(linkForm.expiresValue) * (linkForm.expiresUnit === "days" ? 1440 : 1)); if (!Number.isFinite(expiresMinutes) || expiresMinutes < 10 || expiresMinutes > 129600) throw new Error(`有效期限不對：你填 ${linkForm.expiresValue} ${linkForm.expiresUnit === "days" ? "天" : "分鐘"}（=${expiresMinutes} 分鐘），請填 10 分鐘到 90 天之間。`); const maxRedemptions = Math.floor(Number(linkForm.maxRedemptions)); if (!Number.isFinite(maxRedemptions) || maxRedemptions < 1) throw new Error("可領人數請填 1 以上的數字。"); const result = await apiPost<{ link: string; code?: string; label: string; expiresAt?: string | null; maxRedemptions?: number; customerMessage: string }>("/admin/action-links", { kind: linkForm.kind, email: linkNeedsEmail || (linkIsReward && linkAudience === "specific") ? (linkForm.email || undefined) : undefined, ...(linkIsReward ? { value: Number(linkForm.value), maxRedemptions } : {}), expiresMinutes, reason: linkForm.reason || undefined, baseUrl: window.location.origin }); setLinkResult(result); toast.push("success", `已產生${result.label}`); } catch (error) { toast.push("error", errorMessage(error)); } }}>產生連結</Button>
            {linkResult && <div className="mt-3 space-y-2 rounded-xl border border-teal-300/25 bg-teal-300/[.06] p-3 text-xs"><b className="text-[#0b6fa4]">{linkResult.label}</b><Input readOnly value={linkResult.link} /><Button size="sm" variant="ghost" onClick={() => void copyText(linkResult.link, toast, "已複製連結")}>複製連結</Button>{linkResult.code && <p className="break-all text-slate-500">兌換碼：{linkResult.code}</p>}{linkResult.maxRedemptions != null && <p className="font-bold text-[#0B3D36]">可領人數：{linkResult.maxRedemptions} 人</p>}{linkResult.expiresAt && <p className="text-slate-500">有效期限：{formatTaipeiDateTime(linkResult.expiresAt)}</p>}<pre className="whitespace-pre-wrap break-all rounded-lg bg-[#f1f5f9] p-2 text-slate-500">{linkResult.customerMessage}</pre></div>}
        </Card>

        <Card title="單封帳號通知信（指定對象）" subtitle="單封帳號通知信：指定 Email 寄送，適合測試或個別處理。">
          <div className="grid gap-3 sm:grid-cols-2">
            <Field label="收件 Email"><Input type="email" value={emailForm.to} onChange={(event) => setEmailForm({ ...emailForm, to: event.target.value })} /></Field>
            <Field label="使用者名稱"><Input value={emailForm.displayName} onChange={(event) => setEmailForm({ ...emailForm, displayName: event.target.value })} /></Field>
            <Field label="信件類型">
              <Select value={emailForm.kind} onChange={(event) => setEmailForm({ ...emailForm, kind: event.target.value })}>
                <option value="reactivate">帳號重新啟動</option>
                <option value="password_reset">密碼重設</option>
                <option value="pro_reward">Pro／獎勵資格</option>
                <option value="inactivity_warning">不活躍提醒（手動單封）</option>
              </Select>
            </Field>
            <Field
              label={emailForm.kind === "password_reset" ? "重設密碼連結" : emailForm.kind === "pro_reward" ? "啟用 Pro 連結" : emailForm.kind === "inactivity_warning" ? "登入連結（選填，留空用登入頁）" : "重新啟動連結"}
              required={emailForm.kind !== "inactivity_warning"}
            >
              <Input type="url" value={emailForm.link} onChange={(event) => setEmailForm({ ...emailForm, link: event.target.value })} placeholder={loginPageLink} />
            </Field>
            {(emailForm.kind === "password_reset" || emailForm.kind === "pro_reward") && (
              <Field label="有效期限說明（選填）" hint="會寫進信裡，例如：60 分鐘內有效">
                <Input value={emailForm.expiresText} onChange={(event) => setEmailForm({ ...emailForm, expiresText: event.target.value })} placeholder="例如：60 分鐘內有效" />
              </Field>
            )}
          </div>
          <Field label="補充內容（選填）"><Textarea value={emailForm.note} onChange={(event) => setEmailForm({ ...emailForm, note: event.target.value })} className="!min-h-[80px]" /></Field>
          <Button className="mt-3" onClick={async () => { try { const result = await apiPost<{ sent: boolean; reason?: string; customerMessage: string }>("/admin/account-emails", emailForm); setEmailResult(result.customerMessage); toast.push("success", result.sent ? "已寄出品牌通知信" : `模板已建立；${result.reason ?? "尚未寄出"}`); } catch (error) { toast.push("error", errorMessage(error)); } }}>產生並寄送信件</Button>
          {emailResult && <pre className="mt-3 whitespace-pre-wrap break-all rounded-xl bg-[#f1f5f9] p-3 text-xs leading-6 text-slate-500">{emailResult}</pre>}
        </Card>

        <Card title="常用連結快速複製" subtitle="邀請、公告、題庫與登入頁連結，一鍵複製貼給使用者。">
          <div className="grid gap-3 sm:grid-cols-2">
            <Field label="我的邀請連結" hint="好友用此連結註冊，獎勵於好友開始使用後發放">
              <div className="flex gap-2">
                <Input readOnly value={inviteLink || "載入中…"} className="min-w-0 flex-1" />
                <Button size="sm" variant="ghost" disabled={!inviteLink} onClick={() => void copyText(inviteLink, toast, "已複製邀請連結")}>複製</Button>
              </div>
            </Field>
            <Field label="登入頁連結" hint="提醒信裡的登入連結就是這個">
              <div className="flex gap-2">
                <Input readOnly value={loginPageLink} className="min-w-0 flex-1" />
                <Button size="sm" variant="ghost" onClick={() => void copyText(loginPageLink, toast, "已複製登入頁連結")}>複製</Button>
              </div>
            </Field>
            <Field label="題庫連結" hint="依年級與學期產生題庫頁連結">
              <div className="flex flex-wrap gap-2">
                <Select value={paperGrade} onChange={(event) => setPaperGrade(event.target.value)}><option value="1">國一</option><option value="2">國二</option><option value="3">國三</option><option value="4">高一</option><option value="5">高二</option><option value="6">高三</option></Select>
                <Select value={paperSemester} onChange={(event) => setPaperSemester(event.target.value)}><option value="1">上學期</option><option value="2">下學期</option></Select>
                <Input readOnly value={paperLink} className="min-w-0 flex-1" />
                <Button size="sm" variant="ghost" onClick={() => void copyText(paperLink, toast, "已複製題庫連結")}>複製</Button>
              </div>
            </Field>
            <Field label="公告連結" hint="公告本身的連結（預設為儀表板）">
              <div className="space-y-2">
                {(announcements.data?.announcements ?? []).slice(0, 5).map((item) => (
                  <div key={item.id} className="flex items-center gap-2">
                    <span className="min-w-0 flex-1 truncate text-xs">{item.title}</span>
                    <Button size="sm" variant="ghost" onClick={() => void copyText(`${origin}${item.link}`, toast, "已複製公告連結")}>複製連結</Button>
                  </div>
                ))}
                {!announcements.data?.announcements.length && <span className="text-xs text-slate-400">尚無公告</span>}
              </div>
            </Field>
          </div>
        </Card>
      </section>

      </>)}
      {category==="records" && (<>
      {/* ----------------------------------------------------------- 寄送紀錄 */}
      <section id="send-logs" className="space-y-4 rounded-3xl border border-[#e2e8f0] bg-white p-4 shadow-[0_2px_0_#e2e8f0,0_8px_24px_rgba(30,41,59,0.06)] sm:p-6">
        <div>
          <p className="text-xs font-bold uppercase tracking-[.18em] text-[#0b6fa4]/75">Send logs</p>
          <h2 className="mt-1 text-xl font-bold">寄送紀錄</h2>
          <p className="mt-1 text-xs leading-5 text-slate-500">所有信都在這裡：系統自動寄的（驗證碼、重設密碼、排程公告等）與你手動寄的都會記錄，成功失敗都看得到。依來源、種類、任務編號或收件 Email 篩選。</p>
        </div>
        <div className="grid gap-3 sm:grid-cols-[1fr_1fr_1fr_1fr_auto] sm:items-end">
          <Field label="來源">
            <Select value={logOrigin} onChange={(event) => setLogOrigin(event.target.value)}>
              <option value="">全部（自動＋手動）</option>
              <option value="automatic">自動寄出</option>
              <option value="manual">手動寄出</option>
            </Select>
          </Field>
          <Field label="種類">
            <Select value={logKind} onChange={(event) => setLogKind(event.target.value)}>
              <option value="">全部</option>
              {Object.entries(EMAIL_KIND_LABEL).map(([value, label]) => (
                <option key={value} value={value}>{label}</option>
              ))}
            </Select>
          </Field>
          <Field label="任務編號"><Input value={logBulkId} onChange={(event) => setLogBulkId(event.target.value)} placeholder="mailing bulk-send id" /></Field>
          <Field label="收件 Email（片段）"><Input value={logRecipient} onChange={(event) => setLogRecipient(event.target.value)} placeholder="例如：@example.com" /></Field>
          <Button onClick={() => setLogQuery({ kind: logKind, origin: logOrigin, bulkId: logBulkId.trim(), recipient: logRecipient.trim() })}>查詢紀錄</Button>
        </div>
        {filteredLogs.loading && <Skeleton lines={3} />}
        {filteredLogs.error && <ErrorState message={filteredLogs.error} onRetry={filteredLogs.reload} />}
        {filteredLogs.data && (
          <div className="grid grid-cols-1 gap-3 lg:grid-cols-2">
            <div className="min-w-0 space-y-2">
              <p className="text-sm font-semibold">郵件訊息（{filteredLogs.data.emails.length}）</p>
              {filteredLogs.data.emails.map((item) => (
                <details key={String(item.id)} className="rounded-xl border border-[#e2e8f0] bg-white p-3 text-xs">
                  <summary className="cursor-pointer break-all"><b>{String(item.status)}</b>・{String(item.recipient)}・{String(item.subject)}</summary>
                  <pre className="mt-2 max-h-64 overflow-auto whitespace-pre-wrap break-all text-slate-500">{JSON.stringify(item, null, 2)}</pre>
                </details>
              ))}
              {!filteredLogs.data.emails.length && <EmptyState icon="◇" title="沒有符合條件的郵件紀錄" />}
            </div>
            <div className="min-w-0 space-y-2">
              <p className="text-sm font-semibold">產生的連結（{filteredLogs.data.links.length}）</p>
              {filteredLogs.data.links.map((item) => (
                <details key={String(item.id)} className="rounded-xl border border-[#e2e8f0] bg-white p-3 text-xs">
                  <summary className="cursor-pointer break-all"><b>{String(item.kind)}</b>・{String(item.recipient || "未指定收件人")}・{formatTaipeiDateTime(String(item.createdAt))}</summary>
                  <pre className="mt-2 whitespace-pre-wrap break-all text-slate-500">{JSON.stringify(item, null, 2)}</pre>
                </details>
              ))}
              {!filteredLogs.data.links.length && <EmptyState icon="◇" title="沒有符合條件的連結紀錄" />}
            </div>
          </div>
        )}
        <div className="rounded-2xl border border-[#e2e8f0] p-4">
          <p className="text-sm font-bold">最近的大量寄送任務</p>
          <div className="mt-2 flex flex-wrap gap-2">
            <Input value={bulkLookupId} onChange={(event) => setBulkLookupId(event.target.value)} placeholder="輸入任務編號查詢狀態" className="min-w-0 flex-1" />
            <Button size="sm" variant="outline" disabled={!bulkLookupId.trim()} onClick={() => void fetchBulkStatus(bulkLookupId.trim())}>查詢狀態</Button>
          </div>
          <ul className="mt-3 space-y-2 text-xs leading-5">
            {(overview.data?.recentBulkSends ?? []).map((send) => (
              <li key={send.id} className="flex flex-wrap items-center justify-between gap-2 rounded-xl bg-[#F4FAF9] px-3 py-2">
                <span className="min-w-0 break-all">
                  <b>{SCENARIO_LABEL[send.scenario] ?? send.scenario}</b>・{send.channel}・{bulkSendStatusLabel(send.status)}・共 {send.total} 人・已寄 {send.sent}・失敗 {send.failed}
                  <span className="block text-slate-400">{formatTaipeiDateTime(send.createdAt)}</span>
                </span>
                <Button size="sm" variant="ghost" onClick={() => void fetchBulkStatus(send.id)}>狀態</Button>
              </li>
            ))}
            {!(overview.data?.recentBulkSends?.length) && <li className="text-slate-400">尚無大量寄送任務。</li>}
          </ul>
          {renderBulkStatusPanel()}
        </div>
      </section>

      </>)}
      {/* ------------------------------------------------------------- Modals */}
      <Modal open={confirmSend} onClose={() => setConfirmSend(false)} title="確認寄出">
        <div className="space-y-3 text-sm leading-7">
          <p>
            收件人：<b>{preview ? `${preview.count} 人` : "計算中…"}</b>
            {audienceMode === "grade" && `（${GRADE_LABEL[Number(gradePick)]}，久未登入名單內）`}
            {audienceMode === "inactive" && selectedIds.length > 0 && `（名單已勾選 ${selectedIds.length} 人）`}
          </p>
          <p>管道：<b>{sendChannel === "email" ? "只寄 Email" : sendChannel === "notification" ? "只發站內通知（＋推播）" : "Email＋站內通知都寄"}</b></p>
          {sendChannel !== "notification" && (
            <>
              <p>範本：<b>{selectedTemplate?.name ?? "未選擇"}</b></p>
              <p className="break-words">主旨：<b>{emailSubject || "（未填）"}</b></p>
              {isRedesignTemplate && <p className="break-all">體驗連結：<b>{experienceLink.trim() || "（未貼上，不能寄）"}</b>{claimExpiresAt ? `・領取截止 ${claimExpiresAt.replace("T", " ")}（台北時間）` : ""}・成效追蹤 {trackingWindowDays || 30} 天</p>}
              {sendAt && <p>排程：<b>{sendAt}（台北時間）</b></p>}
            </>
          )}
          {(sendChannel === "notification" || sendChannel === "both") && <p>通知標題：<b>{notifTitle.trim() || emailSubject || "（未填）"}</b></p>}
          <p className="rounded-xl bg-amber-300/[.07] p-3 text-xs leading-5 text-[#92400e]">
            寄出後無法收回。大量寄送單輪最多 400 封 Email，超過的收件人不會寄出，請隔天從同一任務續寄。
            不活躍提醒信寄出成功後，收件人的提醒紀錄會更新（提醒次數＋1、寬限期重設為新的 7 天）。
          </p>
          <div className="flex flex-wrap justify-end gap-2">
            <Button variant="ghost" onClick={() => setConfirmSend(false)}>取消</Button>
            <Button onClick={() => void submitSend()} disabled={(sendChannel !== "notification" && !overview.data?.smtpConfigured) || (preview?.count ?? 0) === 0 || (isRedesignTemplate && sendChannel !== "notification" && !experienceLink.trim())}>
              確認寄出
            </Button>
          </div>
        </div>
      </Modal>

      {deleteTarget && (
        <Modal open={Boolean(deleteTarget)} onClose={() => setDeleteTarget(null)} title={`刪除 ${deleteTarget.name} 的帳號？`}>
          <div className="space-y-3 text-sm leading-7">
            <p>這會呼叫既有的會員管理刪除流程（永久刪除帳號與全部資料，無法復原）。是否刪除由你決定；系統不會自動刪除。</p>
            <Field label="刪除原因" required><Input value={deleteReason} onChange={(event) => setDeleteReason(event.target.value)} /></Field>
            <div className="flex flex-wrap justify-end gap-2">
              <Button variant="ghost" onClick={() => setDeleteTarget(null)}>取消</Button>
              <Button variant="danger" onClick={async () => {
                try {
                  const result = await apiPost<{ results: Array<{ userId: string; ok: boolean; detail: string }> }>("/admin/users/bulk", {
                    userIds: [deleteTarget.id],
                    action: "delete_account",
                    reason: deleteReason,
                  });
                  const item = result.results[0];
                  if (item?.ok) {
                    toast.push("success", `已刪除 ${deleteTarget.name} 的帳號`);
                    setDeleteTarget(null);
                    await inactive.reload();
                    await overview.reload();
                  } else {
                    toast.push("error", item?.detail ?? "刪除失敗");
                  }
                } catch (error) {
                  toast.push("error", errorMessage(error));
                }
              }}>確認刪除</Button>
            </div>
          </div>
        </Modal>
      )}
    </div>
  );
}
