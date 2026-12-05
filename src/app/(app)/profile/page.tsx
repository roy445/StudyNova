"use client";

import Link from "next/link";
import { Suspense, useEffect, useRef, useState } from "react";
import { useSearchParams } from "next/navigation";
import { NoviAvatar, NoviStyleToggle } from "@/components/brand";
import { UserAvatar } from "@/components/UserAvatar";
import { Badge, Button, Card, EmptyState, ErrorState, Field, Input, Progress, Select, Skeleton, Stat, Tabs, Textarea, useToast } from "@/components/ui";
import { apiDelete, apiGet, apiPatch, apiPost, errorMessage, shareContent, useApi } from "@/lib/api";
import type { GiftPrize } from "@/server/giftbox";
import { NovaCostNotice, confirmNovaSpend } from "@/components/NovaCostNotice";

type Novi = {
  profile: { name: string; level: number; xp: number; skin: string; core: string; effect: string; float: string; voice: string; title: string; badge: string; frame: string } | null;
  levels: Array<{ level: number; name: string; requiredXp: number; upgradeCostNova: number; ability: string; aura: string }>;
  nextLevel: { level: number; name: string; requiredXp: number; upgradeCostNova: number; ability: string } | null;
  items: Array<{ id: string; code: string; name: string; category: string; priceNova: number; description: string; requiredLevel: number; proOnly: boolean; owned: boolean; enabled?: boolean }>;
  shopEnabled: boolean;
  balance: number;
  isPro: boolean;
};
type AiUsage = { budget: { plan: "free" | "pro"; daily: { used: number; limit: number; remaining: number; percent: number }; monthly: { used: number; limit: number; remaining: number; percent: number }; dailyResetAt: string; monthlyResetAt: string }; daily: Array<{ day: string; tokens: number; calls: number }> };

async function prepareAvatarImage(file: File): Promise<{ blob: Blob; filename: string }> {
  if (!["image/jpeg", "image/png", "image/webp"].includes(file.type.toLowerCase())) throw new Error("請選擇 JPEG、PNG 或 WebP 圖片。")
  if (file.size > 20 * 1024 * 1024) throw new Error("原始圖片超過 20 MB，請先選擇較小的圖片。")
  const bitmap = await createImageBitmap(file)
  const scale = Math.min(1, 512 / Math.max(bitmap.width, bitmap.height))
  const canvas = document.createElement("canvas")
  canvas.width = Math.max(1, Math.round(bitmap.width * scale))
  canvas.height = Math.max(1, Math.round(bitmap.height * scale))
  const context = canvas.getContext("2d")
  if (!context) { bitmap.close(); throw new Error("此瀏覽器無法處理頭像圖片。") }
  context.drawImage(bitmap, 0, 0, canvas.width, canvas.height)
  bitmap.close()
  const blob = await new Promise<Blob | null>((resolve) => canvas.toBlob(resolve, "image/webp", 0.84))
  if (!blob) throw new Error("圖片縮小失敗，請換一張圖片或改用其他瀏覽器。")
  if (blob.size > 1_500_000) throw new Error("縮小後圖片仍超過 1.5 MB，請選擇較簡單的圖片。")
  const ext = blob.type === "image/png" ? "png" : blob.type === "image/jpeg" ? "jpg" : "webp"
  return { blob, filename: `avatar.${ext}` }
}

type GiftboxStatus = {
  prizes: GiftPrize[];
  canOpen: boolean;
  todayClaim: { prizeId: string; prizeLabel: string; claimDate: string; grantedAt: string } | null;
  history: Array<{ id: string; claimDate: string; prizeId: string; prizeLabel: string; grantedAt: string }>;
};

function ProfileInner() {
  const toast = useToast();
  const params = useSearchParams();
  const [tab, setTab] = useState(params.get("tab") ?? "profile");
  const me = useApi<{ user: { userId: string; novaId: string; displayName: string; avatarSeed: string; email: string; role: string; isPro: boolean; proExpiresAt: string | null }; settings: Record<string, unknown> | null; nova: number }>("/auth/me");
  const novi = useApi<Novi>("/novi");
  const nova = useApi<{ account: { balance: number; lifetimeEarned: number; lifetimeSpent: number }; ledger: Array<{ id: string; amount: number; reason: string; createdAt: string; balanceAfter: number }>; xp: Array<{ id: string; amount: number; reason: string; createdAt: string }> }>("/nova");
  const achievements = useApi<{ achievements: Array<{ id: string; code: string; title: string; description: string; icon: string; target: number; progress: number; unlockedAt: string | null; rewardNova: number }> }>("/achievements");
  const membership = useApi<{ membership: { tier: string; expiresAt: string | null } | null; isPro: boolean; quotas: Array<{ feature: string; label: string; used: number; limit: number; unlimited: boolean; proOnly: boolean }>; comparison: Array<{ feature: string; label: string; free: number; pro: number; proOnly: boolean }>; history: Array<{ id: string; action: string; days: number; reason: string; createdAt: string }> }>("/membership");
  const aiUsage = useApi<AiUsage>("/ai/usage");
  const renewal = useApi<{ membership: { expiresAt: string | null } | null; isPro: boolean; daysRemaining: number | null; request: { wantsRenewal: boolean; reason: string; requestedFeatures: string[]; otherFeedback: string } | null }>("/membership/renewal");
  const proPlans = useApi<{ enabled: boolean; plans: Array<{ id: string; days: number; priceNova: number }> }>("/membership/pro-exchange-plans");
  const push = useApi<{ configured: boolean; publicKey: string; subscriptions: number }>("/push/config");
  const settings = useApi<{ settings: Record<string, unknown> }>("/account/settings");
  const timeline = useApi<{ items: Array<{ id: string; type: string; kind: string; subject: string; title: string; detail: Record<string, unknown>; minutes: number; occurredAt: string; source: string }>; filter: string }>("/learning/timeline?limit=60");

  const [displayName, setDisplayName] = useState("");
  const giftbox = useApi<GiftboxStatus>("/giftbox/status");
  const [opening, setOpening] = useState(false);
  const [openedPrize, setOpenedPrize] = useState<GiftPrize | null>(null);
  const [avatarBusy, setAvatarBusy] = useState(false);
  const avatarInput = useRef<HTMLInputElement>(null);
  const [coupon, setCoupon] = useState("");
  const [renewalReason, setRenewalReason] = useState("");
  const [renewalFeedback, setRenewalFeedback] = useState("");
  const [renewalFeatures, setRenewalFeatures] = useState<string[]>([]);
  const autoRedeemed = useRef(false);

  useEffect(() => {
    const token = params.get("proActivation");
    if (!token || autoRedeemed.current) return;
    autoRedeemed.current = true;
    void apiPost("/membership/pro-activation/redeem", { token }).then(() => { toast.push("success", "Nova Pro 3 天已啟用"); void Promise.all([membership.reload(), renewal.reload(), me.reload()]); }).catch((err) => toast.push("error", errorMessage(err)));
  }, [params, toast, membership, renewal, me]);
  const [pwd, setPwd] = useState({ current: "", next: "" });

  const profile = novi.data?.profile;

  useEffect(() => {
    // URL tab state must be corrected after the commerce setting loads.
    // eslint-disable-next-line react-hooks/set-state-in-effect
    if (tab === "shop" && novi.data && !novi.data.shopEnabled) setTab("profile");
  }, [tab, novi.data]);

  useEffect(() => {
    const linkedCoupon = params.get("coupon");
    if (!linkedCoupon || autoRedeemed.current) return;
    autoRedeemed.current = true;
    setCoupon(linkedCoupon.toUpperCase());
    void apiPost<{ kind: string; value: number }>("/coupons/redeem", { code: linkedCoupon }).then(async (res) => {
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
      await apiPost("/account/avatar", form)
      await me.reload()
      toast.push("success", "個人頭像已更新；其他 StudyNova 使用者也能看到。")
    } catch (err) {
      toast.push("error", errorMessage(err))
    } finally {
      setAvatarBusy(false)
    }
  }

  async function enablePush() {
    try {
      if (!push.data?.configured) return toast.push("error", "伺服器尚未設定 VAPID 金鑰");
      const reg = await navigator.serviceWorker.ready;
      const perm = await Notification.requestPermission();
      if (perm !== "granted") return toast.push("error", "你拒絕了通知權限");
      const applicationServerKey = vapidKeyToUint8Array(push.data.publicKey);
      let existing = await reg.pushManager.getSubscription();
      const existingKey = existing?.options.applicationServerKey;
      if (existing && existingKey && !sameBytes(new Uint8Array(existingKey), new Uint8Array(applicationServerKey))) {
        await existing.unsubscribe();
        existing = null;
      }
      const sub = existing ?? await reg.pushManager.subscribe({ userVisibleOnly: true, applicationServerKey });
      const json = sub.toJSON() as { endpoint?: string; keys?: { p256dh?: string; auth?: string } };
      await apiPost("/push/subscribe", { endpoint: json.endpoint, keys: { p256dh: json.keys?.p256dh, auth: json.keys?.auth } });
      toast.push("success", "已開啟推播通知");
      await push.reload();
    } catch (err) {
      toast.push("error", errorMessage(err));
    }
  }

  return (
    <div className="space-y-4">
      <Card className="!p-0 overflow-hidden">
        <div className="flex flex-col items-center gap-3 bg-gradient-to-r from-[#7c5cff]/20 to-[#ffc857]/10 p-5 sm:flex-row">
          <UserAvatar userId={me.data?.user.userId} avatarSeed={me.data?.user.avatarSeed} displayName={me.data?.user.displayName} size={92} className="ring-2 ring-white/15" />
          <div className="min-w-0 flex-1 text-center sm:text-left">
            <div className="flex flex-wrap items-center justify-center gap-2 sm:justify-start">
              <h1 className={`text-lg font-bold ${me.data?.user.isPro ? "pro-name" : ""}`}>{me.data?.user.displayName}</h1>
              {me.data?.user.isPro && <Badge tone="gold">Nova Pro</Badge>}
              {profile?.title && <Badge tone="violet">{profile.title}</Badge>}
            </div>
            <p className="text-sm tracking-widest text-[#7dd3fc]">{me.data?.user.novaId}</p>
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
              <Link href={`/nova/${me.data?.user.novaId}`} className="focus-ring inline-flex items-center rounded-xl border border-[var(--line)] px-3 py-2 text-xs text-muted transition hover:border-[#37d3ff]/50 hover:text-[#7dd3fc]">
                公開展示頁
              </Link>
            </div>
          </div>
          <div className="grid grid-cols-3 gap-2 text-center">
            <Stat label="Nova" value={nova.data?.account.balance ?? 0} tone="gold" />
            <Stat label="XP" value={profile?.xp ?? 0} tone="cyan" />
            <Stat label="Novi" value={`Lv.${profile?.level ?? 1}`} tone="violet" />
          </div>
        </div>
      </Card>

      <Tabs
        tabs={[
          { key: "profile", label: "個人資料", icon: "◎" },
          { key: "footprint", label: "學習足跡", icon: "◷" },
          { key: "novi", label: "Novi 養成", icon: "✦" },
          ...(novi.data?.shopEnabled ? [{ key: "shop", label: "商店", icon: "▧" }] : []),
          { key: "nova", label: "Nova 紀錄", icon: "✦" },
          { key: "giftbox", label: "禮物盒", icon: "🎁" },
          { key: "achievements", label: "成就", icon: "◇" },
          { key: "pass", label: "我的通行證", icon: "▤" },
        ]}
        active={tab}
        onChange={setTab}
      />

      {tab === "profile" && (
        <div className="grid gap-4 lg:grid-cols-2">
          {aiUsage.data && <Card className="border-[#37d3ff]/30 bg-gradient-to-br from-[#37d3ff]/10 to-transparent lg:col-span-2" title="◒ AI Token 使用紀錄" subtitle="僅供個人使用分析，不會因 Token 數量阻擋你的 AI 請求。">
            <p className="text-xs leading-5 text-muted">這裡只記錄實際 AI 輸入／輸出 Token，方便你了解使用情形；目前網站採用功能每日次數控管，不採用 Token 上限制度。</p>
            {aiUsage.data.daily.length > 0 && <div className="mt-4 overflow-x-auto"><table className="w-full min-w-[380px] text-xs"><thead className="text-left text-muted"><tr><th className="pb-2">日期</th><th className="pb-2 text-right">Token</th><th className="pb-2 text-right">AI 次數</th></tr></thead><tbody>{aiUsage.data.daily.map((item) => <tr key={item.day} className="border-t border-[var(--line)]"><td className="py-2">{item.day}</td><td className="py-2 text-right tabular-nums">{item.tokens.toLocaleString()}</td><td className="py-2 text-right tabular-nums">{item.calls}</td></tr>)}</tbody></table></div>}
          </Card>}
          {(me.data?.user.role === "admin" || me.data?.user.role === "owner") && (
            <Card className="border-[#ffc857]/40 bg-gradient-to-br from-[#ffc857]/10 to-transparent lg:col-span-2" title="▣ 後台權力擁有者入口" subtitle="手機版也可以從這裡管理使用者、公告、推播、PRO 與每週小考。">
              <Link href="/admin" className="focus-ring flex items-center justify-between gap-3 rounded-xl border border-[#ffc857]/30 bg-[#ffc857]/10 px-4 py-3 text-sm text-[#ffe7a8] transition hover:bg-[#ffc857]/20">
                <span><strong>進入管理後台</strong><span className="ml-2 text-xs text-muted">管理員專用</span></span>
                <span aria-hidden="true">→</span>
              </Link>
            </Card>
          )}
          <Card title="◎ 個人資料">
            <div className="space-y-3">
              <div className="flex items-center gap-3 rounded-2xl border border-[var(--line)] bg-white/[.025] p-3">
                <UserAvatar userId={me.data?.user.userId} avatarSeed={me.data?.user.avatarSeed} displayName={me.data?.user.displayName} size={56} className="ring-2 ring-white/15" />
                <div className="min-w-0 flex-1">
                  <div className="flex flex-wrap gap-2">
                    <Button size="sm" variant="ghost" loading={avatarBusy} onClick={() => avatarInput.current?.click()}>上傳／更換頭像</Button>
                    {me.data?.user.avatarSeed.startsWith("upload:") && <Button size="sm" variant="ghost" disabled={avatarBusy} onClick={async () => { setAvatarBusy(true); try { await apiDelete("/account/avatar"); await me.reload(); toast.push("success", "已移除自訂頭像"); } catch (err) { toast.push("error", errorMessage(err)); } finally { setAvatarBusy(false); } }}>移除</Button>}
                  </div>
                  <input ref={avatarInput} type="file" accept="image/jpeg,image/png,image/webp" aria-label="選擇個人頭像圖片" className="sr-only" onChange={(event) => { const file = event.target.files?.[0]; event.target.value = ""; if (file) void uploadAvatar(file); }} />
                  <p className="mt-1 text-xs text-muted">JPEG／PNG／WebP；圖片會先在此裝置縮小，不會送到 AI。</p>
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
          </Card>

          <Card title="⌁ 學習設定" subtitle="修改後會立即影響每日單字、AI 建議與讀書計畫">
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
                    defaultValue={document.documentElement.dataset.theme ?? "dark"}
                    onChange={async (e) => {
                      document.documentElement.dataset.theme = e.target.value;
                      localStorage.setItem("sn-theme", e.target.value);
                      await apiPatch("/account/settings", { theme: e.target.value });
                    }}
                  >
                    <option value="dark">深色</option>
                    <option value="light">淺色</option>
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
          </Card>

          <Card title="▣ 安全與通知">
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
              <div className="border-t border-[var(--line)] pt-3">
                <p className="text-xs text-muted">推播通知：{push.data?.configured ? `${push.data.subscriptions} 個裝置已訂閱` : "伺服器尚未設定 VAPID"}</p>
                <div className="mt-2 flex gap-2">
                  <Button size="sm" variant="ghost" onClick={enablePush}>
                    開啟推播
                  </Button>
                  <Button
                    size="sm"
                    variant="ghost"
                    onClick={async () => {
                      const res = await apiPost<{ sent: number }>("/push/test");
                      toast.push("success", `已送出 ${res.sent} 則測試推播`);
                    }}
                  >
                    測試推播
                  </Button>
                </div>
              </div>
            </div>
          </Card>
        </div>
      )}

      {tab === "footprint" && (
        <div className="space-y-4">
          <Card title="◷ 學習足跡" subtitle="查看最近完成的學習、測驗、錯題、AI 使用與專注紀錄。">
            {timeline.loading && <Skeleton lines={6} />}
            {timeline.error && <ErrorState message={timeline.error} onRetry={timeline.reload} />}
            {!timeline.loading && !timeline.error && !timeline.data?.items.length && <EmptyState icon="◷" title="還沒有學習足跡" hint="完成一次學習、測驗或專注活動後，紀錄會顯示在這裡。" />}
            {!!timeline.data?.items.length && (
              <div className="space-y-2">
                {timeline.data.items.map((item) => (
                  <div key={`${item.source}-${item.id}`} className="flex gap-3 rounded-2xl border border-[var(--line)] bg-white/[.025] p-3">
                    <div className="mt-0.5 flex h-9 w-9 shrink-0 items-center justify-center rounded-xl bg-[#37d3ff]/10 text-[#7dd3fc]">{item.type === "quiz" ? "✓" : item.type === "ai" ? "✦" : item.type === "wrong" ? "!" : item.type === "focus" ? "◉" : "▸"}</div>
                    <div className="min-w-0 flex-1"><div className="flex flex-wrap items-center justify-between gap-2"><p className="font-semibold">{item.title}</p><span className="text-xs text-muted">{new Date(item.occurredAt).toLocaleString("zh-TW", { month: "numeric", day: "numeric", hour: "2-digit", minute: "2-digit" })}</span></div><p className="mt-1 text-xs text-muted">{item.subject} ・ {item.minutes > 0 ? `${item.minutes} 分鐘` : "學習紀錄"} ・ {item.kind}</p></div>
                  </div>
                ))}
              </div>
            )}
          </Card>
        </div>
      )}

      {tab === "novi" && (
        <Card title="✦ Novi 養成">
          {novi.loading && <Skeleton lines={4} />}
          {novi.error && <ErrorState message={novi.error} onRetry={novi.reload} />}
          {novi.data && (
            <div className="space-y-4">
              <div className="flex flex-col items-center gap-3 sm:flex-row">
                <NoviAvatar size={110} state="cheer" level={profile?.level ?? 1} />
                <div className="min-w-0 flex-1">
                  <p className="text-lg font-bold">
                    {profile?.name} · Lv.{profile?.level} {novi.data.levels.find((l) => l.level === profile?.level)?.name}
                  </p>
                  <p className="text-xs text-muted">{novi.data.levels.find((l) => l.level === profile?.level)?.ability}</p>
                  {novi.data.nextLevel && (
                    <div className="mt-2">
                      <Progress value={profile?.xp ?? 0} max={novi.data.nextLevel.requiredXp} tone="violet" />
                      <p className="mt-1 text-xs text-muted">
                        升級到 Lv.{novi.data.nextLevel.level}「{novi.data.nextLevel.name}」需要 {novi.data.nextLevel.requiredXp} XP 與 {novi.data.nextLevel.upgradeCostNova} Nova
                      </p>
                      <Button
                        size="sm"
                        className="mt-2"
                        onClick={async () => {
                          const nextLevel = novi.data?.nextLevel;
                          if (!nextLevel || !confirmNovaSpend(`升級 Novi 到 Lv.${nextLevel.level}`, nextLevel.upgradeCostNova, nova.data?.account.balance ?? null)) return;
                          try {
                            await apiPost("/novi/upgrade");
                            toast.push("success", "Novi 升級成功！");
                            await novi.reload();
                            await nova.reload();
                          } catch (err) {
                            toast.push("error", errorMessage(err));
                          }
                        }}
                      >
                        升級 Novi
                      </Button>
                    </div>
                  )}
                </div>
              </div>

              <div className="rounded-2xl border border-[#526dff]/25 bg-[#526dff]/[.06] p-3">
                <p className="text-sm font-semibold">Novi 外觀</p>
                {novi.data.isPro ? (
                  <>
                    <p className="mt-1 text-xs text-muted">Nova Pro 專屬設定。變更後會同步套用到全站 Novi。</p>
                    <div className="mt-2"><NoviStyleToggle /></div>
                  </>
                ) : (
                  <p className="mt-1 text-xs text-muted">目前使用最新版星旅外觀；升級 Nova Pro 後可在這裡調整。</p>
                )}
              </div>

              <div className="grid gap-3 sm:grid-cols-2">
                {(["frame", "title", "badge"] as const).map((cat) => (
                    <Field key={cat} label={{ frame: "頭像框", title: "稱號", badge: "徽章" }[cat]}>
                    <Select
                      value={String(profile?.[cat] ?? "none")}
                      onChange={async (e) => {
                        try {
                          await apiPatch("/novi", { [cat]: e.target.value });
                          toast.push("success", "已更換");
                          await novi.reload();
                        } catch (err) {
                          toast.push("error", errorMessage(err));
                        }
                      }}
                    >
                      <option value={cat === "frame" ? "frame-default" : "none"}>預設</option>
                      {novi.data?.items.filter((i) => i.category === cat && i.owned).map((i) => (
                        <option key={i.id} value={i.code}>
                          {i.name}
                        </option>
                      ))}
                    </Select>
                  </Field>
                ))}
              </div>

              <div className="space-y-1.5">
                {novi.data.levels.map((l) => (
                  <div key={l.level} className={`glass-soft flex items-center justify-between px-3 py-2 text-xs ${(profile?.level ?? 1) >= l.level ? "" : "opacity-60"}`}>
                    <span>
                      Lv.{l.level} {l.name}
                    </span>
                    <span className="text-muted">
                      {l.requiredXp} XP・{l.ability}
                    </span>
                  </div>
                ))}
              </div>
            </div>
          )}
        </Card>
      )}

      {tab === "shop" && novi.data?.shopEnabled && (
        <Card title="▧ Novi 商店" subtitle={`目前 Nova 餘額：${novi.data?.balance ?? 0}`} action={<Button size="sm" variant="ghost" onClick={() => void novi.reload()}>重新整理商品</Button>}>
          <div className="mb-3 rounded-xl border border-[#37d3ff]/20 bg-[#37d3ff]/5 px-3 py-2 text-xs text-muted">商品下架後會立即從這裡消失；PRO 商品會先顯示資格要求，購買時後端也會再次驗證。每件商品的 Nova 價格會在購買前再次確認。</div>
          <div className="grid gap-2 sm:grid-cols-2 lg:grid-cols-3">
            {novi.data?.items.map((item) => (
              <div key={item.id} className="glass-soft p-3">
                <div className="flex items-center justify-between gap-2">
                  <div className="flex min-w-0 items-center gap-2"><Badge tone="cyan">{{ badge: "徽章", title: "稱號", frame: "頭像框" }[item.category] ?? "商品"}</Badge><p className="truncate text-sm font-medium">{item.name}</p></div>
                  {item.proOnly && <Badge tone="gold">Pro</Badge>}
                </div>
                  <p className="mt-0.5 text-[11px] text-muted">{item.description}</p>
                  <p className="mt-1 text-[11px] text-muted">需要 Lv.{item.requiredLevel}{item.proOnly ? "・需要 Nova Pro" : ""}</p>
                  <div className="mt-2 flex items-center justify-between gap-2">
                    <span className="text-sm font-semibold text-[#ffd98a]">✦ {item.priceNova}</span>
                    <div className="flex items-center gap-1.5">
                      {item.owned ? (
                        <Badge tone="green">已擁有</Badge>
                      ) : (
                        <Button
                          size="sm"
                          disabled={Boolean(item.proOnly && !novi.data?.isPro)}
                          onClick={async () => {
                            if (item.proOnly && !novi.data?.isPro) return toast.push("error", "這是 Nova Pro 專屬商品，請先升級資格");
                            if (!confirmNovaSpend(`購買「${item.name}」`, item.priceNova, novi.data?.balance ?? null)) return;
                            try {
                              await apiPost(`/novi/shop/${item.id}/buy`);
                              toast.push("success", `已購買 ${item.name}`);
                              await novi.reload();
                              await nova.reload();
                            } catch (err) {
                              toast.push("error", errorMessage(err));
                            }
                          }}
                    >
                      {item.proOnly && !novi.data?.isPro ? "需 Pro" : "購買"}
                    </Button>
                  )}
                    </div>
                  </div>
                </div>
              ))}
          </div>
        </Card>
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
                  <span className={`tabular-nums ${t.amount > 0 ? "text-emerald-300" : "text-rose-300"}`}>
                    {t.amount > 0 ? "+" : ""}
                    {t.amount}
                  </span>
                </div>
              ))}
              {!nova.data?.ledger.length && <EmptyState icon="✦" title="還沒有交易紀錄" />}
            </div>
          </Card>
          <Card title="⌁ XP 紀錄">
            <div className="max-h-96 space-y-1 overflow-y-auto scroll-thin">
              {nova.data?.xp.map((t) => (
                <div key={t.id} className="flex items-center justify-between gap-2 border-b border-[var(--line)] py-1.5 text-xs">
                  <span className="min-w-0 truncate">{t.reason}</span>
                  <span className="tabular-nums text-[#7dd3fc]">+{t.amount}</span>
                </div>
              ))}
            </div>
          </Card>
        </div>
      )}

      {tab === "giftbox" && (
        <div className="grid gap-4 lg:grid-cols-2">
          <Card title="🎁 每日禮物盒" subtitle="每天免費開啟一次（台灣時間每日 0 點重置），獎品真的會發到你的帳號。">
            <div className="flex flex-col items-center gap-3 py-2 text-center">
              <span className="text-6xl" aria-hidden="true">🎁</span>
              {openedPrize ? (
                <div>
                  <p className="text-base font-black text-[#ffd98a]">恭喜！你抽到「{openedPrize.label}」</p>
                  <p className="mt-1 text-xs text-muted">獎勵已經發到你的帳號，可以到「Nova 紀錄」查看。</p>
                </div>
              ) : giftbox.data?.todayClaim ? (
                <div>
                  <p className="text-sm font-bold">今天已經開過了，得到「{giftbox.data.todayClaim.prizeLabel}」</p>
                  <p className="mt-1 text-xs text-muted">明天台灣時間 0 點後可以再開一次。</p>
                </div>
              ) : (
                <div>
                  <p className="text-sm font-bold">今天還沒開，今天的禮物盒在等你。</p>
                  <p className="mt-1 text-xs text-muted">每人每天限開一次，中獎機率全部公開在下方。</p>
                </div>
              )}
              <Button
                loading={opening}
                disabled={!giftbox.data?.canOpen || opening}
                onClick={async () => {
                  setOpening(true);
                  try {
                    const result = await apiPost<{ opened: boolean; prize: GiftPrize; claimDate: string }>("/giftbox/open", {});
                    setOpenedPrize(result.prize);
                    await giftbox.reload();
                    toast.push("success", `抽到「${result.prize.label}」，獎勵已發送！`);
                  } catch (err) {
                    toast.push("error", errorMessage(err));
                  } finally {
                    setOpening(false);
                  }
                }}
              >
                {!giftbox.data ? "載入中…" : giftbox.data.canOpen ? "開啟禮物盒" : "今天已經開過了"}
              </Button>
            </div>
          </Card>
          <Card title="中獎機率（公開）" subtitle="全部獎品與機率，合計 100%。">
            <div className="space-y-1">
              {giftbox.data?.prizes.map((prize) => (
                <div key={prize.id} className="flex items-center justify-between gap-2 border-b border-[var(--line)] py-1.5 text-xs">
                  <span className="min-w-0 truncate">{prize.label}</span>
                  <span className="tabular-nums text-[#ffd98a]">{prize.probability}%</span>
                </div>
              ))}
              {!giftbox.data?.prizes.length && <EmptyState icon="🎁" title="獎品表載入中" />}
            </div>
          </Card>
          <Card className="lg:col-span-2" title="我的中獎紀錄" subtitle="你開禮物盒中過的獎。">
            <div className="max-h-80 space-y-1 overflow-y-auto scroll-thin">
              {giftbox.data?.history.map((item) => (
                <div key={item.id} className="flex items-center justify-between gap-2 border-b border-[var(--line)] py-1.5 text-xs">
                  <span className="min-w-0 truncate">{item.prizeLabel}</span>
                  <span className="tabular-nums text-muted">{item.claimDate}</span>
                </div>
              ))}
              {!giftbox.data?.history.length && <EmptyState icon="🎁" title="還沒有中獎紀錄" />}
            </div>
          </Card>
        </div>
      )}

      {tab === "achievements" && (
        <Card title="◇ 成就">
          <div className="grid gap-2 sm:grid-cols-2 lg:grid-cols-3">
            {achievements.data?.achievements.map((a) => (
              <div key={a.id} className={`glass-soft p-3 ${a.unlockedAt ? "" : "opacity-70"}`}>
                <div className="flex items-center justify-between">
                  <p className="text-sm font-medium">
                    {a.icon} {a.title}
                  </p>
                  {a.unlockedAt ? <Badge tone="green">已解鎖</Badge> : <Badge tone="muted">未解鎖</Badge>}
                </div>
                <p className="mt-0.5 text-[11px] text-muted">{a.description}</p>
                <div className="mt-1.5">
                  <Progress value={Math.min(a.progress, a.target)} max={a.target} tone={a.unlockedAt ? "green" : "violet"} />
                </div>
                <p className="mt-1 text-[11px] text-muted">
                  {Math.min(a.progress, a.target)}/{a.target}・獎勵 {a.rewardNova} Nova
                </p>
                {a.unlockedAt && (
                  <Button
                    size="sm"
                    variant="ghost"
                    className="mt-1.5"
                    onClick={async () => {
                      const res = await apiPost<{ url: string }>("/shares", { kind: "achievement", title: `我解鎖了「${a.title}」`, payload: { icon: a.icon, description: a.description } });
                      const out = await shareContent({ title: "StudyNova 成就", text: `我解鎖了「${a.title}」！`, url: `${window.location.origin}${res.url}` });
                      toast.push("success", out === "copied" ? "已複製分享連結" : "已開啟分享");
                    }}
                  >
                    分享成果卡
                  </Button>
                )}
              </div>
            ))}
          </div>
        </Card>
      )}

      {tab === "pass" && (
        <div className="grid gap-4 lg:grid-cols-2">
          <Card title="▤ 我的通行證">
            <div className={`rounded-2xl p-4 ${membership.data?.isPro ? "gold-ring bg-gradient-to-br from-[#ffc857]/20 to-[#ff9f43]/5" : "border border-[var(--line)]"}`}>
              <p className="text-lg font-bold">{membership.data?.isPro ? "Nova Pro 會員" : "免費方案"}</p>
              <p className="text-xs text-muted">
                {membership.data?.membership?.expiresAt ? `到期日：${new Date(membership.data.membership.expiresAt).toLocaleDateString("zh-TW")}` : "Nova Pro 由管理員授予，無法自行購買"}
              </p>
              {membership.data?.isPro && (
                  <ul className="mt-2 grid gap-1 text-xs sm:grid-cols-2">
                    <li><span className="mr-1 text-[#ffd98a]">✓</span>學習獎勵雙倍 Nova 與 XP</li>
                    <li><span className="mr-1 text-[#ffd98a]">✓</span>金色流動身分與專屬徽章</li>
                    <li><span className="mr-1 text-[#ffd98a]">✓</span>進階 AI 額度與較長對話</li>
                    <li><span className="mr-1 text-[#ffd98a]">✓</span>AI 題目分析與詳解教學</li>
                    <li><span className="mr-1 text-[#ffd98a]">✓</span>優先參加 PRO 每週小考</li>
                    <li><span className="mr-1 text-[#ffd98a]">✓</span>每週小考專屬排名標記</li>
                    <li><span className="mr-1 text-[#ffd98a]">✓</span>限定活動、挑戰與競賽</li>
                    <li><span className="mr-1 text-[#ffd98a]">✓</span>Novi PRO 表情與核心特效</li>
                    <li><span className="mr-1 text-[#ffd98a]">✓</span>錯題與學習報告進階洞察</li>
                    <li><span className="mr-1 text-[#ffd98a]">✓</span>限定公告與專屬獎勵</li>
                  </ul>
              )}
            </div>
            {proPlans.data?.enabled ? <div className="mt-4 rounded-2xl border border-[#ffc857]/25 bg-[#ffc857]/5 p-3">
              <div className="flex items-center justify-between gap-2"><p className="text-sm font-semibold text-[#ffd98a]">用 Nova 點數兌換 Nova Pro</p><Badge tone="gold">可累加</Badge></div>
              <p className="mt-1 text-xs text-muted">天數越長總價越高；如果目前仍是 Pro，兌換天數會接續到現有到期日，不會覆蓋原本期限。按下兌換前會先顯示扣除的 Nova。</p>
              <p className="mt-2 rounded-xl border border-[#ffc857]/25 bg-[#ffc857]/8 px-3 py-2 text-xs text-[#ffe4a3]">每個方案按鈕都會先顯示本次實際扣除的 Nova，確認後才會兌換。</p>
              <div className="mt-3 grid gap-2 sm:grid-cols-2">
                {proPlans.data?.plans.map((plan) => <Button key={plan.id} variant={plan.days >= 30 ? "gold" : "ghost"} onClick={async () => { if (!confirmNovaSpend(`兌換 Nova Pro ${plan.days} 天`, plan.priceNova, nova.data?.account.balance ?? null)) return; try { const res = await apiPost<{ plan: { days: number; priceNova: number }; balance: number }>("/membership/pro-exchange", { planId: plan.id, requestId: crypto.randomUUID() }); toast.push("success", `已累加 Nova Pro ${res.plan.days} 天，剩餘 ${res.balance} Nova`); await Promise.all([nova.reload(), membership.reload(), me.reload()]); } catch (err) { toast.push("error", errorMessage(err)); } }}>{membership.data?.isPro ? `再加 ${plan.days} 天・✦ ${plan.priceNova} Nova` : `${plan.days} 天・✦ ${plan.priceNova} Nova`}</Button>)}
              </div>
            </div> : <div className="mt-4 rounded-2xl border border-amber-300/25 bg-amber-300/5 p-3 text-sm"><p className="font-semibold text-amber-100">Nova Pro 自行購買目前暫停</p><p className="mt-1 text-xs leading-6 text-muted">管理員正在更新會員購買方案；既有會員資格、管理員授予與優惠碼兌換不受影響。</p></div>}
            <div className="mt-3">
              <Field label="優惠碼">
                <div className="flex gap-2">
                  <Input value={coupon} onChange={(e) => setCoupon(e.target.value.toUpperCase())} placeholder="輸入優惠碼" />
                  <Button
                    onClick={async () => {
                      try {
                        const res = await apiPost<{ kind: string; value: number }>("/coupons/redeem", { code: coupon });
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
              <div className="mt-4 rounded-2xl border border-[#ffc857]/40 bg-[#ffc857]/10 p-4">
                <p className="font-semibold text-[#ffe4a3]">Nova Pro 還有 {renewal.data.daysRemaining} 天到期</p>
                <p className="mt-1 text-xs leading-6 text-muted">Nova Pro 只能由管理員授予或延長。你可以留下續約意願與回饋，管理員會在後台處理。</p>
                <div className="mt-3 grid gap-2"><Field label="是否希望續約"><Select value={renewal.data.request?.wantsRenewal ? "yes" : "no"} onChange={(e) => { const wants = e.target.value === "yes"; void apiPost("/membership/renewal", { wantsRenewal: wants, reason: renewalReason, requestedFeatures: renewalFeatures, otherFeedback: renewalFeedback }).then(() => { toast.push("success", "續約意願已送出"); void renewal.reload(); }).catch((err) => toast.push("error", errorMessage(err))); }}><option value="yes">我想續約</option><option value="no">目前不需要</option></Select></Field><Field label="原因／回饋"><Textarea value={renewalReason || renewal.data.request?.reason || ""} onChange={(e) => setRenewalReason(e.target.value)} placeholder="例如：希望繼續使用 AI 題目分析" /></Field><Field label="想使用的功能"><Input value={renewalFeatures.join("、")} onChange={(e) => setRenewalFeatures(e.target.value.split(/[、,]/).map((v) => v.trim()).filter(Boolean))} placeholder="AI 分析、錯題洞察、每週小考" /></Field><Field label="其他意見"><Textarea value={renewalFeedback || renewal.data.request?.otherFeedback || ""} onChange={(e) => setRenewalFeedback(e.target.value)} /></Field><Button size="sm" onClick={async () => { try { await apiPost("/membership/renewal", { wantsRenewal: true, reason: renewalReason, requestedFeatures: renewalFeatures, otherFeedback: renewalFeedback }); toast.push("success", "續約意願已送出"); await renewal.reload(); } catch (err) { toast.push("error", errorMessage(err)); } }}>送出續約意願</Button></div>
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
              <div className="rounded-xl border border-[var(--line)] bg-white/[.03] p-3"><p className="font-semibold text-[#ffe4a3]">學習與任務</p><p className="mt-1 text-xs leading-5 text-muted">完成每日任務、專注學習與測驗，依活動規則領取 Nova。</p></div>
              <div className="rounded-xl border border-[var(--line)] bg-white/[.03] p-3"><p className="font-semibold text-[#ffe4a3]">成就與挑戰</p><p className="mt-1 text-xs leading-5 text-muted">完成成就、活動或好友挑戰；同一獎勵不會重複發放。</p></div>
              <div className="rounded-xl border border-[var(--line)] bg-white/[.03] p-3"><p className="font-semibold text-[#ffe4a3]">分享邀請</p><p className="mt-1 text-xs leading-5 text-muted">使用有效邀請連結完成註冊，依活動規則讓邀請雙方取得獎勵。</p></div>
              <div className="rounded-xl border border-[var(--line)] bg-white/[.03] p-3"><p className="font-semibold text-[#ffe4a3]">兌換碼與管理員獎勵</p><p className="mt-1 text-xs leading-5 text-muted">輸入管理員發放的 Nova 兌換碼，或由管理員直接贈送；商店與刷卡目前關閉。</p></div>
            </div>
          </Card>

          <Card title="◒ 今日額度使用">
            <div className="space-y-2">
              {membership.data?.quotas.map((q) => (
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
                  {membership.data?.comparison.map((c) => (
                    <tr key={c.feature} className="border-t border-[var(--line)]">
                      <td className="py-1">{c.label}</td>
                      <td className="py-1 text-right tabular-nums">{c.free === 0 ? "—" : c.free}</td>
                      <td className="py-1 text-right tabular-nums text-[#ffd98a]">{c.pro}</td>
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

function vapidKeyToUint8Array(base64String: string): ArrayBuffer {
  const padding = "=".repeat((4 - (base64String.length % 4)) % 4);
  const base64 = (base64String + padding).replace(/-/g, "+").replace(/_/g, "/");
  const raw = window.atob(base64);
  return Uint8Array.from(raw, (char) => char.charCodeAt(0)).buffer as ArrayBuffer;
}

function sameBytes(left: Uint8Array, right: Uint8Array): boolean {
  return left.length === right.length && left.every((value, index) => value === right[index]);
}

export default function ProfilePage() {
  return (
    <Suspense fallback={<p className="text-sm text-muted">載入中…</p>}>
      <ProfileInner />
    </Suspense>
  );
}
