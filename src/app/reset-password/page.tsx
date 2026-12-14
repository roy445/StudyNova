"use client";

import Link from "next/link";
import { useRouter, useSearchParams } from "next/navigation";
import { Suspense, useEffect, useState } from "react";
import { StarField, Wordmark } from "@/components/brand";
import { PwaOpenGuidance } from "@/components/PwaOpenGuidance";
import { Button, Field, Input, useToast } from "@/components/ui";
import { apiPost, errorMessage } from "@/lib/api";

function ResetInner() {
  const params = useSearchParams();
  const router = useRouter();
  const toast = useToast();
  const token = params.get("token") ?? "";
  const [email, setEmail] = useState("");
  const [code, setCode] = useState("");
  const [password, setPassword] = useState("");
  const [confirm, setConfirm] = useState("");
  const [error, setError] = useState<string | null>(null);
  const [sent, setSent] = useState<string | null>(null);
  const [showCodeForm, setShowCodeForm] = useState(false);
  const [done, setDone] = useState(false);
  const [pending, setPending] = useState(false);
  const [cooldown, setCooldown] = useState(0);

  useEffect(() => {
    if (cooldown <= 0) return;
    const timer = window.setTimeout(() => setCooldown((value) => Math.max(0, value - 1)), 1000);
    return () => window.clearTimeout(timer);
  }, [cooldown]);

  async function requestReset(e: React.FormEvent) {
    e.preventDefault();
    if (pending || cooldown > 0) return;
    setError(null);
    const normalizedEmail = email.trim().toLowerCase();
    if (!normalizedEmail) {
      setError("請填寫註冊時使用的 Email");
      return;
    }
    setPending(true);
    try {
      // Wei 2026-12-14: 直接寄送重設郵件，不需要申請、不經管理員核准。
      // 信裡同時有連結與 6 位數驗證碼；已安裝 App 的人可在 App 內用驗證碼完成。
      await apiPost("/auth/password/forgot", { email: normalizedEmail });
      setSent("如果這個 Email 已註冊，我們已寄出重設郵件，裡面有連結與 6 位數驗證碼，請檢查收件匣與垃圾郵件／促銷內容。連結 30 分鐘有效、驗證碼 10 分鐘有效，都只能用一次。");
      setShowCodeForm(true);
      setCooldown(60);
    } catch (err) {
      setError(errorMessage(err));
    } finally {
      setPending(false);
    }
  }

  function validatePasswords(): boolean {
    if (password !== confirm) {
      setError("兩次輸入的密碼不一致");
      return false;
    }
    return true;
  }

  async function doReset(e: React.FormEvent) {
    e.preventDefault();
    setError(null);
    if (!validatePasswords()) return;
    setPending(true);
    try {
      await apiPost("/auth/password/reset", { token, password });
      toast.push("success", "密碼已更新，請重新登入");
      setDone(true);
    } catch (err) {
      setError(errorMessage(err));
    } finally {
      setPending(false);
    }
  }

  async function doResetWithCode(e: React.FormEvent) {
    e.preventDefault();
    setError(null);
    const normalizedEmail = email.trim().toLowerCase();
    if (!normalizedEmail) {
      setError("請填寫註冊時使用的 Email");
      return;
    }
    if (!/^\d{6}$/.test(code.trim())) {
      setError("請輸入信件裡的 6 位數驗證碼");
      return;
    }
    if (!validatePasswords()) return;
    setPending(true);
    try {
      await apiPost("/auth/password/reset-code", { email: normalizedEmail, code: code.trim(), password });
      toast.push("success", "密碼已更新，請重新登入");
      setDone(true);
    } catch (err) {
      setError(errorMessage(err));
    } finally {
      setPending(false);
    }
  }

  const passwordFields = (
    <>
      <Field label="新密碼" required hint="至少 8 個字元">
        <Input type="password" value={password} onChange={(e) => setPassword(e.target.value)} minLength={8} required autoComplete="new-password" />
      </Field>
      <Field label="確認新密碼" required>
        <Input type="password" value={confirm} onChange={(e) => setConfirm(e.target.value)} minLength={8} required autoComplete="new-password" />
      </Field>
    </>
  );

  return (
    <div className="relative grid min-h-dvh place-items-center overflow-hidden px-4 py-8">
      <StarField count={20} />
      <div className="glass anim-pop relative z-10 w-full max-w-md p-6">
        <div className="mb-5 flex flex-col items-center gap-2 text-center">
          <Wordmark size={44} />
          <p className="text-xs text-muted">
            {done ? "密碼已更新" : token ? "設定新密碼" : showCodeForm ? "輸入信件驗證碼，在這裡直接完成重設" : "輸入註冊 Email，我們直接寄重設連結與驗證碼給你"}
          </p>
        </div>

        <div className="mb-4">
          <PwaOpenGuidance context={done ? "done" : "reset"} />
        </div>

        {done ? (
          <div className="space-y-4 text-center">
            <p className="rounded-2xl border border-[#0E9F8A]/30 bg-[#EAF7F5] px-4 py-4 text-sm leading-7 text-[#0B7A6B]">
              密碼已更新，所有裝置都已登出。請用新密碼重新登入；如果你平常是用桌面上的 StudyNova App，回到桌面開啟 App 登入即可，不用在瀏覽器裡登入。
            </p>
            <Button type="button" full size="lg" onClick={() => router.replace("/login")}>
              前往登入
            </Button>
          </div>
        ) : token ? (
          <form onSubmit={doReset} className="space-y-3">
            {passwordFields}
            {error && <p className="rounded-xl border border-[#E5484D]/30 bg-[#FFDFE0] px-3 py-2 text-xs text-[#E5484D]">{error}</p>}
            <Button type="submit" full size="lg" loading={pending}>
              更新密碼
            </Button>
          </form>
        ) : showCodeForm ? (
          <div className="space-y-4">
            {sent && (
              <div className="rounded-xl border border-[#0E9F8A]/30 bg-[#EAF7F5] px-3 py-2 text-xs leading-6 text-[#0B7A6B]">
                <p>{sent}</p>
              </div>
            )}
            <form onSubmit={doResetWithCode} className="space-y-3">
              <Field label="Email" required>
                <Input type="email" value={email} onChange={(e) => setEmail(e.target.value)} placeholder="you@example.com" required autoComplete="email" />
              </Field>
              <Field label="6 位數驗證碼" required hint="在重設郵件裡，10 分鐘內有效">
                <Input
                  value={code}
                  onChange={(e) => setCode(e.target.value.replace(/\D/g, "").slice(0, 6))}
                  placeholder="123456"
                  inputMode="numeric"
                  autoComplete="one-time-code"
                  minLength={6}
                  maxLength={6}
                  required
                />
              </Field>
              {passwordFields}
              {error && <p className="rounded-xl border border-[#E5484D]/30 bg-[#FFDFE0] px-3 py-2 text-xs text-[#E5484D]">{error}</p>}
              <Button type="submit" full size="lg" loading={pending}>
                用驗證碼更新密碼
              </Button>
            </form>
            <form onSubmit={requestReset}>
              <Button type="submit" full variant="ghost" loading={pending} disabled={cooldown > 0}>
                {cooldown > 0 ? `重新寄送（${cooldown} 秒）` : "重新寄送重設郵件"}
              </Button>
            </form>
          </div>
        ) : (
          <div className="space-y-3">
            <form onSubmit={requestReset} className="space-y-3">
              <Field label="Email" required>
                <Input type="email" value={email} onChange={(e) => setEmail(e.target.value)} placeholder="you@example.com" required autoComplete="email" />
              </Field>
              {error && <p className="rounded-xl border border-[#E5484D]/30 bg-[#FFDFE0] px-3 py-2 text-xs text-[#E5484D]">{error}</p>}
              <Button type="submit" full size="lg" loading={pending} disabled={cooldown > 0}>
                {cooldown > 0 ? `重新寄送（${cooldown} 秒）` : "寄送重設郵件"}
              </Button>
            </form>
            <Button type="button" full variant="ghost" onClick={() => { setError(null); setShowCodeForm(true); }}>
              我已經有驗證碼了
            </Button>
            <p className="text-center text-xs leading-6 text-muted">
              已把 StudyNova 加入桌面／主畫面？在 App 裡完成這頁就好：寄出後輸入信裡的驗證碼，不用點連結跳到瀏覽器。
            </p>
          </div>
        )}

        <p className="mt-4 text-center text-xs text-muted">
          <Link href="/login" className="focus-ring rounded underline">
            回到登入
          </Link>
        </p>
      </div>
    </div>
  );
}

export default function ResetPasswordPage() {
  return (
    <Suspense fallback={<div className="grid min-h-dvh place-items-center text-sm text-muted">載入中…</div>}>
      <ResetInner />
    </Suspense>
  );
}
