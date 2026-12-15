"use client";

/* 大改版 30 天 PRO 體驗領取頁（信中逐人連結到達處）。
   未登入：先登入／註冊，登入後用 ?next= 回到這一頁再領取。
   已登入：明確按下「領取」才發資格（GET 不發，避免預覽誤領）。
   領取成功／已領取：顯示 PRO 權利清單（與個人頁 PRO 權限同一份 PRO_RIGHTS）。 */

import Link from "next/link";
import { useSearchParams } from "next/navigation";
import { Suspense, useCallback, useEffect, useRef, useState } from "react";
import { NoviAvatar, StarField, Wordmark } from "@/components/brand";
import { Button, useToast } from "@/components/ui";
import { apiGet, apiPost, errorMessage } from "@/lib/api";
import { formatTaipeiDate } from "@/lib/date-time";
import { PRO_RIGHTS } from "@/lib/pro-rights";

type ClaimStatus = {
  valid: boolean;
  expired: boolean;
  claimDays: number;
  linkExpiresAt: string | null;
  alreadyClaimed: boolean;
  claimedAt: string | null;
  membershipExpiresAt: string | null;
  loggedIn: boolean;
  message: string;
};

type ClaimResult = {
  claimed: boolean;
  alreadyClaimed: boolean;
  claimDays: number;
  membershipExpiresAt: string | null;
};

function RightsList({ owned }: { owned: boolean }) {
  return (
    <div className="mt-4 grid gap-2 text-left sm:grid-cols-2">
      {PRO_RIGHTS.map((r) => (
        <div key={r.title} className="rounded-xl border border-[#e2e8f0] bg-white p-3">
          <p className="text-sm font-bold text-[#1e293b]">{owned ? "✓" : "○"} {r.title}</p>
          <p className="mt-1 text-xs leading-5 text-slate-500">{r.detail}</p>
          <p className="mt-1 text-[11px] font-bold text-[#0b6fa4]">{owned ? "你目前擁有" : "領取後擁有"}</p>
        </div>
      ))}
    </div>
  );
}

function ClaimInner() {
  const params = useSearchParams();
  const toast = useToast();
  const c = params.get("c") ?? "";
  const r = params.get("r") ?? "";
  const t = params.get("t") ?? "";
  const [status, setStatus] = useState<ClaimStatus | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [claiming, setClaiming] = useState(false);
  const [result, setResult] = useState<ClaimResult | null>(null);
  const loadedRef = useRef(false);

  const load = useCallback(async () => {
    try {
      const query = new URLSearchParams({ c, r, t }).toString();
      setStatus(await apiGet<ClaimStatus>(`/campaigns/experience/status?${query}`, { fresh: true }));
    } catch (err) {
      setError(errorMessage(err));
    }
  }, [c, r, t]);

  useEffect(() => {
    if (loadedRef.current) return;
    loadedRef.current = true;
    void load();
  }, [load]);

  const claim = async () => {
    setClaiming(true);
    setError(null);
    try {
      const res = await apiPost<ClaimResult>("/campaigns/experience/claim", { c, r, t });
      setResult(res);
      toast.push("success", res.claimed ? `30 天 PRO 體驗已啟用` : "你已經領取過這份體驗了");
      await load();
    } catch (err) {
      setError(errorMessage(err));
    } finally {
      setClaiming(false);
    }
  };

  const nextPath = `/experience/claim?${new URLSearchParams({ c, r, t }).toString()}`;
  const done = Boolean(result?.claimed || result?.alreadyClaimed || status?.alreadyClaimed);
  const expiresAt = result?.membershipExpiresAt ?? status?.membershipExpiresAt ?? null;

  return (
    <div className="auth-screen relative grid min-h-dvh place-items-center overflow-hidden px-4 py-10">
      <StarField count={22} />
      <div className="auth-card anim-pop relative z-10 w-full max-w-xl p-6 text-center sm:p-8">
        <div className="-mt-16 mb-2 flex justify-center"><NoviAvatar size={72} state="happy" /></div>
        <div className="mb-4 flex flex-col items-center gap-2">
          <Wordmark size={40} />
          <p className="text-xs font-bold uppercase tracking-[.2em] text-[#0b6fa4]">大改版・早期註冊者專屬</p>
          <h1 className="text-2xl font-black leading-9 text-[#0B3D36]">30 天 PRO 會員體驗</h1>
          <p className="max-w-md text-sm leading-7 text-slate-600">
            謝謝你很早就加入 StudyNova。這份體驗領取後立即生效，每個帳號限領一次；已經是 PRO 的話，30 天會往後延。
          </p>
        </div>

        {!status && !error && <p className="py-6 text-sm text-slate-500">正在確認領取連結…</p>}
        {error && <p className="rounded-xl border border-[#E5484D]/30 bg-[#FFDFE0] px-3 py-2 text-sm text-[#E5484D]">{error}</p>}

        {status && !status.valid && (
          <div className="space-y-4">
            <p className="rounded-xl bg-[#f4faf9] p-4 text-sm leading-7 text-slate-700">{status.message}</p>
            <Link href="/login" className="focus-ring inline-block rounded-full bg-[#0e9f8a] px-6 py-3 text-sm font-black text-white">前往登入</Link>
          </div>
        )}

        {status?.valid && status.expired && !done && (
          <div className="space-y-4">
            <p className="rounded-xl bg-amber-50 p-4 text-sm leading-7 text-amber-900">{status.message}</p>
            <Link href="/support" className="focus-ring inline-block rounded-full border-2 border-[#0B3D36] bg-white px-6 py-3 text-sm font-black text-[#0B3D36]">聯絡客服中心</Link>
          </div>
        )}

        {status?.valid && !status.expired && !done && !status.loggedIn && (
          <div className="space-y-4">
            <p className="text-sm leading-7 text-slate-600">先登入你的帳號（或註冊新帳號），完成後會自動回到這一頁，再按下領取就可以。</p>
            {status.linkExpiresAt && <p className="text-xs font-bold text-amber-700">領取期限：{formatTaipeiDate(status.linkExpiresAt)} 前</p>}
            <div className="grid gap-3 sm:grid-cols-2">
              <Link href={`/login?next=${encodeURIComponent(nextPath)}`} className="focus-ring rounded-full bg-[#0e9f8a] px-6 py-3 text-sm font-black text-white">登入後領取</Link>
              <Link href={`/register?next=${encodeURIComponent(nextPath)}`} className="focus-ring rounded-full border-2 border-[#0B3D36] bg-white px-6 py-3 text-sm font-black text-[#0B3D36]">註冊新帳號</Link>
            </div>
            <RightsList owned={false} />
          </div>
        )}

        {status?.valid && !status.expired && !done && status.loggedIn && (
          <div className="space-y-4">
            {status.linkExpiresAt && <p className="text-xs font-bold text-amber-700">領取期限：{formatTaipeiDate(status.linkExpiresAt)} 前</p>}
            <Button full size="lg" loading={claiming} onClick={() => void claim()}>領取 30 天 PRO 體驗</Button>
            <RightsList owned={false} />
          </div>
        )}

        {done && (
          <div className="space-y-4">
            <div className="rounded-2xl border border-amber-300 bg-amber-50 p-4" role="status">
              <p className="text-base font-black text-amber-900">{result?.claimed ? "🎉 30 天 PRO 體驗已啟用" : "你已取得 Nova Pro"}</p>
              <p className="mt-1 text-sm leading-6 text-amber-800">
                {expiresAt ? `PRO 到期日：${formatTaipeiDate(expiresAt)}。` : "永久有效，沒有到期日。"}
                以下權利立即生效，完整清單也在個人頁「PRO 權限」。
              </p>
            </div>
            <RightsList owned />
            <div className="grid gap-3 sm:grid-cols-2">
              <Link href="/question-bank" className="focus-ring rounded-full bg-[#0e9f8a] px-6 py-3 text-sm font-black text-white">去題庫大雜燴刷題</Link>
              <Link href="/profile?tab=pro" className="focus-ring rounded-full border-2 border-[#0B3D36] bg-white px-6 py-3 text-sm font-black text-[#0B3D36]">查看 PRO 權限</Link>
            </div>
          </div>
        )}
      </div>
    </div>
  );
}

export default function ExperienceClaimPage() {
  return (
    <Suspense fallback={<div className="grid min-h-dvh place-items-center text-sm text-slate-500">載入中…</div>}>
      <ClaimInner />
    </Suspense>
  );
}
