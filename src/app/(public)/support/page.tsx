"use client";

import Link from "next/link";
import { Suspense, useEffect, useState } from "react";
import { useSearchParams } from "next/navigation";
import { Badge, Button, Card, EmptyState, Field, Input, Select, Skeleton, Tabs, Textarea, useToast } from "@/components/ui";
import { NoviAvatar } from "@/components/brand";
import { apiGet, apiSend, errorMessage, useApi } from "@/lib/api";
import { formatReportPrefill, resolveReportPageUrl } from "@/lib/report";
import { SUPPORT_CATEGORY_FIELDS, SUPPORT_DESCRIPTION_HINTS, SUPPORT_TECH_CATEGORIES, filterSupportDetails } from "@/lib/support-form";

type Issue = {
  id: string;
  ticketNo: string;
  category: string;
  categoryLabel: string;
  severity: string;
  title: string;
  description: string;
  errorCode: string;
  status: string;
  statusLabel: string;
  adminNote: string;
  createdAt: string;
  resolvedAt: string | null;
};

const CATEGORIES = [
  ["bug", "功能異常 / Bug"],
  ["ai", "AI 回應問題"],
  ["account", "帳號與登入"],
  ["weekly", "每週小考"],
  ["content", "教材／題目內容錯誤"],
  ["tester", "測試員 Beta 回報"],
  ["membership", "Nova / 會員 / 點數"],
  ["suggestion", "功能建議"],
  ["other", "其他"],
];

const SEVERITIES = [
  ["low", "輕微（不影響使用）"],
  ["normal", "一般"],
  ["high", "嚴重（功能無法使用）"],
  ["blocker", "完全無法使用"],
];

// 描述欄位標籤依分類變化：功能建議不是「問題與重現步驟」。
const DESCRIPTION_LABELS: Record<string, string> = {
  bug: "詳細描述與重現步驟",
  ai: "AI 回應問題描述",
  account: "帳號狀況描述",
  weekly: "每週小考問題描述",
  content: "教材／題目錯誤描述",
  tester: "測試回報描述",
  membership: "Nova／會員問題描述",
  suggestion: "功能建議內容",
  other: "詳細描述",
};

const STATUS_TONE: Record<string, "muted" | "cyan" | "green" | "rose"> = {
  open: "muted",
  in_progress: "cyan",
  resolved: "green",
  rejected: "rose",
  duplicate: "muted",
};

function SupportInner() {
  const toast = useToast();
  const params = useSearchParams();
  const [tab, setTab] = useState(params.get("tab") ?? "new");
  const me = useApi<{ user: { displayName: string; novaId: string; email: string } | null }>("/auth/me");
  const mine = useApi<{ issues: Issue[] }>(tab === "mine" && me.data?.user ? "/support/issues" : null, [tab, me.data?.user]);

  // Context passed by ?page= / ?from= / ?details= (see src/lib/report.ts).
  // Prefilled once on mount, fully editable — the user sees exactly what
  // will be sent and can add their own words or delete the block.
  const prefillActive = Boolean(params.get("details") || params.get("page"));
  const [form, setForm] = useState({
    category: "bug",
    severity: "normal",
    title: params.get("topic") ?? "",
    description: formatReportPrefill({
      page: params.get("page"),
      from: params.get("from"),
      details: params.get("details"),
    }),
    errorCode: params.get("code") ?? "",
    requestId: "",
    contactEmail: "",
    // 分類補充欄位（依分類顯示不同欄位，見 SUPPORT_CATEGORY_FIELDS）；切換分類時保留。
    details: {} as Record<string, string>,
  });
  const [file, setFile] = useState<File | null>(null);
  const [pending, setPending] = useState(false);
  const [created, setCreated] = useState<{ ticketNo: string } | null>(null);
  const [track, setTrack] = useState("");
  const [tracked, setTracked] = useState<Issue | null>(null);
  const [codeInfo, setCodeInfo] = useState<{ message: string; hint: string } | null>(null);

  useEffect(() => {
    const code = form.errorCode.trim().toUpperCase();
    if (code.length < 6) return;
    let alive = true;
    apiGet<{ definition: { message: string; hint: string } | null }>(`/support/error-codes?code=${encodeURIComponent(code)}`)
      .then((r) => alive && setCodeInfo(r.definition))
      .catch(() => alive && setCodeInfo(null));
    return () => {
      alive = false;
    };
  }, [form.errorCode]);

  // 帳號類回報：登入後自動帶入 NOVA ID 與註冊 Email（可再改）。
  // 用 derived value 顯示預設值，不在 effect 裡 setState；使用者一旦輸入
  // （包含清空）就以 form.details 為準，不會被預設值覆寫。
  const accountDetailDefaults: Record<string, string> =
    form.category === "account" && me.data?.user
      ? { novaId: me.data.user.novaId ?? "", regEmail: me.data.user.email ?? "" }
      : {};
  const effectiveDetails = { ...accountDetailDefaults, ...form.details };

  async function submit(e: React.FormEvent) {
    e.preventDefault();
    const title = form.title.trim();
    const description = form.description.trim();
    if (title.length < 4 || description.length < 10) {
      toast.push("error", `請填寫至少 4 個字的標題，以及至少 10 個字的${DESCRIPTION_LABELS[form.category] ?? DESCRIPTION_LABELS.other}`);
      return;
    }
    // 這個分類的必填補充欄位（例如功能異常的重現步驟、每週小考的週次）。
    const details = filterSupportDetails(form.category, effectiveDetails);
    for (const field of SUPPORT_CATEGORY_FIELDS[form.category] ?? []) {
      if (field.required && !(details[field.key] ?? "").trim()) {
        toast.push("error", `請填寫「${field.label}」`);
        return;
      }
    }
    setPending(true);
    try {
      // When the report was opened from another page (?from=/english-reader),
      // record that page as the origin instead of this /support URL.
      const reportFrom = resolveReportPageUrl(params.get("from"));
      const fields = {
        ...form,
        // 功能建議沒有嚴重程度：欄位隱藏，送出固定用 low，避免切換分類前
        // 選的 high／blocker 被誤送成建議的嚴重程度。
        severity: form.category === "suggestion" ? "low" : form.severity,
        title,
        description,
        details,
        pageUrl: reportFrom && typeof window !== "undefined" ? `${window.location.origin}${reportFrom}` : typeof window !== "undefined" ? window.location.href : "",
      };
      let body: FormData | typeof fields;
      if (file) {
        const fd = new FormData();
        // FormData 只能傳字串：details 用 JSON 字串傳，後端會解析（見 support-routes）。
        Object.entries(fields).forEach(([k, v]) => fd.append(k, k === "details" ? JSON.stringify(v) : String(v)));
        fd.append("attachment", file);
        body = fd;
      } else {
        body = fields;
      }
      const res = await apiSend<{ ticketNo: string }>("/support/issues", "POST", body);
      setCreated(res);
      toast.push("success", `已送出，單號 ${res.ticketNo}`);
      setForm({ category: "bug", severity: "normal", title: "", description: "", errorCode: "", requestId: "", contactEmail: "", details: {} });
      setFile(null);
    } catch (err) {
      toast.push("error", errorMessage(err));
    } finally {
      setPending(false);
    }
  }

  if (created) {
    return (
      <Card className="mx-auto max-w-lg text-center">
        <div className="flex justify-center">
          <NoviAvatar size={90} state="success" />
        </div>
        <h1 className="mt-3 text-xl font-bold">✅ 我們已收到你的回報</h1>
        <p className="mt-1 text-sm text-muted">管理員會盡快處理，狀態更新時會通知你。</p>
        <div className="mt-4 rounded-2xl border border-[var(--mint-teal)]/40 bg-[var(--mint-teal)]/10 px-4 py-3">
          <p className="text-[11px] tracking-widest text-muted">你的回報單號</p>
          <p className="font-mono text-xl font-bold text-[var(--mint-teal-dark)]">{created.ticketNo}</p>
        </div>
        <div className="mt-4 flex flex-wrap justify-center gap-2">
          <Button
            variant="ghost"
            onClick={async () => {
              await navigator.clipboard.writeText(created.ticketNo);
              toast.push("success", "已複製單號");
            }}
          >
            複製單號
          </Button>
          <Button
            variant="ghost"
            onClick={() => {
              setTrack(created.ticketNo);
              setCreated(null);
              setTab("track");
            }}
          >
            追蹤進度
          </Button>
          <Button onClick={() => setCreated(null)}>再送出一則回報</Button>
        </div>
      </Card>
    );
  }

  return (
    <div className="space-y-4">
      <header className="space-y-1">
        <h1 className="text-2xl font-bold">回報問題</h1>
        <p className="text-sm text-muted">
          遇到 Bug、AI 回答怪怪的、題目內容錯誤或想許願新功能，都可以在這裡告訴我們。先看看{" "}
          <Link href="/faq" className="underline">
            常見問題
          </Link>{" "}
          說不定更快。
        </p>
      </header>

      <Tabs
        tabs={[
          { key: "new", label: "我要回報", icon: "📮" },
          { key: "mine", label: "我的回報", icon: "📋" },
          { key: "track", label: "用單號查詢", icon: "🔎" },
        ]}
        active={tab}
        onChange={setTab}
      />

      {tab === "new" && (
        <Card>
          <form onSubmit={submit} className="space-y-3">
            <div className={`grid gap-3 ${form.category === "suggestion" ? "" : "sm:grid-cols-2"}`}>
              <Field label={form.category === "suggestion" ? "分類" : "問題分類"} required>
                <Select value={form.category} onChange={(e) => setForm({ ...form, category: e.target.value })}>
                  {CATEGORIES.map(([k, l]) => (
                    <option key={k} value={k}>
                      {l}
                    </option>
                  ))}
                </Select>
              </Field>
              {form.category !== "suggestion" && (
                <Field label="嚴重程度" required>
                  <Select value={form.severity} onChange={(e) => setForm({ ...form, severity: e.target.value })}>
                    {SEVERITIES.map(([k, l]) => (
                      <option key={k} value={k}>
                        {l}
                      </option>
                    ))}
                  </Select>
                </Field>
              )}
            </div>

            {/* Wei 2026-12-13 21:43：依問題分類顯示不同的欄位。切換分類時共用欄位
                （標題／描述；嚴重程度功能建議不顯示）保留，補充欄位的值也保留在 state 裡，切回來還在。 */}
            {(SUPPORT_CATEGORY_FIELDS[form.category] ?? []).length > 0 && (
              <div className="space-y-3 rounded-2xl border border-[var(--line)] bg-[var(--mint-surface-2)] p-3">
                <p className="text-xs font-bold text-muted">這個分類需要補充的資訊</p>
                {(SUPPORT_CATEGORY_FIELDS[form.category] ?? []).map((field) => (
                  <Field key={field.key} label={field.label} required={field.required} hint={field.hint}>
                    {field.type === "textarea" ? (
                      <Textarea value={effectiveDetails[field.key] ?? ""} onChange={(e) => setForm({ ...form, details: { ...form.details, [field.key]: e.target.value } })} placeholder={field.placeholder} maxLength={field.maxLength} required={field.required} className="!min-h-[90px]" />
                    ) : field.type === "select" ? (
                      <Select value={effectiveDetails[field.key] ?? ""} onChange={(e) => setForm({ ...form, details: { ...form.details, [field.key]: e.target.value } })} required={field.required}>
                        <option value="">請選擇</option>
                        {field.options?.map((o) => (
                          <option key={o.value} value={o.value}>
                            {o.label}
                          </option>
                        ))}
                      </Select>
                    ) : (
                      <Input value={effectiveDetails[field.key] ?? ""} onChange={(e) => setForm({ ...form, details: { ...form.details, [field.key]: e.target.value } })} placeholder={field.placeholder} maxLength={field.maxLength} required={field.required} />
                    )}
                  </Field>
                ))}
              </div>
            )}

            <Field label="標題" required hint={form.category === "suggestion" ? "用一句話說明你的建議，例如「希望單字卡可以自己選要複習的範圍」" : "用一句話描述問題，例如「上傳 PDF 教材後一直顯示處理中」"}>
              <Input value={form.title} onChange={(e) => setForm({ ...form, title: e.target.value })} maxLength={120} required minLength={4} />
            </Field>

            {prefillActive && (
              <div className="rounded-xl border border-[var(--mint-teal)]/40 bg-[var(--mint-teal)]/10 px-3 py-2 text-xs leading-5">
                <p className="font-medium">系統已自動帶入問題資訊（來源頁面、文件、失敗原因）。</p>
                <p className="mt-0.5 text-muted">你可以直接送出，或在下方補充你遇到的情況；也可以把帶入的內容刪掉，改寫自己的話。</p>
              </div>
            )}

            <Field label={DESCRIPTION_LABELS[form.category] ?? DESCRIPTION_LABELS.other} required hint={SUPPORT_DESCRIPTION_HINTS[form.category] ?? SUPPORT_DESCRIPTION_HINTS.other}>
              <Textarea value={form.description} onChange={(e) => setForm({ ...form, description: e.target.value })} className="!min-h-[150px]" required minLength={10} maxLength={4000} />
            </Field>

            {(SUPPORT_TECH_CATEGORIES.has(form.category) || form.errorCode.trim().length > 0) && (
              <div className="grid gap-3 sm:grid-cols-2">
                <Field label="錯誤代碼（選填）" hint="畫面上顯示的 SN-XXX-#### 代碼">
                  <Input value={form.errorCode} onChange={(e) => setForm({ ...form, errorCode: e.target.value.toUpperCase() })} placeholder="SN-AI-6001" className="font-mono" />
                </Field>
                <Field label="追蹤編號（選填）" hint="錯誤訊息中的 REQ-XXXXXXXXXX">
                  <Input value={form.requestId} onChange={(e) => setForm({ ...form, requestId: e.target.value.toUpperCase() })} placeholder="REQ-XXXXXXXXXX" className="font-mono" />
                </Field>
              </div>
            )}

            {codeInfo && (
              <div className="rounded-xl border border-[var(--mint-teal)]/40 bg-[var(--mint-teal)]/10 px-3 py-2 text-xs">
                <p className="font-medium">{codeInfo.message}</p>
                <p className="mt-0.5 text-muted">💡 {codeInfo.hint}</p>
              </div>
            )}

            {!me.data?.user && (
              <Field label="聯絡 Email" required hint="未登入時必填，我們才能回覆你">
                <Input type="email" value={form.contactEmail} onChange={(e) => setForm({ ...form, contactEmail: e.target.value })} placeholder="you@example.com" />
              </Field>
            )}

            <Field label="截圖（選填，最大 15MB）">
              <input
                type="file"
                accept="image/*,.txt"
                onChange={(e) => setFile(e.target.files?.[0] ?? null)}
                className="w-full rounded-xl border border-[var(--line)] bg-[var(--mint-surface-2)] px-3 py-2 text-xs"
              />
            </Field>

            <p className="rounded-xl bg-[var(--mint-surface-2)] p-2.5 text-[11px] text-muted">
              送出時會一併記錄你的瀏覽器資訊與目前頁面網址，用於重現問題。我們不會蒐集你的密碼或任何金鑰。詳見{" "}
              <Link href="/privacy" className="underline">
                隱私權政策
              </Link>
              。
            </p>

            <Button type="submit" full size="lg" loading={pending}>
              送出回報
            </Button>
          </form>
        </Card>
      )}

      {tab === "mine" && (
        <Card title="📋 我的回報紀錄">
          {!me.data?.user && (
            <EmptyState
              icon="🔐"
              title="請先登入才能查看回報紀錄"
              hint="未登入送出的回報，可以改用「用單號查詢」。"
              action={
                <Link href="/login">
                  <Button size="sm">前往登入</Button>
                </Link>
              }
            />
          )}
          {mine.loading && <Skeleton lines={4} />}
          <div className="space-y-2">
            {mine.data?.issues.map((i) => (
              <div key={i.id} className="glass-soft p-3">
                <div className="flex flex-wrap items-center justify-between gap-2">
                  <span className="font-mono text-xs text-[var(--mint-teal-dark)]">{i.ticketNo}</span>
                  <Badge tone={STATUS_TONE[i.status] ?? "muted"}>{i.statusLabel}</Badge>
                </div>
                <p className="mt-1 text-sm font-medium">{i.title}</p>
                <p className="mt-0.5 line-clamp-2 text-xs text-muted">{i.description}</p>
                <div className="mt-1.5 flex flex-wrap items-center gap-2 text-[11px] text-muted">
                  <span>{i.categoryLabel}</span>
                  {i.errorCode && <span className="font-mono">{i.errorCode}</span>}
                  <span>{new Date(i.createdAt).toLocaleString("zh-TW")}</span>
                </div>
                {i.adminNote && <p className="mt-2 rounded-lg bg-[var(--mint-teal)]/10 p-2 text-xs">管理員回覆：{i.adminNote}</p>}
              </div>
            ))}
            {me.data?.user && !mine.loading && !mine.data?.issues.length && <EmptyState icon="📭" title="你還沒有回報過問題" />}
          </div>
        </Card>
      )}

      {tab === "track" && (
        <Card title="🔎 用單號查詢進度">
          <div className="flex flex-wrap gap-2">
            <Input value={track} onChange={(e) => setTrack(e.target.value.toUpperCase())} placeholder="SN-T-20260902-AB12" className="min-w-[220px] flex-1 font-mono" />
            <Button
              onClick={async () => {
                try {
                  const res = await apiGet<{ issue: Issue }>(`/support/issues/${encodeURIComponent(track.trim())}`);
                  setTracked(res.issue);
                } catch (err) {
                  setTracked(null);
                  toast.push("error", errorMessage(err));
                }
              }}
            >
              查詢
            </Button>
          </div>
          {tracked && (
            <div className="glass-soft mt-3 p-3">
              <div className="flex flex-wrap items-center justify-between gap-2">
                <span className="font-mono text-xs text-[var(--mint-teal-dark)]">{tracked.ticketNo}</span>
                <Badge tone={STATUS_TONE[tracked.status] ?? "muted"}>{tracked.statusLabel}</Badge>
              </div>
              <p className="mt-1 text-sm font-medium">{tracked.title}</p>
              <p className="mt-1 whitespace-pre-wrap text-xs text-muted">{tracked.description}</p>
              {tracked.adminNote && <p className="mt-2 rounded-lg bg-[var(--mint-teal)]/10 p-2 text-xs">管理員回覆：{tracked.adminNote}</p>}
            </div>
          )}
        </Card>
      )}
    </div>
  );
}

export default function SupportPage() {
  return (
    <Suspense fallback={<p className="text-sm text-muted">載入中…</p>}>
      <SupportInner />
    </Suspense>
  );
}
