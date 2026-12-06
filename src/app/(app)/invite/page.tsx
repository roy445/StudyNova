"use client";

import Link from "next/link";
import { useMemo, useState } from "react";
import { Badge, Button, Card, EmptyState, ErrorState, Skeleton, Stat, useToast } from "@/components/ui";
import { useApi } from "@/lib/api";
import { formatTaipeiDateTime } from "@/lib/date-time";

type ReferralItem = {
  id: string;
  inviteeDisplayName: string;
  inviteeNovaId: string;
  status: string;
  rewardNova: number;
  createdAt: string;
  rewardedAt: string | null;
};

type Mine = {
  code: string;
  rewards: { inviterNova: number; inviterProDays: number; inviteeNova: number };
  stats: { invitedCount: number; rewardedCount: number; novaEarned: number; proDaysEarned: number };
  referrals: ReferralItem[];
};

export default function InvitePage() {
  const toast = useToast();
  const mine = useApi<Mine>("/referrals/mine");
  const [copied, setCopied] = useState(false);
  const link = useMemo(() => {
    if (typeof window === "undefined" || !mine.data?.code) return "";
    return `${window.location.origin}/register?ref=${mine.data.code}`;
  }, [mine.data?.code]);

  async function copyLink() {
    if (!link) return;
    try {
      await navigator.clipboard.writeText(link);
      setCopied(true);
      toast.push("success", "邀請連結已複製，傳給好友吧！");
      window.setTimeout(() => setCopied(false), 2000);
    } catch {
      toast.push("error", "複製失敗，請手動選取連結複製。");
    }
  }

  async function shareLink() {
    if (!link) return;
    try {
      if (navigator.share) {
        await navigator.share({ title: "一起用 StudyNova", text: "加入 StudyNova AI 讀書，註冊就拿迎新 Nova！", url: link });
      } else {
        await copyLink();
      }
    } catch {
      /* 使用者取消分享 */
    }
  }

  return (
    <div className="space-y-4">
      <Card title="🎁 邀請好友" subtitle="把連結傳給朋友，對方註冊後，你們兩個都有獎勵。">
        {mine.loading && <Skeleton lines={5} />}
        {mine.error && <ErrorState message={mine.error} onRetry={mine.reload} />}
        {mine.data && (
          <>
            <div className="grid grid-cols-3 gap-2 text-center">
              <Stat label="好友已加入" value={mine.data.stats.invitedCount} />
              <Stat label="已賺 Nova" value={mine.data.stats.novaEarned} tone="gold" />
              <Stat label="已賺 Pro 天數" value={`${mine.data.stats.proDaysEarned} 天`} tone="cyan" />
            </div>
            <div className="mt-4 rounded-2xl border border-[#37d3ff]/25 bg-[#37d3ff]/[0.06] p-4">
              <p className="text-xs font-semibold text-muted">你的邀請連結</p>
              <p className="mt-1 break-all text-sm font-semibold text-[#7dd3fc]">{link}</p>
              <p className="mt-1 text-xs text-muted">邀請碼：<span className="font-mono font-bold tracking-widest">{mine.data.code}</span></p>
              <div className="mt-3 flex flex-wrap gap-2">
                <Button size="sm" onClick={() => void copyLink()}>{copied ? "已複製 ✓" : "複製連結"}</Button>
                <Button size="sm" variant="outline" onClick={() => void shareLink()}>分享</Button>
                <Link href="/dashboard"><Button size="sm" variant="ghost">回儀表板</Button></Link>
              </div>
            </div>
            <div className="mt-4 rounded-2xl border border-[var(--line)] bg-white/[0.03] p-4 text-sm leading-7">
              <p className="font-semibold">獎勵怎麼算</p>
              <p className="mt-1 text-muted">
                好友透過你的連結註冊並完成帳號後，你獲得 {mine.data.rewards.inviterNova} Nova
                {mine.data.rewards.inviterProDays > 0 ? `＋ Nova Pro ${mine.data.rewards.inviterProDays} 天體驗` : ""}；
                好友獲得 {mine.data.rewards.inviteeNova} Nova 迎新獎勵。
              </p>
              <p className="mt-1 text-xs text-muted">每位好友只會發放一次獎勵；邀請自己不算數。獎勵由系統自動發放，不需要手動領取。</p>
            </div>
          </>
        )}
      </Card>

      <Card title="👥 邀請紀錄" subtitle="透過你的連結加入的好友。">
        {mine.loading && <Skeleton lines={3} />}
        {mine.data && mine.data.referrals.length === 0 && (
          <EmptyState icon="🎁" title="還沒有好友透過連結加入" hint="把上面的連結傳給同學或朋友，第一位加入後這裡就會出現紀錄。" />
        )}
        {mine.data && mine.data.referrals.length > 0 && (
          <div className="space-y-2">
            {mine.data.referrals.map((r) => (
              <div key={r.id} className="glass-soft flex flex-wrap items-center justify-between gap-2 rounded-xl p-3">
                <div className="min-w-0">
                  <p className="truncate text-sm font-semibold">{r.inviteeDisplayName}</p>
                  <p className="mt-0.5 text-xs text-muted">
                    {r.inviteeNovaId}・加入：{formatTaipeiDateTime(r.createdAt)}
                    {r.rewardedAt ? `・獎勵發放：${formatTaipeiDateTime(r.rewardedAt)}` : ""}
                  </p>
                </div>
                <Badge tone={r.status === "rewarded" ? "green" : "gold"}>
                  {r.status === "rewarded" ? `已發放 ＋${r.rewardNova} Nova` : "已加入・獎勵處理中"}
                </Badge>
              </div>
            ))}
          </div>
        )}
      </Card>
    </div>
  );
}
