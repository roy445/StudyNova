"use client";

import Link from "next/link";
import { useRouter, useSearchParams } from "next/navigation";
import { useEffect, useRef, useState } from "react";
import { Wordmark, StarField, NoviAvatar } from "@/components/brand";
import { Button, Field, Input, useToast } from "@/components/ui";
import { apiGet, apiPost, errorMessage, shareContent, trackAnalytics } from "@/lib/api";
import { formatTaipeiDateTime } from "@/lib/date-time";
import type { MaintenanceState } from "@/server/maintenance";

type RegistrationControl = { enabled: boolean; reason: string; reopeningAt: string | null; notice: string; updatedAt: string | null };

export default function RegisterClient({ maintenance }: { maintenance: MaintenanceState | null }) {
  const router = useRouter();
  const searchParams = useSearchParams();
  const testerSignup = searchParams.get("tester") === "1";
  const refCode = (searchParams.get("ref") ?? "").trim();
  const [inviterName, setInviterName] = useState<string | null>(null);
  const [inviteeBonus, setInviteeBonus] = useState(30);
  const toast = useToast();
  const [email, setEmail] = useState("");
  const [displayName, setDisplayName] = useState("");
  const [password, setPassword] = useState("");
  const [confirm, setConfirm] = useState("");
  const [error, setError] = useState<string | null>(null);
  const [pending, setPending] = useState(false);
  const [created, setCreated] = useState<{ novaId: string; displayName: string; tester?: boolean } | null>(null);
  const [qr, setQr] = useState<{ svg: string; link: string } | null>(null);
  const [terms, setTerms] = useState<{ version: string; title: string; body: string } | null>(null);
  const [termsReadComplete, setTermsReadComplete] = useState(false);
  const [termsAccepted, setTermsAccepted] = useState(false);
  const [registration, setRegistration] = useState<RegistrationControl | null>(null);
  const termsRef = useRef<HTMLDivElement>(null);
  const registerStartedRef = useRef(false);

  useEffect(() => {
    if (!refCode) return;
    void apiGet<{ valid: boolean; inviterDisplayName: string | null; inviteeNova: number }>(`/referrals/resolve?code=${encodeURIComponent(refCode)}`)
      .then((result) => {
        if (typeof result.inviteeNova === "number") setInviteeBonus(result.inviteeNova);
        if (result.valid && result.inviterDisplayName) setInviterName(result.inviterDisplayName);
      })
      .catch(() => undefined);
  }, [refCode]);

  useEffect(() => {
    trackAnalytics("register_view", { route: "/register" });
    void apiGet<{ registration: RegistrationControl }>("/auth/registration-status")
      .then((result) => setRegistration(result.registration))
      .catch(() => setRegistration({ enabled: true, reason: "", reopeningAt: null, notice: "", updatedAt: null }));
    void apiGet<{ document: { version: string; title: string; body: string } }>("/support/legal/registration_terms")
      .then((result) => setTerms(result.document))
      .catch(() => setError("目前無法載入註冊條款，請稍後再試。"));
  }, []);

  function onTermsScroll() {
    const element = termsRef.current;
    if (element && element.scrollTop + element.clientHeight >= element.scrollHeight - 8) setTermsReadComplete(true);
  }

  async function submit(e: React.FormEvent) {
    e.preventDefault();
    trackAnalytics("register_submit", { route: "/register" });
    setError(null);
    if (password !== confirm) {
      setError("兩次輸入的密碼不一致");
      return;
    }
    if (!terms || !termsReadComplete || !termsAccepted) {
      setError("請先閱讀條款至底部，並勾選同意後再建立帳號。");
      return;
    }
    setPending(true);
    try {
      const res = await apiPost<{ novaId: string; displayName: string; tester?: boolean }>("/auth/register", { email, password, displayName, termsVersion: terms.version, termsReadComplete, termsAccepted, testerSignup, referralCode: refCode || undefined });
      setCreated(res);
      if (typeof window !== "undefined") sessionStorage.setItem("sn-new-account-notification-pending", "1");
      trackAnalytics("register_success", { route: "/register" });
      toast.push("success", "已建立 StudyNova 帳號");
      try {
        setQr(await apiGet<{ svg: string; link: string }>("/account/nova-id-qr"));
      } catch {
        /* QR is optional */
      }
    } catch (err) {
      setError(errorMessage(err));
    } finally {
      setPending(false);
    }
  }

  if (registration && !registration.enabled) {
    return <div className="auth-screen relative grid min-h-dvh place-items-center overflow-hidden px-4 py-8"><StarField count={22} /><div className="auth-card anim-pop relative z-10 w-full max-w-md p-7 text-center"><div className="mx-auto grid h-16 w-16 place-items-center rounded-full border border-amber-300/40 bg-amber-300/10 text-3xl">🔒</div><h1 className="mt-4 text-2xl font-black">目前暫停新會員註冊</h1><p className="mt-3 text-sm leading-7 text-muted">StudyNova 目前暫時沒有開放新的會員註冊。</p>{registration.reason && <p className="mt-3 rounded-xl border border-amber-300/20 bg-amber-300/5 p-3 text-sm text-[#92400e]">{registration.reason}</p>}{registration.notice && <p className="mt-3 text-sm leading-6 text-muted">{registration.notice}</p>}{registration.reopeningAt && <p className="mt-4 text-xs text-muted">預計重新開放：{new Date(registration.reopeningAt).toLocaleString("zh-TW")}</p>}<Link href="/login" className="mt-6 inline-flex min-h-11 w-full items-center justify-center rounded-full bg-[#0E9F8A] px-4 py-3 text-sm font-bold text-white">返回登入</Link></div></div>;
  }

  if (created) {
    return (
      <div className="auth-screen relative grid min-h-dvh place-items-center overflow-hidden px-4 py-8">
        <StarField count={26} />
        <div className="auth-card anim-pop relative z-10 w-full max-w-md p-6 text-center">
          <div className="flex justify-center">
            <NoviAvatar size={92} state="cheer" />
          </div>
          <h1 className="mt-3 text-xl font-bold">歡迎加入 StudyNova</h1>
          <p className="mt-1 text-sm text-muted">{created.displayName}，{created.tester ? "你的測試員身分與帳號已建立" : "你的專屬身分已建立"}</p>

          {maintenance?.enabled === true && (
            <div role="status" className="mt-4 rounded-2xl border-2 border-amber-300/40 bg-amber-300/[0.07] px-4 py-3 text-left">
              <p className="text-sm font-bold text-[#92400e]">🚧 網站目前維護中</p>
              <p className="mt-1 text-xs leading-5 text-[#92400e]/80">完成設定後仍會看到維護畫面，請稍後再來。{maintenance.estimatedRecoveryAt ? `預計恢復時間：${formatTaipeiDateTime(maintenance.estimatedRecoveryAt)}。` : ""}</p>
            </div>
          )}

          <div className="mt-4 rounded-2xl border border-[#0E9F8A]/40 bg-[#EAF7F5] px-4 py-3">
            <p className="text-[11px] tracking-widest text-muted">你的 NOVA ID</p>
            <p className="text-2xl font-extrabold tracking-[0.14em] text-[#0b6fa4]">{created.novaId}</p>
          </div>

          {qr && (
            <div
              className="mx-auto mt-3 w-32 overflow-hidden rounded-xl bg-white p-2"
              dangerouslySetInnerHTML={{ __html: qr.svg }}
            />
          )}

          <div className="mt-4 grid grid-cols-2 gap-2">
            <Button
              variant="ghost"
              onClick={async () => {
                await navigator.clipboard.writeText(created.novaId);
                toast.push("success", "已複製 NOVA ID");
              }}
            >
              複製 ID
            </Button>
            <Button
              variant="ghost"
              onClick={async () => {
                const res = await shareContent({
                  title: "加我 StudyNova 好友",
                  text: `我的 NOVA ID 是 ${created.novaId}，一起用 StudyNova AI 讀書吧！`,
                  url: qr?.link ?? window.location.origin,
                });
                toast.push("success", res === "copied" ? "已複製分享內容" : "已開啟分享");
              }}
            >
              分享
            </Button>
          </div>

          <Button full size="lg" className="mt-3" onClick={() => router.replace(created.tester ? "/tester" : "/onboarding")}>
            下一步：設定學習目標 →
          </Button>
        </div>
      </div>
    );
  }

  return (
    <div className="auth-screen relative grid min-h-dvh place-items-center overflow-hidden px-4 py-8">
      <StarField count={22} />
      <div className="auth-card anim-pop relative z-10 w-full max-w-md p-6">
        <div className="mb-5 flex flex-col items-center gap-2 text-center">
          <Wordmark size={44} />
          <p className="text-xs text-muted">建立帳號後系統會自動產生你的 NOVA ID（不需要 Email 驗證）</p>
          {testerSignup && <div className="mt-2 rounded-xl border border-violet-300/30 bg-violet-300/10 px-3 py-2 text-left text-xs leading-5 text-[#6d28d9]"><strong>測試員註冊注意事項</strong><br />註冊完成後會自動加入測試員 Beta 身分組；請先閱讀指南、不要上傳含個資的測試圖片，並使用回報中心或心得看板回報問題。</div>}
          {refCode && inviterName && <div className="mt-2 rounded-xl border border-[#0E9F8A]/30 bg-[#EAF7F5] px-3 py-2 text-left text-xs leading-5 text-[#0B7A6B]"><strong>🎁 好友 {inviterName} 邀請你加入 StudyNova</strong><br />完成註冊即可獲得 {inviteeBonus} Nova 迎新獎勵，邀請你的好友也會獲得獎勵。</div>}
          {refCode && !inviterName && <div className="mt-2 rounded-xl border border-[#e2e8f0] bg-[#f7f9fc] px-3 py-2 text-left text-xs leading-5 text-muted">你是透過好友邀請連結來到這裡的。完成註冊即可獲得迎新獎勵。</div>}
        </div>

        {maintenance?.enabled === true && (
          <div role="status" className="mb-4 rounded-2xl border-2 border-amber-300/40 bg-amber-300/[0.07] px-4 py-3 text-left">
            <p className="text-sm font-bold text-[#92400e]">🚧 網站目前維護中</p>
            <p className="mt-1 text-xs leading-5 text-[#92400e]/80">註冊後仍會看到維護畫面，請稍後再來。{maintenance.estimatedRecoveryAt ? `預計恢復時間：${formatTaipeiDateTime(maintenance.estimatedRecoveryAt)}。` : ""}</p>
          </div>
        )}

        <form onSubmit={submit} onFocus={() => { if (!registerStartedRef.current) { registerStartedRef.current = true; trackAnalytics("register_started", { route: "/register" }); } }} className="space-y-3">
          <section className="rounded-2xl border border-[#0E9F8A]/25 bg-[#F4FAF9] p-3 text-left">
            <h2 className="text-sm font-semibold">{terms?.title ?? "註冊條款與使用規範"}</h2>
            <p className="mt-1 text-[11px] text-muted">請完整閱讀條款內容（版本 {terms?.version ?? "載入中"}）。</p>
            <div ref={termsRef} onScroll={onTermsScroll} className="mt-2 max-h-64 whitespace-pre-wrap overflow-y-auto rounded-xl border border-[#e2e8f0] bg-[#f1f5f9] p-3 text-xs leading-6 text-muted sm:max-h-72">
              {terms?.body ?? "條款載入中…"}
            </div>
            <label className="mt-3 flex items-start gap-2 text-xs">
              <input type="checkbox" disabled={!termsReadComplete} checked={termsAccepted} onChange={(event) => setTermsAccepted(event.target.checked)} className="mt-0.5 accent-[#0E9F8A]" />
              <span className={!termsReadComplete ? "text-muted" : "text-[#1E293B]"}>{termsReadComplete ? "我已閱讀並同意註冊條款與使用規範" : "請先滑動條款閱讀區至底部"}</span>
            </label>
          </section>
          <Field label="顯示名稱" required>
            <Input value={displayName} onChange={(e) => setDisplayName(e.target.value)} placeholder="例如：小星" maxLength={40} required />
          </Field>
          <Field label="Email" required hint="用於忘記密碼時驗證身分">
            <Input type="email" value={email} onChange={(e) => setEmail(e.target.value)} placeholder="you@example.com" autoComplete="email" required />
          </Field>
          <Field label="密碼" required hint="至少 8 個字元">
            <Input type="password" value={password} onChange={(e) => setPassword(e.target.value)} minLength={8} autoComplete="new-password" required />
          </Field>
          <Field label="確認密碼" required>
            <Input type="password" value={confirm} onChange={(e) => setConfirm(e.target.value)} minLength={8} autoComplete="new-password" required />
          </Field>

          {error && <p className="rounded-xl border border-[#E5484D]/30 bg-[#FFDFE0] px-3 py-2 text-xs text-[#E5484D]">{error}</p>}

          <Button type="submit" full size="lg" loading={pending} disabled={!termsReadComplete || !termsAccepted}>
            建立我的 NOVA ID
          </Button>
        </form>

        <p className="mt-4 text-center text-xs text-muted">
          已經有帳號？{" "}
          <Link href="/login" className="focus-ring rounded underline">
            前往登入
          </Link>
        </p>
      </div>
    </div>
  );
}
