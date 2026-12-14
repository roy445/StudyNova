"use client";

import Link from "next/link";
import { useRouter } from "next/navigation";
import { useState } from "react";
import { NoviAvatar, Wordmark, StarField } from "@/components/brand";
import { PwaOpenGuidance } from "@/components/PwaOpenGuidance";
import { Button, Field, Input, useToast } from "@/components/ui";
import { ApiRequestError, apiPost, errorMessage, trackAnalytics } from "@/lib/api";
import { formatTaipeiDateTime } from "@/lib/date-time";
import type { MaintenanceState } from "@/server/maintenance";

export default function LoginClient({ maintenance }: { maintenance: MaintenanceState | null }) {
  const router = useRouter();
  const toast = useToast();
  const [identifier, setIdentifier] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState<string | null>(null);
  const [pending, setPending] = useState(false);
  const [blocked, setBlocked] = useState<{ userId: string; email: string; reason: string; blockedAt: string | null } | null>(null);
  const [deleted, setDeleted] = useState<{ reason: string; deletedAt: string | null } | null>(null);
  const [showAppealForm, setShowAppealForm] = useState(false);
  const [appeal, setAppeal] = useState({ contactEmail: "", knowsMistake: "", whyChance: "", correctivePlan: "", additionalEvidence: "" });
  const [appealSent, setAppealSent] = useState<string | null>(null);

  async function submit(e: React.FormEvent) {
    e.preventDefault();
    setError(null);
    setDeleted(null);
    setPending(true);
    try {
      const res = await apiPost<{ onboarded: boolean; displayName: string; firstLogin?: boolean }>("/auth/login", { identifier, password });
      trackAnalytics(res.firstLogin ? "first_login" : "login_success", { route: "/login" });
      toast.push("success", `歡迎回來，${res.displayName}！`);
      const requestedNext = new URLSearchParams(window.location.search).get("next");
      const nextUrl = requestedNext ? new URL(requestedNext, window.location.origin) : null;
      const safeNext = requestedNext?.startsWith("/") && nextUrl?.origin === window.location.origin ? `${nextUrl.pathname}${nextUrl.search}${nextUrl.hash}` : null;
      router.replace(res.onboarded ? safeNext ?? "/dashboard" : "/onboarding");
      router.refresh();
    } catch (err) {
      if (err instanceof ApiRequestError && err.code === "AUTH_ACCOUNT_DELETED") {
        const details = err.details as { reason?: string; deletedAt?: string } | undefined;
        setDeleted({ reason: details?.reason ?? err.message, deletedAt: details?.deletedAt ?? null });
        setBlocked(null);
      } else if (err instanceof ApiRequestError && err.code === "AUTH_ACCOUNT_BLOCKED" && err.details && typeof err.details === "object") {
        const details = err.details as { userId?: string; email?: string; reason?: string; blockedAt?: string | null };
        setBlocked({ userId: details.userId ?? "", email: details.email ?? identifier, reason: details.reason ?? "未提供具體原因", blockedAt: details.blockedAt ?? null });
        setShowAppealForm(false);
        setAppealSent(null);
        setAppeal((current) => ({ ...current, contactEmail: details.email ?? current.contactEmail }));
      } else setError(errorMessage(err));
    } finally {
      setPending(false);
    }
  }

  return (
    <div className="auth-screen relative grid min-h-dvh place-items-center overflow-hidden px-4 py-8">
      <StarField count={22} />
      <div className="auth-card anim-pop relative z-10 w-full max-w-md p-6">
        <div className="-mt-16 mb-2 flex justify-center"><NoviAvatar size={72} state="happy" /></div>
        <div className="mb-5 flex flex-col items-center gap-2 text-center">
          <Wordmark size={44} />
          <p className="text-xs text-muted">用 NOVA ID 或 Email 登入你的學習宇宙</p>
        </div>

        <div className="mb-4">
          <PwaOpenGuidance context="login" />
        </div>

        {maintenance?.enabled === true && (
          <div role="status" className="mb-4 rounded-2xl border-2 border-amber-300/40 bg-amber-300/[0.07] px-4 py-3 text-left">
            <p className="text-sm font-bold text-[#92400e]">🚧 網站目前維護中</p>
            <p className="mt-1 text-xs leading-5 text-[#92400e]/80">登入後仍會看到維護畫面，請稍後再來。{maintenance.estimatedRecoveryAt ? `預計恢復時間：${formatTaipeiDateTime(maintenance.estimatedRecoveryAt)}。` : ""}</p>
          </div>
        )}

        {deleted ? (
          <div className="space-y-4"><div className="rounded-2xl border-2 border-slate-300/40 bg-slate-500/10 p-5 text-center"><div className="mx-auto grid h-24 w-24 place-items-center rounded-full border-4 border-slate-300/60 text-6xl" aria-hidden="true">⌫</div><p className="mt-4 text-xs font-bold uppercase tracking-[0.28em] text-[#64748B]">ACCOUNT DELETED</p><h1 className="mt-2 text-2xl font-black text-[#1E293B]">此帳號已遭到刪除</h1><p className="mt-2 text-sm leading-7 text-slate-700">刪除原因：{deleted.reason}</p><p className="mt-1 text-xs text-[#64748B]">刪除日期：{deleted.deletedAt ? new Date(deleted.deletedAt).toLocaleString("zh-TW") : "未記錄"}</p></div><p className="text-center text-sm text-muted">此帳號不可申訴。如需使用 StudyNova，請重新註冊新的帳號。</p><Button type="button" full onClick={() => { setDeleted(null); setError(null); }}>返回登入</Button></div>
        ) : blocked ? (
          <div className="space-y-4">
            <div className="rounded-2xl border-2 border-rose-300/50 bg-[#ffdfe0]/40 p-5 text-center">
              <div className="mx-auto grid h-24 w-24 place-items-center rounded-full border-4 border-rose-300/70 bg-rose-500/20 text-6xl text-[#E5484D]" aria-hidden="true">⛔</div>
              <p className="mt-4 text-xs font-bold uppercase tracking-[0.28em] text-[#E5484D]">ACCOUNT BLOCKED</p>
              <h1 className="mt-2 text-2xl font-black text-[#E5484D]">此帳號已被封鎖</h1>
              <p className="mt-2 text-sm leading-7 text-[#E5484D]/80">封鎖原因：{blocked.reason}</p>
              <p className="mt-1 text-xs text-[#E5484D]/60">封鎖日期：{blocked.blockedAt ? new Date(blocked.blockedAt).toLocaleString("zh-TW") : "未記錄"}</p>
            </div>
            {appealSent ? <div className="rounded-xl border border-emerald-300/30 bg-emerald-400/10 p-4 text-sm leading-7 text-[#0B7A6B]">感謝您的耐心填寫，我們將在 10 日之內給您答覆，敬請留意您的聯絡信箱。<br />申訴編號：{appealSent}</div> : !showAppealForm ? <div className="grid gap-3 sm:grid-cols-2"><Button type="button" size="lg" variant="ghost" className="min-h-14 border border-[#E2E8F0]" onClick={() => { setBlocked(null); setError(null); }}>✓ 我了解了</Button><Button type="button" size="lg" className="min-h-14 bg-[#E5484D] hover:bg-[#B42318]" onClick={() => setShowAppealForm(true)}>✎ 我要申訴</Button></div> : <>
              <p className="text-sm text-muted">請完整填寫以下資料，管理員將在 10 日內審核。</p>
              <Field label="聯絡信箱" required><Input type="email" value={appeal.contactEmail} onChange={(e) => setAppeal({ ...appeal, contactEmail: e.target.value })} required /></Field>
              <Field label="你知道自己可能違反了什麼嗎？" required><textarea className="min-h-24 w-full rounded-xl border border-[var(--line)] bg-[#f1f5f9] p-3 text-sm" value={appeal.knowsMistake} onChange={(e) => setAppeal({ ...appeal, knowsMistake: e.target.value })} required /></Field>
              <Field label="為什麼你覺得應該再給你一次機會？" required><textarea className="min-h-24 w-full rounded-xl border border-[var(--line)] bg-[#f1f5f9] p-3 text-sm" value={appeal.whyChance} onChange={(e) => setAppeal({ ...appeal, whyChance: e.target.value })} required /></Field>
              <Field label="你會如何修正或避免再次發生？" required><textarea className="min-h-24 w-full rounded-xl border border-[var(--line)] bg-[#f1f5f9] p-3 text-sm" value={appeal.correctivePlan} onChange={(e) => setAppeal({ ...appeal, correctivePlan: e.target.value })} required /></Field>
              <Field label="補充說明或證明（選填）"><textarea className="min-h-20 w-full rounded-xl border border-[var(--line)] bg-[#f1f5f9] p-3 text-sm" value={appeal.additionalEvidence} onChange={(e) => setAppeal({ ...appeal, additionalEvidence: e.target.value })} /></Field>
              <div className="flex flex-wrap gap-2"><Button type="button" variant="ghost" onClick={() => setShowAppealForm(false)}>返回</Button><Button type="button" loading={pending} onClick={async () => { setPending(true); setError(null); try { const result = await apiPost<{ ticketNo: string }>("/auth/block-appeals", { userId: blocked.userId, identifier, blockedReason: blocked.reason, ...appeal }); setAppealSent(result.ticketNo); } catch (err) { setError(errorMessage(err)); } finally { setPending(false); } }}>送出申訴</Button></div>
            </>}
            {error && <p className="rounded-xl border border-[#E5484D]/30 bg-[#FFDFE0] px-3 py-2 text-xs text-[#E5484D]">{error}</p>}
          </div>
        ) : <form onSubmit={submit} className="space-y-3">
          <Field label="NOVA ID 或 Email" required>
            <Input value={identifier} onChange={(e) => setIdentifier(e.target.value)} placeholder="NV-XXXX-XXXX 或 you@example.com" autoComplete="username" required />
          </Field>
          <Field label="密碼" required>
            <Input type="password" value={password} onChange={(e) => setPassword(e.target.value)} placeholder="••••••••" autoComplete="current-password" required />
          </Field>

          {error && <p className="rounded-xl border border-[#E5484D]/30 bg-[#FFDFE0] px-3 py-2 text-xs text-[#E5484D]">{error}</p>}

          <Button type="submit" full size="lg" loading={pending}>
            登入
          </Button>
        </form>}

        <div className="mt-4 flex items-center justify-between text-xs text-muted">
          <Link href="/reset-password" className="focus-ring rounded underline">
            忘記密碼？
          </Link>
          <Link href="/register" className="focus-ring rounded underline">
            還沒有帳號？免費註冊
          </Link>
        </div>
      </div>
    </div>
  );
}
