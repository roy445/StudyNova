"use client";

import Link from "next/link";
import { Suspense, useEffect, useRef, useState } from "react";
import { useSearchParams } from "next/navigation";
import { UserAvatar } from "@/components/UserAvatar";
import { CosmeticName, TitleBadge } from "@/components/CosmeticName";
import { Badge, Button, Card, EmptyState, Field, Input, Progress, Select, Skeleton, Stat, Tabs, Textarea, useToast } from "@/components/ui";
import { apiDelete, apiGet, apiPatch, apiPost, errorMessage, shareContent, useApi } from "@/lib/api";
import { computeTotalUsage, isAiQuotaFeature } from "@/lib/plan-limit-text";
import { NovaCostNotice, confirmNovaSpend } from "@/components/NovaCostNotice";
import { prepareAvatarImage, verifyAvatarImageLoads } from "@/lib/avatar-upload";
import { PRO_RIGHTS } from "@/lib/pro-rights";
import { deniedPermissionMessage, describePushError, enablePushNotifications, getThisDevicePushSubscribed, withTimeout } from "@/lib/push-enable";
import { isAppleMobile, isStandaloneDisplay } from "@/lib/pwa-install";

type Novi = {
  profile: { name: string; level: number; xp: number; skin: string; core: string; effect: string; float: string; voice: string; title: string; badge: string; frame: string } | null;
  levels: Array<{ level: number; name: string; requiredXp: number; upgradeCostNova: number; ability: string; aura: string }>;
  nextLevel: { level: number; name: string; requiredXp: number; upgradeCostNova: number; ability: string } | null;
  items: Array<{ id: string; code: string; name: string; category: string; priceNova: number; description: string; requiredLevel: number; proOnly: boolean; owned: boolean; enabled?: boolean }>;
  shopEnabled: boolean;
  balance: number;
  isPro: boolean;
};

function ProfileInner() {
  const toast = useToast();
  const params = useSearchParams();
  // The gift box tab was removed (gift events now pop up on login /
  // online, and a notification is sent at publish time); an old
  // ?tab=giftbox link falls back to the profile tab.
  // 設定依用途分類；舊 ?tab=pass 連結自動改到 PRO 權限。
  const [tab, setTab] = useState(() => {
    const t = params.get("tab") ?? "account";
    const mapped = t === "pass" ? "pro" : t === "profile" ? "account" : t;
    return ["account", "learning", "security", "nova", "pro"].includes(mapped) ? mapped : "account";
  });
  const [proObtained, setProObtained] = useState(() => params.get("obtained") === "1");
  const me = useApi<{ user: { userId: string; novaId: string; displayName: string; avatarSeed: string; email: string; role: string; isPro: boolean; proExpiresAt: string | null; avatarChoice: string; equippedFrameCode: string | null; equippedTitleCode?: string | null; equippedNameStyleCode?: string | null }; settings: Record<string, unknown> | null; nova: number }>("/auth/me");
  const novi = useApi<Novi>("/novi");
  const nova = useApi<{ account: { balance: number; lifetimeEarned: number; lifetimeSpent: number }; ledger: Array<{ id: string; amount: number; reason: string; createdAt: string; balanceAfter: number }>; xp: Array<{ id: string; amount: number; reason: string; createdAt: string }> }>("/nova");
  const membership = useApi<{ membership: { tier: string; expiresAt: string | null } | null; isPro: boolean; quotas: Array<{ feature: string; label: string; used: number; limit: number; unlimited: boolean; proOnly: boolean }>; comparison: Array<{ feature: string; label: string; free: number; pro: number; proOnly: boolean }>; history: Array<{ id: string; action: string; days: number; reason: string; createdAt: string }> }>("/membership");
  const renewal = useApi<{ membership: { expiresAt: string | null } | null; isPro: boolean; daysRemaining: number | null; request: { wantsRenewal: boolean; reason: string; requestedFeatures: string[]; otherFeedback: string } | null }>("/membership/renewal");
  const proPlans = useApi<{ enabled: boolean; plans: Array<{ id: string; days: number; priceNova: number }> }>("/membership/pro-exchange-plans");
  const push = useApi<{ configured: boolean; publicKey: string; subscriptions: number }>("/push/config");
  const settings = useApi<{ settings: Record<string, unknown> }>("/account/settings");

  const [displayName, setDisplayName] = useState("");
  const [avatarBusy, setAvatarBusy] = useState(false);
  const [avatarSeedOverride, setAvatarSeedOverride] = useState<string | null>(null);
  const [avatarLoadError, setAvatarLoadError] = useState<string | null>(null);
  const effectiveAvatarSeed = avatarSeedOverride ?? me.data?.user.avatarSeed;
  const avatarInput = useRef<HTMLInputElement>(null);
  const [coupon, setCoupon] = useState("");
  const [renewalReason, setRenewalReason] = useState("");
  const [renewalFeedback, setRenewalFeedback] = useState("");
  const [renewalFeatures, setRenewalFeatures] = useState("");
  const [renewalWants, setRenewalWants] = useState<boolean | null>(null);
  const renewalInitialized = useRef(false);
  // 表單先帶入已送出的意願；之後只改本機狀態，按送出才真的 POST，
  // 不會選了下拉就立刻送出、也不會用空值蓋掉先前填的理由。
  useEffect(() => {
    if (renewalInitialized.current || !renewal.data) return;
    renewalInitialized.current = true;
    const request = renewal.data.request;
    setRenewalWants(request?.wantsRenewal ?? true);
    if (request) {
      setRenewalReason(request.reason ?? "");
      setRenewalFeedback(request.otherFeedback ?? "");
      setRenewalFeatures((request.requestedFeatures ?? []).join("、"));
    }
  }, [renewal.data]);
  const autoRedeemed = useRef(false);

  useEffect(() => {
    const token = params.get("proActivation");
    if (!token || autoRedeemed.current) return;
    autoRedeemed.current = true;
    void apiPost("/membership/pro-activation/redeem", { token }).then(() => { setTab("pro"); setProObtained(true); toast.push("success", "Nova Pro 3 天已啟用"); void Promise.all([membership.reload(), renewal.reload(), me.reload()]); }).catch((err) => toast.push("error", errorMessage(err)));
  }, [params, toast, membership, renewal, me]);
  const [pwd, setPwd] = useState({ current: "", next: "" });
  const [pushStep, setPushStep] = useState<string | null>(null);
  const [pushError, setPushError] = useState<string | null>(null);
  const [pushPermission, setPushPermission] = useState<string | null>(() => (typeof window !== "undefined" && "Notification" in window ? Notification.permission : null));
  const [pushNeedsHomeScreen] = useState(() => typeof window !== "undefined" && isAppleMobile(navigator.userAgent) && !isStandaloneDisplay());
  // 這台裝置本機有沒有訂閱（null = 查不到）。舊版只看帳號在所有裝置的
  // 訂閱總數，別台開過就顯示「已開啟」，這台其實收不到通知。
  const [pushThisDevice, setPushThisDevice] = useState<boolean | null>(null);
  useEffect(() => {
    let cancelled = false;
    const refresh = () => {
      if ("Notification" in window) setPushPermission(Notification.permission);
      void getThisDevicePushSubscribed().then((value) => { if (!cancelled) setPushThisDevice(value); });
    };
    refresh();
    window.addEventListener("focus", refresh);
    document.addEventListener("visibilitychange", refresh);
    return () => { cancelled = true; window.removeEventListener("focus", refresh); document.removeEventListener("visibilitychange", refresh); };
  }, []);

  const profile = novi.data?.profile;

  useEffect(() => {
    const linkedCoupon = params.get("coupon");
    if (!linkedCoupon || autoRedeemed.current) return;
    autoRedeemed.current = true;
    setCoupon(linkedCoupon.toUpperCase());
    void apiPost<{ kind: string; value: number }>("/coupons/redeem", { code: linkedCoupon }).then(async (res) => {
      if (res.kind === "pro") { setTab("pro"); setProObtained(true); }
      toast.push("success", `連結兌換成功：${res.kind === "pro" ? `Nova Pro ${res.value} 天` : `${res.value} ${res.kind.toUpperCase()}`}`);
      await Promise.all([nova.reload(), membership.reload(), me.reload()]);
    }).catch((err) => toast.push("error", errorMessage(err)));
  }, [params, toast, nova, membership, me]);

  async function uploadAvatar(file: File) {
    setAvatarBusy(true)
    try {
      const prepared = await prepareAvatarImage(file)
      const form = new FormData()
      form.append("file", prepared.blob, prepared.filename)
      const res = await apiPost<{ avatarSeed: string; avatarUrl?: string }>("/account/avatar", form)
      setAvatarSeedOverride(res.avatarSeed)
      setAvatarLoadError(null)
      if (res.avatarUrl) await verifyAvatarImageLoads(res.avatarUrl)
      await me.reload()
      toast.push("success", "個人頭像已更新；其他 StudyNova 使用者也能看到。")
    } catch (err) {
      toast.push("error", errorMessage(err))
    } finally {
      setAvatarBusy(false)
    }
  }

  function enablePush() {
    setPushError(null);
    setPushStep("正在開啟通知…");
    // 點擊當下直接呼叫共用流程：先要權限、才讀伺服器設定。
    // 先 await 網路請求會讓 Safari 的權限詢問視窗不跳出（見 lib/push-enable）。
    enablePushNotifications({
      cachedConfig: push.data,
      loadConfig: () => apiGet<{ configured: boolean; publicKey: string; subscriptions: number }>("/push/config", { fresh: true }),
      saveSubscription: (subscription) => apiPost("/push/subscribe", subscription),
      onStep: setPushStep,
    }).then(async () => {
      if ("Notification" in window) setPushPermission(Notification.permission);
      setPushThisDevice(true);
      toast.push("success", "已開啟推播通知");
      await push.reload();
    }).catch((err: unknown) => {
      if ("Notification" in window) setPushPermission(Notification.permission);
      const message = describePushError(err);
      setPushError(message);
      toast.push("error", message);
    }).finally(() => {
      setPushStep(null);
    });
  }

  // 詢問 AI 的額度（Wei 2026-12-12：用量機制只留詢問 AI）：這裡只列 ai_solution /
  // ai_solution_upload，其他功能已不限量。今日總用量只算這兩個；管理員全部不限量所以不顯示。
  const aiQuotas = (membership.data?.quotas ?? []).filter((q) => isAiQuotaFeature(q.feature));
  const aiComparison = (membership.data?.comparison ?? []).filter((c) => isAiQuotaFeature(c.feature));
  const totalUsage = computeTotalUsage(aiQuotas);

  return (
    <div className="space-y-4">
      <Card className="!p-0 overflow-hidden">
        <div className="flex flex-col items-center gap-3 bg-[#D9F2EE] p-5 sm:flex-row">
          <UserAvatar userId={me.data?.user.userId} avatarSeed={effectiveAvatarSeed} displayName={me.data?.user.displayName} avatarChoice={me.data?.user.avatarChoice} frameCode={me.data?.user.equippedFrameCode} size={92} className="ring-2 ring-white/15" />
          <div className="min-w-0 flex-1 text-center sm:text-left">
            <div className="flex flex-wrap items-center justify-center gap-2 sm:justify-start">
              <h1 className="flex flex-wrap items-center gap-2 text-lg font-bold"><CosmeticName name={me.data?.user.displayName ?? ""} nameStyleCode={me.data?.user.equippedNameStyleCode} className={!me.data?.user.equippedNameStyleCode && me.data?.user.isPro ? "pro-name" : ""} /><TitleBadge titleCode={me.data?.user.equippedTitleCode} className="max-w-[10rem]" /></h1>
              {me.data?.user.isPro && <Badge tone="gold">Nova Pro</Badge>}
              {profile?.title && <Badge tone="violet">{profile.title}</Badge>}
            </div>
            <p className="text-sm tracking-widest text-[#0b6fa4]">{me.data?.user.novaId}</p>
            <div className="mt-2 flex flex-wrap justify-center gap-2 sm:justify-start">
              <Button
                size="sm"
                variant="ghost"
                onClick={async () => {
                  await navigator.clipboard.writeText(me.data?.user.novaId ?? "");
                  toast.push("success", "已複製 NOVA ID");
                }}
              >
                複製 ID
              </Button>
              <Button
                size="sm"
                variant="ghost"
                onClick={async () => {
                  const res = await shareContent({
                    title: "StudyNova AI",
                    text: `我的 NOVA ID 是 ${me.data?.user.novaId}，一起來 StudyNova 讀書！`,
                    url: `${window.location.origin}/nova/${me.data?.user.novaId}`,
                  });
                  toast.push("success", res === "copied" ? "已複製分享內容" : "已開啟分享");
                }}
              >
                分享 NOVA
              </Button>
              <Link href={`/nova/${me.data?.user.novaId}`} className="focus-ring inline-flex items-center rounded-xl border border-[var(--line)] px-3 py-2 text-xs text-muted transition hover:border-[#1cb0f6]/50 hover:text-[#0b6fa4]">
                公開展示頁
              </Link>
            </div>
          </div>
          <div className="text-center">
            <Stat label="Nova" value={nova.data?.account.balance ?? 0} tone="gold" />
          </div>
        </div>
      </Card>

      <Tabs
        tabs={[
          { key: "account", label: "帳號", icon: "◎" },
          { key: "learning", label: "學習", icon: "⌁" },
          { key: "security", label: "安全與通知", icon: "▣" },
          { key: "nova", label: "Nova", icon: "✦" },
          { key: "pro", label: "PRO 權限", icon: "♛" },
        ]}
        active={tab}
        onChange={setTab}
      />

      {["account", "learning", "security"].includes(tab) && (
        <div className="grid gap-4 lg:grid-cols-2">
          {tab === "account" && (me.data?.user.role === "admin" || me.data?.user.role === "owner") && (
            <Card className="border-[#B45309]/40 bg-[#1cb0f6]" title="▣ 後台權力擁有者入口" subtitle="手機版也可以從這裡管理使用者、公告、推播、PRO 與每週小考。">
              <Link href="/admin" className="focus-ring flex items-center justify-between gap-3 rounded-xl border border-[#B45309]/30 bg-[#B45309]/10 px-4 py-3 text-sm text-[#92400E] transition hover:bg-[#B45309]/20">
                <span><strong>進入管理後台</strong><span className="ml-2 text-xs text-muted">管理員專用</span></span>
                <span aria-hidden="true">→</span>
              </Link>
            </Card>
          )}
          {tab === "account" && <Card title="帳號資料">
            <div className="space-y-3">
              <div className="flex items-center gap-3 rounded-2xl border border-[var(--line)] bg-white p-3">
                <UserAvatar userId={me.data?.user.userId} avatarSeed={effectiveAvatarSeed} displayName={me.data?.user.displayName} avatarChoice={me.data?.user.avatarChoice} frameCode={me.data?.user.equippedFrameCode} size={56} onImageError={() => setAvatarLoadError("你上傳的頭像圖片載入失敗，所以暫時顯示預設機器人。請重新整理；若還是失敗，請重新上傳一次。")} className="ring-2 ring-white/15" />
                <div className="min-w-0 flex-1">
                  <div className="flex flex-wrap gap-2">
                    <Button size="sm" variant="ghost" loading={avatarBusy} onClick={() => avatarInput.current?.click()}>上傳／更換頭像</Button>
                    {avatarLoadError && <p role="alert" className="mt-2 rounded-xl bg-red-50 px-3 py-2 text-xs font-bold text-red-700">{avatarLoadError}</p>}
                    {effectiveAvatarSeed?.startsWith("upload:") && <Button size="sm" variant="ghost" disabled={avatarBusy} onClick={async () => { setAvatarBusy(true); try { await apiDelete("/account/avatar"); setAvatarSeedOverride("nova"); setAvatarLoadError(null); await me.reload(); toast.push("success", "已移除自訂頭像"); } catch (err) { toast.push("error", errorMessage(err)); } finally { setAvatarBusy(false); } }}>移除</Button>}
                  </div>
                  <input ref={avatarInput} type="file" accept="image/jpeg,image/png,image/webp" aria-label="選擇個人頭像圖片" className="sr-only" onChange={(event) => { const file = event.target.files?.[0]; event.target.value = ""; if (file) void uploadAvatar(file); }} />
                  {!me.data?.user.isPro && <p className="mt-1 text-xs text-muted">免費版每天最多更換 2 次頭像；Nova Pro 不限次數。</p>}
                </div>
              </div>
              <Field label="顯示名稱">
                <Input value={displayName || (me.data?.user.displayName ?? "")} onChange={(e) => setDisplayName(e.target.value)} />
              </Field>
              <Button
                size="sm"
                onClick={async () => {
                  await apiPatch("/account/profile", { displayName: displayName || me.data?.user.displayName });
                  toast.push("success", "已更新");
                  await me.reload();
                }}
              >
                儲存
              </Button>
              <p className="text-xs text-muted">Email：{me.data?.user.email}（僅用於密碼重設）</p>
            </div>
          </Card>}

          {tab === "learning" && <Card title="學習設定" subtitle="修改後會立即影響每日單字量">
            {settings.loading && <Skeleton lines={4} />}
            {settings.data && (
              <div className="grid gap-3 sm:grid-cols-2">
                <Field label="就讀學校（可選填）">
                  <Input
                    defaultValue={String(settings.data.settings.schoolName ?? "")}
                    placeholder="例如：清水高中"
                    onBlur={async (e) => {
                      await apiPatch("/account/settings", { schoolName: e.target.value.trim() });
                      toast.push("success", "已更新學校資訊");
                    }}
                  />
                </Field>
                <Field label="每日學習目標（分鐘）">
                  <Input
                    type="number"
                    min={10}
                    max={600}
                    defaultValue={String(settings.data.settings.dailyGoalMinutes ?? 45)}
                    onBlur={async (e) => {
                      await apiPatch("/account/settings", { dailyGoalMinutes: Number(e.target.value) });
                      toast.push("success", "已更新每日目標");
                    }}
                  />
                </Field>
                <Field label="每日單字量">
                  <Input
                    type="number"
                    min={3}
                    max={60}
                    defaultValue={String(settings.data.settings.dailyWordCount ?? 10)}
                    onBlur={async (e) => {
                      await apiPatch("/account/settings", { dailyWordCount: Number(e.target.value) });
                      toast.push("success", "已更新單字量");
                    }}
                  />
                </Field>
                <Field label="英文程度">
                  <Select
                    defaultValue={String(settings.data.settings.englishLevel ?? "A2")}
                    onChange={async (e) => {
                      await apiPatch("/account/settings", { englishLevel: e.target.value });
                      toast.push("success", "已更新英文程度");
                    }}
                  >
                    {["A1", "A2", "B1", "B2", "C1"].map((l) => (
                      <option key={l}>{l}</option>
                    ))}
                  </Select>
                </Field>
                <Field label="提醒時間">
                  <Input
                    type="time"
                    defaultValue={String(settings.data.settings.reminderTime ?? "20:00")}
                    onBlur={async (e) => {
                      await apiPatch("/account/settings", { reminderTime: e.target.value });
                      toast.push("success", "已更新提醒時間");
                    }}
                  />
                </Field>
                <Field label="主題">
                  <Select
                    defaultValue="light"
                    onChange={async (e) => {
                      document.documentElement.dataset.theme = "light";
                      localStorage.setItem("sn-theme", "light");
                      await apiPatch("/account/settings", { theme: "light" });
                    }}
                  >
                    <option value="light">淺色（校園活力）</option>
                  </Select>
                </Field>
                <Field label="減少動畫">
                  <Select
                    defaultValue={document.documentElement.dataset.motion ?? "normal"}
                    onChange={async (e) => {
                      document.documentElement.dataset.motion = e.target.value;
                      localStorage.setItem("sn-motion", e.target.value);
                      await apiPatch("/account/settings", { reducedMotion: e.target.value === "reduced" });
                    }}
                  >
                    <option value="normal">正常動畫</option>
                    <option value="reduced">減少動畫</option>
                  </Select>
                </Field>
              </div>
            )}
          </Card>}

          {tab === "security" && (
          <div className="space-y-4">
          <Card title="🔔 推播通知" subtitle="開啟後，公告、簽到提醒與重要訊息會即時通知你" className="!border-2 !border-[#0e9f8a] bg-[#D9F2EE]">
            <p className="text-sm font-bold text-[#0B3D36]">{push.data && !push.data.configured ? "伺服器推播設定還沒完成（VAPID 金鑰未設定或格式錯誤），請通知管理員" : push.error && !push.data ? `讀取通知設定失敗：${push.error}` : pushPermission === "denied" ? `⚠️ ${deniedPermissionMessage(typeof navigator !== "undefined" ? navigator.userAgent : "", isStandaloneDisplay())}` : pushNeedsHomeScreen ? "📱 iPhone／iPad 請先把 StudyNova 加入主畫面，再從主畫面圖示開啟才能開通知" : pushPermission === "granted" && pushThisDevice ? `✅ 這台裝置已開啟通知${push.data && push.data.subscriptions > 1 ? `・共 ${push.data.subscriptions} 個裝置已訂閱` : ""}` : pushPermission === "granted" ? "⚠️ 這台裝置已允許通知，但還沒完成訂閱，請按下面的按鈕完成開啟" : push.data && push.data.subscriptions > 0 ? `其他裝置已訂閱（${push.data.subscriptions} 個），這台裝置尚未開啟` : "尚未開啟・開啟後這台裝置就能收到通知"}</p>
            <Button size="lg" full className="mt-3 !bg-[#0B3D36] !text-base" loading={pushStep !== null} onClick={enablePush}>
              {pushStep ?? (pushPermission === "granted" && pushThisDevice ? "重新確認這台裝置的通知" : "🔔 開啟通知")}
            </Button>
            {pushError && <p role="alert" className="mt-3 rounded-xl border-2 border-[#e5484d] bg-white p-3 text-sm font-bold leading-6 text-[#7a2e25]">{pushError}</p>}
            <Button
              size="md"
              variant="ghost"
              full
              className="mt-2"
              onClick={async () => {
                try {
                  const res = await withTimeout(apiPost<{ sent: number; failed: number; configured: boolean }>("/push/test"), 15_000, "送出測試推播太久了。請確認網路正常再試一次。");
                  if (!res.configured) toast.push("error", "伺服器推播設定還沒完成（VAPID 金鑰未設定或格式錯誤），請通知管理員");
                  else if (res.sent > 0) toast.push("success", `已送出 ${res.sent} 則測試推播，請看這台裝置有沒有收到`);
                  else if (res.failed > 0) toast.push("error", "測試推播送出失敗：訂閱可能已失效或伺服器金鑰配對錯誤。請先按上面的「開啟通知」重新訂閱；還是不行請把這段訊息截圖給管理員");
                  else toast.push("info", "還沒有裝置訂閱通知，請先按上面的「開啟通知」");
                } catch (err) {
                  toast.push("error", describePushError(err));
                }
              }}
            >
              測試推播
            </Button>
          </Card>
          <Card title="密碼">
            <div className="space-y-3">
              <Field label="目前密碼">
                <Input type="password" value={pwd.current} onChange={(e) => setPwd({ ...pwd, current: e.target.value })} />
              </Field>
              <Field label="新密碼">
                <Input type="password" value={pwd.next} onChange={(e) => setPwd({ ...pwd, next: e.target.value })} />
              </Field>
              <Button
                size="sm"
                onClick={async () => {
                  try {
                    await apiPost("/auth/password/change", pwd);
                    toast.push("success", "密碼已更新；其他裝置的登入工作階段已登出。");
                    setPwd({ current: "", next: "" });
                  } catch (err) {
                    toast.push("error", errorMessage(err));
                  }
                }}
              >
                更新密碼
              </Button>
            </div>
          </Card>
          </div>
          )}
        </div>
      )}

      {tab === "nova" && (
        <div className="grid gap-4 lg:grid-cols-2">
          <Card title="✦ Nova 帳戶">
            <div className="grid grid-cols-3 gap-2">
              <Stat label="餘額" value={nova.data?.account.balance ?? 0} tone="gold" />
              <Stat label="累計獲得" value={nova.data?.account.lifetimeEarned ?? 0} />
              <Stat label="累計花費" value={nova.data?.account.lifetimeSpent ?? 0} />
            </div>
            <div className="mt-3 max-h-80 space-y-1 overflow-y-auto scroll-thin">
              {nova.data?.ledger.map((t) => (
                <div key={t.id} className="flex items-center justify-between gap-2 border-b border-[var(--line)] py-1.5 text-xs">
                  <span className="min-w-0 truncate">{t.reason}</span>
                  <span className={`tabular-nums ${t.amount > 0 ? "text-[#0B3D36]" : "text-[#C92A2E]"}`}>
                    {t.amount > 0 ? "+" : ""}
                    {t.amount}
                  </span>
                </div>
              ))}
              {!nova.data?.ledger.length && <EmptyState icon="✦" title="還沒有交易紀錄" />}
            </div>
          </Card>
        </div>
      )}

      {tab === "pro" && (
        <div className="grid gap-4 lg:grid-cols-2">
          <Card title="PRO 權限" subtitle="目前方案、你已擁有的權利，以及取得 PRO 後會得到的權利都在這一頁">
            {proObtained && membership.data?.isPro && (
              <div className="mb-4 rounded-2xl border border-amber-300 bg-amber-50 p-4" role="status">
                <p className="text-base font-black text-amber-900">你已取得 Nova Pro</p>
                <p className="mt-1 text-sm text-amber-800">你現在得到了以下權利，立即生效：</p>
                <ul className="mt-2 grid gap-1.5 text-sm text-amber-900 sm:grid-cols-2">
                  {PRO_RIGHTS.map((r) => <li key={r.title}>✓ {r.title}</li>)}
                </ul>
              </div>
            )}
            <div className={`rounded-2xl p-4 ${membership.data?.isPro ? "border border-amber-300 bg-gradient-to-br from-amber-50 to-white" : "border border-[var(--line)] bg-white"}`}>
              <div className="flex flex-wrap items-center justify-between gap-2">
                <p className="text-lg font-black">{membership.data?.isPro ? "目前是 Nova Pro" : "目前是免費方案"}</p>
                <Badge tone={membership.data?.isPro ? "gold" : "muted"}>{membership.data?.isPro ? "PRO 生效中" : "尚未取得 PRO"}</Badge>
              </div>
              <p className="mt-1 text-sm text-muted">
                {membership.data?.isPro
                  ? membership.data?.membership?.expiresAt ? `到期日：${new Date(membership.data.membership.expiresAt).toLocaleDateString("zh-TW")}` : "永久有效，沒有到期日"
                  : "取得 PRO 後，下面標示的權利會立即生效。"}
              </p>
              <div className="mt-4 grid gap-2 sm:grid-cols-2">
                {PRO_RIGHTS.map((r) => (
                  <div key={r.title} className="rounded-xl border border-[var(--line)] bg-white p-3">
                    <p className="text-sm font-bold">{membership.data?.isPro ? "✓" : "○"} {r.title}</p>
                    <p className="mt-1 text-xs leading-5 text-muted">{r.detail}</p>
                    <p className="mt-1 text-[11px] font-bold text-[#0B6FA4]">{membership.data?.isPro ? "你目前擁有" : "取得 PRO 後擁有"}</p>
                  </div>
                ))}
              </div>
            </div>
            {proPlans.data?.enabled ? <div className="mt-4 rounded-2xl border border-[#B45309]/25 bg-[#B45309]/5 p-3">
              <div className="flex items-center justify-between gap-2"><p className="text-sm font-semibold text-[#92400e]">用 Nova 點數兌換 Nova Pro</p><Badge tone="gold">可累加</Badge></div>
              <p className="mt-1 text-xs text-muted">天數越長總價越高；如果目前仍是 Pro，兌換天數會接續到現有到期日，不會覆蓋原本期限。按下兌換前會先顯示扣除的 Nova。</p>
              <p className="mt-2 rounded-xl border border-[#B45309]/25 bg-[#B45309]/8 px-3 py-2 text-xs text-[#92400E]">每個方案按鈕都會先顯示本次實際扣除的 Nova，確認後才會兌換。</p>
              <div className="mt-3 grid gap-2 sm:grid-cols-2">
                {proPlans.data?.plans.map((plan) => <Button key={plan.id} variant={plan.days >= 30 ? "gold" : "ghost"} onClick={async () => { if (!confirmNovaSpend(`兌換 Nova Pro ${plan.days} 天`, plan.priceNova, nova.data?.account.balance ?? null)) return; try { const res = await apiPost<{ plan: { days: number; priceNova: number }; balance: number }>("/membership/pro-exchange", { planId: plan.id, requestId: crypto.randomUUID() }); setProObtained(true); toast.push("success", `已累加 Nova Pro ${res.plan.days} 天，剩餘 ${res.balance} Nova`); await Promise.all([nova.reload(), membership.reload(), me.reload()]); } catch (err) { toast.push("error", errorMessage(err)); } }}>{membership.data?.isPro ? `再加 ${plan.days} 天・✦ ${plan.priceNova} Nova` : `${plan.days} 天・✦ ${plan.priceNova} Nova`}</Button>)}
              </div>
            </div> : <div className="mt-4 rounded-2xl border border-amber-300/25 bg-amber-300/5 p-3 text-sm"><p className="font-semibold text-[#92400e]">Nova Pro 自行購買目前暫停</p><p className="mt-1 text-xs leading-6 text-muted">管理員正在更新會員購買方案；既有會員資格、管理員授予與優惠碼兌換不受影響。</p></div>}
            <div className="mt-3">
              <Field label="優惠碼">
                <div className="flex gap-2">
                  <Input value={coupon} onChange={(e) => setCoupon(e.target.value.toUpperCase())} placeholder="輸入優惠碼" />
                  <Button
                    onClick={async () => {
                      try {
                        const res = await apiPost<{ kind: string; value: number }>("/coupons/redeem", { code: coupon });
                        if (res.kind === "pro") setProObtained(true);
                        toast.push("success", `兌換成功：${res.kind === "pro" ? `Nova Pro ${res.value} 天` : `${res.value} ${res.kind.toUpperCase()}`}`);
                        setCoupon("");
                        await Promise.all([nova.reload(), membership.reload(), me.reload()]);
                      } catch (err) {
                        toast.push("error", errorMessage(err));
                      }
                    }}
                  >
                    兌換
                  </Button>
                </div>
              </Field>
            </div>
            {renewal.data?.daysRemaining !== null && renewal.data?.daysRemaining !== undefined && renewal.data.daysRemaining <= 3 && renewal.data.daysRemaining >= 0 && (
              <div className="mt-4 rounded-2xl border border-[#B45309]/40 bg-[#B45309]/10 p-4">
                <p className="font-semibold text-[#92400E]">Nova Pro 還有 {renewal.data.daysRemaining} 天到期</p>
                <p className="mt-1 text-xs leading-6 text-muted">Nova Pro 只能由管理員授予或延長。你可以留下續約意願與回饋，管理員會在後台處理。</p>
                <div className="mt-3 grid gap-2"><Field label="是否希望續約"><Select value={(renewalWants ?? true) ? "yes" : "no"} onChange={(e) => setRenewalWants(e.target.value === "yes")}><option value="yes">我想續約</option><option value="no">目前不需要</option></Select></Field><Field label="原因／回饋"><Textarea value={renewalReason} onChange={(e) => setRenewalReason(e.target.value)} placeholder="例如：希望繼續使用 Nova Pro" /></Field><Field label="想使用的功能"><Input value={renewalFeatures} onChange={(e) => setRenewalFeatures(e.target.value)} placeholder="例如：更多 Nova 獎勵" /></Field><Field label="其他意見"><Textarea value={renewalFeedback} onChange={(e) => setRenewalFeedback(e.target.value)} /></Field><Button size="sm" onClick={async () => { try { await apiPost("/membership/renewal", { wantsRenewal: renewalWants ?? true, reason: renewalReason, requestedFeatures: renewalFeatures.split(/[、,]/).map((v) => v.trim()).filter(Boolean), otherFeedback: renewalFeedback }); toast.push("success", "續約意願已送出"); await renewal.reload(); } catch (err) { toast.push("error", errorMessage(err)); } }}>送出續約意願</Button></div>
              </div>
            )}
            <div className="mt-3 space-y-1 text-xs text-muted">
              {membership.data?.history.map((h) => (
                <p key={h.id}>
                  {new Date(h.createdAt).toLocaleDateString("zh-TW")}・{h.action}
                  {h.days ? ` ${h.days} 天` : ""}｜{h.reason}
                </p>
              ))}
            </div>
          </Card>

          <Card title="✦ 取得 Nova 點數">
            <div className="grid gap-2 text-sm sm:grid-cols-2">
              <div className="rounded-xl border border-[var(--line)] bg-[#F4FAF9] p-3"><p className="font-semibold text-[#92400E]">兌換碼與管理員獎勵</p><p className="mt-1 text-xs leading-5 text-muted">輸入管理員發放的 Nova 兌換碼，或由管理員直接贈送；商店與刷卡目前關閉。</p></div>
            </div>
          </Card>

          <Card title="◒ 詢問 AI 的額度">
            {totalUsage && (
              <div className="mb-3">
                <div className="flex items-center justify-between text-xs">
                  <span className="font-semibold">今日總用量</span>
                  <span className="tabular-nums text-muted">{totalUsage.used}/{totalUsage.limit} · {totalUsage.pct}%</span>
                </div>
                <Progress value={totalUsage.used} max={totalUsage.limit} tone={totalUsage.pct >= 70 ? "gold" : "cyan"} />
              </div>
            )}
            <div className="space-y-2">
              {aiQuotas.map((q) => (
                <div key={q.feature}>
                  <div className="flex items-center justify-between text-xs">
                    <span>
                      {q.label} {q.proOnly && <Badge tone="gold">Pro</Badge>}
                    </span>
                    <span className="tabular-nums text-muted">{q.unlimited ? "無限" : `${q.used}/${q.limit} · ${Math.min(100, Math.round((q.used / Math.max(1, q.limit)) * 100))}%`}</span>
                  </div>
                  <Progress value={q.unlimited ? 0 : q.used} max={Math.max(1, q.limit)} tone={q.used >= q.limit && !q.unlimited ? "gold" : "cyan"} />
                </div>
              ))}
            </div>
            <div className="mt-3 overflow-x-auto scroll-thin">
              <table className="w-full min-w-[320px] text-xs">
                <thead>
                  <tr className="text-left text-muted">
                    <th className="pb-1">功能</th>
                    <th className="pb-1 text-right">免費</th>
                    <th className="pb-1 text-right">Nova Pro</th>
                  </tr>
                </thead>
                <tbody>
                  {aiComparison.map((c) => (
                    <tr key={c.feature} className="border-t border-[var(--line)]">
                      <td className="py-1">{c.label}</td>
                      <td className="py-1 text-right tabular-nums">{c.free === 0 ? "—" : c.free}</td>
                      <td className="py-1 text-right tabular-nums text-[#92400e]">{c.pro}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </Card>
        </div>
      )}
    </div>
  );
}

export default function ProfilePage() {
  return (
    <Suspense fallback={<p className="text-sm text-muted">載入中…</p>}>
      <ProfileInner />
    </Suspense>
  );
}
