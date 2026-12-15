"use client";

import Link from "next/link";
import { useRouter, useSearchParams } from "next/navigation";
import { useEffect, useRef, useState } from "react";
import { Wordmark, StarField, NoviAvatar } from "@/components/brand";
import { Button, Field, Input, useToast } from "@/components/ui";
import { ApiRequestError, apiGet, apiPost, errorMessage, shareContent, trackAnalytics } from "@/lib/api";
import { assessEmailAddress } from "@/lib/email-address";
import { formatTaipeiDateTime } from "@/lib/date-time";
import type { MaintenanceState } from "@/server/maintenance";

type RegistrationControl = { enabled: boolean; reason: string; reopeningAt: string | null; notice: string; updatedAt: string | null };
type PendingVerification = { pendingVerification: true; email: string; expiresAt: string; resendAvailableAt: string; alreadySent?: boolean; message: string };

export default function RegisterClient({ maintenance }: { maintenance: MaintenanceState | null }) {
  const router = useRouter();
  const searchParams = useSearchParams();
  const testerSignup = searchParams.get("tester") === "1";
  const refCode = (searchParams.get("ref") ?? "").trim();
  // 大改版體驗領取：註冊完成後回到領取頁（只接受站內領取路徑，避免開放轉址）。
  const requestedNext = searchParams.get("next") ?? "";
  const safeNext = requestedNext.startsWith("/experience/claim?") ? requestedNext : null;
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
  const [verification, setVerification] = useState<PendingVerification | null>(null);
  const [verificationCode, setVerificationCode] = useState("");
  const [verificationError, setVerificationError] = useState<string | null>(null);
  const [verifying, setVerifying] = useState(false);
  const [resending, setResending] = useState(false);
  const [typoSuggestion, setTypoSuggestion] = useState<{ email: string; suggestedEmail: string } | null>(null);
  const [nowMs, setNowMs] = useState(() => Date.now());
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

  useEffect(() => {
    if (!verification) return;
    const timer = window.setInterval(() => setNowMs(Date.now()), 1000);
    return () => window.clearInterval(timer);
  }, [verification]);

  function onTermsScroll() {
    const element = termsRef.current;
    if (element && element.scrollTop + element.clientHeight >= element.scrollHeight - 8) setTermsReadComplete(true);
  }

  async function submitRegistration(nextEmail = email, confirmTypoDomain = false) {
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
    const assessment = assessEmailAddress(nextEmail);
    if (assessment.reason === "invalid_syntax") {
      setError("Email 格式不正確，請確認後再試。");
      return;
    }
    if (assessment.disposable) {
      setError("不接受一次性／臨時 Email，請改用你長期使用、能正常收信的 Email。");
      return;
    }
    if (assessment.suggestedEmail && !confirmTypoDomain) {
      setTypoSuggestion({ email: assessment.normalizedEmail, suggestedEmail: assessment.suggestedEmail });
      return;
    }
    setPending(true);
    try {
      const res = await apiPost<PendingVerification>("/auth/register", {
        email: assessment.normalizedEmail,
        password,
        displayName,
        termsVersion: terms.version,
        termsReadComplete,
        termsAccepted,
        testerSignup,
        referralCode: refCode || undefined,
        confirmTypoDomain,
      });
      setEmail(res.email);
      setTypoSuggestion(null);
      setVerification(res);
      setVerificationCode("");
      setVerificationError(null);
      setNowMs(Date.now());
      trackAnalytics("register_verification_sent", { route: "/register" });
      toast.push("success", res.alreadySent ? "驗證信已寄出，請輸入驗證碼" : "驗證碼已寄出");
    } catch (err) {
      if (err instanceof ApiRequestError && err.code === "SN-AUTH-1020") {
        const details = err.details as { email?: string; suggestedEmail?: string } | undefined;
        if (details?.suggestedEmail) {
          setTypoSuggestion({ email: details.email ?? assessment.normalizedEmail, suggestedEmail: details.suggestedEmail });
          return;
        }
      }
      if (err instanceof ApiRequestError && err.code === "SN-AUTH-1028") {
        const details = err.details as { email?: string; sendFailed?: boolean } | undefined;
        if (details?.sendFailed) {
          const failedEmail = details.email ?? assessment.normalizedEmail;
          setEmail(failedEmail);
          setVerification({
            pendingVerification: true,
            email: failedEmail,
            expiresAt: new Date(Date.now() + 10 * 60_000).toISOString(),
            resendAvailableAt: new Date().toISOString(),
            message: "驗證信尚未成功寄出，帳號還沒有建立。請確認 Email 能正常收信後，再重新寄送。",
          });
          setVerificationError(errorMessage(err));
          return;
        }
      }
      setError(errorMessage(err));
    } finally {
      setPending(false);
    }
  }

  async function submit(e: React.FormEvent) {
    e.preventDefault();
    await submitRegistration();
  }

  async function verifyCode(e: React.FormEvent) {
    e.preventDefault();
    if (!verification) return;
    setVerificationError(null);
    if (!/^\d{6}$/.test(verificationCode.trim())) {
      setVerificationError("請輸入信中的 6 位數驗證碼。");
      return;
    }
    setVerifying(true);
    try {
      const res = await apiPost<{ novaId: string; displayName: string; tester?: boolean }>("/auth/register/verify", {
        email: verification.email,
        code: verificationCode.trim(),
      });
      setCreated(res);
      setVerification(null);
      if (typeof window !== "undefined") sessionStorage.setItem("sn-new-account-notification-pending", "1");
      trackAnalytics("register_success", { route: "/register" });
      toast.push("success", "Email 驗證完成，帳號已建立");
      try {
        setQr(await apiGet<{ svg: string; link: string }>("/account/nova-id-qr"));
      } catch {
        /* QR is optional */
      }
    } catch (err) {
      setVerificationError(errorMessage(err));
    } finally {
      setVerifying(false);
    }
  }

  async function resendCode() {
    if (!verification) return;
    setVerificationError(null);
    setResending(true);
    try {
      const res = await apiPost<PendingVerification>("/auth/register/resend", { email: verification.email });
      setVerification(res);
      setVerificationCode("");
      setNowMs(Date.now());
      toast.push("success", "新的驗證碼已寄出，舊驗證碼已失效");
    } catch (err) {
      setVerificationError(errorMessage(err));
    } finally {
      setResending(false);
    }
  }

  if (verification && !created) {
    const resendWaitSeconds = Math.max(0, Math.ceil((new Date(verification.resendAvailableAt).getTime() - nowMs) / 1000));
    return (
      <div className="auth-screen relative grid min-h-dvh place-items-center overflow-hidden px-4 py-8">
        <StarField count={22} />
        <div className="auth-card anim-pop relative z-10 w-full max-w-md p-6">
          <div className="mb-5 flex flex-col items-center gap-2 text-center">
            <Wordmark size={44} />
            <h1 className="text-xl font-bold">輸入 Email 驗證碼</h1>
            <p className="break-all text-sm leading-6 text-muted">
              我們已寄出 6 位數驗證碼到 <strong className="text-[#0b6fa4]">{verification.email}</strong>。
              驗證完成後，帳號才會正式建立。
            </p>
          </div>

          <div className="rounded-2xl border border-amber-300/40 bg-amber-50 px-4 py-3 text-sm leading-6 text-[#92400e]">
            如果收件匣沒看到，請檢查<strong>垃圾郵件</strong>或<strong>促銷內容</strong>資料夾。驗證碼 10 分鐘內有效，請輸入最新一封驗證信裡的驗證碼。
          </div>

          <form onSubmit={verifyCode} className="mt-4 space-y-3">
            <Field label="6 位數驗證碼" required hint="可以直接貼上驗證碼">
              <Input
                value={verificationCode}
                onChange={(event) => setVerificationCode(event.target.value.replace(/\D/g, "").slice(0, 6))}
                placeholder="000000"
                inputMode="numeric"
                autoComplete="one-time-code"
                pattern="[0-9]{6}"
                maxLength={6}
                required
                className="text-center text-2xl font-black tracking-[0.35em]"
              />
            </Field>

            {verificationError && (
              <p className="rounded-xl border border-[#E5484D]/30 bg-[#FFDFE0] px-3 py-2 text-xs leading-5 text-[#E5484D]">
                {verificationError}
              </p>
            )}

            <Button type="submit" full size="lg" loading={verifying} disabled={verificationCode.length !== 6}>
              完成驗證，建立帳號
            </Button>
          </form>

          <div className="mt-3 grid grid-cols-1 gap-2 sm:grid-cols-2">
            <Button variant="ghost" onClick={() => void resendCode()} loading={resending} disabled={resendWaitSeconds > 0}>
              {resendWaitSeconds > 0 ? `${resendWaitSeconds} 秒後可重新寄送` : "重新寄送驗證碼"}
            </Button>
            <Button
              variant="ghost"
              onClick={() => {
                setVerification(null);
                setVerificationCode("");
                setVerificationError(null);
              }}
            >
              返回修改 Email
            </Button>
          </div>

          <p className="mt-4 text-center text-xs leading-5 text-muted">
            Email 打錯或一直收不到？請返回修改 Email，或透過
            <Link href="/support" className="focus-ring mx-1 rounded underline">客服／回報問題</Link>
            聯絡我們。
          </p>
        </div>
      </div>
    );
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

          <Button full size="lg" className="mt-3" onClick={() => router.replace(created.tester ? "/tester" : safeNext ?? "/onboarding")}>
            {safeNext ? "下一步：領取 30 天 PRO 體驗 →" : "下一步：設定學習目標 →"}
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
          <p className="text-xs text-muted">填寫資料後，我們會寄 6 位數驗證碼到你的 Email；驗證完成後才會建立帳號與 NOVA ID</p>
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
          <Field label="Email" required hint="會寄送 6 位數驗證碼，請使用能正常收信的 Email">
            <Input type="email" value={email} onChange={(e) => { setEmail(e.target.value); setTypoSuggestion(null); }} placeholder="you@example.com" autoComplete="email" required />
          </Field>
          <Field label="密碼" required hint="至少 8 個字元">
            <Input type="password" value={password} onChange={(e) => setPassword(e.target.value)} minLength={8} autoComplete="new-password" required />
          </Field>
          <Field label="確認密碼" required>
            <Input type="password" value={confirm} onChange={(e) => setConfirm(e.target.value)} minLength={8} autoComplete="new-password" required />
          </Field>

          {typoSuggestion && (
            <div className="rounded-2xl border border-amber-300/50 bg-amber-50 px-4 py-3 text-sm leading-6 text-[#92400e]">
              <p>Email 網域可能打錯了：<strong className="break-all">{typoSuggestion.email}</strong></p>
              <p>你是不是想輸入 <strong className="break-all">{typoSuggestion.suggestedEmail}</strong>？</p>
              <div className="mt-3 grid grid-cols-1 gap-2 sm:grid-cols-2">
                <Button type="button" loading={pending} onClick={() => { setEmail(typoSuggestion.suggestedEmail); setTypoSuggestion(null); void submitRegistration(typoSuggestion.suggestedEmail, false); }}>
                  改用建議 Email
                </Button>
                <Button type="button" variant="ghost" loading={pending} onClick={() => void submitRegistration(typoSuggestion.email, true)}>
                  原 Email 沒錯，繼續
                </Button>
              </div>
            </div>
          )}

          {error && <p className="rounded-xl border border-[#E5484D]/30 bg-[#FFDFE0] px-3 py-2 text-xs text-[#E5484D]">{error}</p>}

          <Button type="submit" full size="lg" loading={pending} disabled={!termsReadComplete || !termsAccepted}>
            寄送驗證碼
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
