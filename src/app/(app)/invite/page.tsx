"use client";

import Link from "next/link";
import { useMemo, useState } from "react";
import { Badge, Button, Card, EmptyState, ErrorState, Progress, Skeleton, Stat, useToast } from "@/components/ui";
import { apiPost, useApi } from "@/lib/api";
import { formatTaipeiDateTime } from "@/lib/date-time";
import { computeTotalUsage, isAiQuotaFeature } from "@/lib/plan-limit-text";

type ReferralItem = {
  id: string;
  inviteeDisplayName: string;
  inviteeNovaId: string;
  status: string;
  rewardNova: number;
  createdAt: string;
  rewardedAt: string | null;
};

type ReferralTier = { id: string; friends: number; nova: number; proDays: number; quotaBonus: number };

type Mine = {
  code: string;
  rewards: { inviterNova: number; inviterProDays: number; inviteeNova: number; maxRewardsPerDay: number };
  stats: { invitedCount: number; rewardedCount: number; novaEarned: number; proDaysEarned: number };
  referrals: ReferralItem[];
  tiers: ReferralTier[];
  tierProgress: { rewardedCount: number; currentTierId: string | null; nextTier: ReferralTier | null; pct: number };
  quotaBonus: number;
};

type Quotas = {
  quotas: Array<{ feature: string; label: string; enabled: boolean; proOnly: boolean; limit: number; used: number; remaining: number; unlimited: boolean; novaCost: number }>;
  isPro: boolean;
};

function tierRewardText(tier: ReferralTier): string {
  const parts: string[] = [];
  if (tier.nova > 0) parts.push(`${tier.nova} Nova`);
  if (tier.proDays > 0) parts.push(`Pro ${tier.proDays} 天`);
  if (tier.quotaBonus > 0) parts.push(`每日額度 ＋${tier.quotaBonus}`);
  return parts.join(" ＋ ") || "—";
}

export default function InvitePage() {
  const toast = useToast();
  const mine = useApi<Mine>("/referrals/mine");
  const quotas = useApi<Quotas>("/quotas");
  const [copied, setCopied] = useState(false);
  const link = useMemo(() => {
    if (typeof window === "undefined" || !mine.data?.code) return "";
    return `${window.location.origin}/register?ref=${mine.data.code}`;
  }, [mine.data?.code]);

  const logShare = (action: "copied" | "shared", source?: string) => {
    void apiPost("/referrals/share-event", { action, source }).catch(() => undefined);
  };

  async function copyLink() {
    if (!link) return;
    try {
      await navigator.clipboard.writeText(link);
      setCopied(true);
      logShare("copied", "copy");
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
        logShare("shared", "web-share");
      } else {
        await copyLink();
      }
    } catch {
      /* 使用者取消分享 */
    }
  }

  const shareText = "加入 StudyNova AI 讀書，註冊就拿迎新 Nova！";
  const lineUrl = link ? `https://social-plugins.line.me/lineit/share?url=${encodeURIComponent(link)}` : "";
  const whatsappUrl = link ? `https://wa.me/?text=${encodeURIComponent(`${shareText} ${link}`)}` : "";
  const facebookUrl = link ? `https://www.facebook.com/sharer/sharer.php?u=${encodeURIComponent(link)}` : "";

  // 今日總用量：只算詢問 AI 的額度（Wei 2026-12-12：用量機制只留詢問 AI；
  // 和帳號選單、個人設定同一套計算）。其他功能已不限量，不再列在這裡。
  const quotaRows = (quotas.data?.quotas ?? [])
    .filter((q) => isAiQuotaFeature(q.feature) && q.enabled && (q.unlimited || q.limit > 0))
    .map((q) => ({ ...q, pct: q.unlimited ? 0 : q.limit > 0 ? Math.min(100, Math.round((q.used / q.limit) * 100)) : 0 }))
    .sort((a, b) => b.pct - a.pct || a.label.localeCompare(b.label, "zh-TW"));
  const totalUsage = computeTotalUsage(quotaRows);

  return (
    <div className="space-y-4">
      <Card title="🎁 邀請好友" subtitle="把連結傳給朋友，對方註冊後，你們兩個都有獎勵。分享越多，獎勵越好。">
        {mine.loading && <Skeleton lines={5} />}
        {mine.error && <ErrorState message={mine.error} onRetry={mine.reload} />}
        {mine.data && (
          <>
            <div className="grid grid-cols-3 gap-2 text-center">
              <Stat label="好友已加入" value={mine.data.stats.invitedCount} />
              <Stat label="已賺 Nova" value={mine.data.stats.novaEarned} tone="gold" />
              <Stat label="已賺 Pro 天數" value={`${mine.data.stats.proDaysEarned} 天`} tone="cyan" />
            </div>
            <div className="mt-4 rounded-2xl border border-[#1cb0f6]/25 bg-[#1cb0f6]/[0.06] p-4">
              <p className="text-xs font-semibold text-muted">你的邀請連結</p>
              <p className="mt-1 break-all text-sm font-semibold text-[#0b6fa4]">{link}</p>
              <p className="mt-1 text-xs text-muted">邀請碼：<span className="font-mono font-bold tracking-widest">{mine.data.code}</span></p>
              <div className="mt-3 flex flex-wrap gap-2">
                <Button size="sm" onClick={() => void copyLink()}>{copied ? "已複製 ✓" : "複製連結"}</Button>
                <Button size="sm" variant="outline" onClick={() => void shareLink()}>分享</Button>
                <Link href="/dashboard"><Button size="sm" variant="ghost">回儀表板</Button></Link>
              </div>
              <div className="mt-3 flex flex-wrap gap-2">
                <a href={lineUrl} target="_blank" rel="noreferrer" onClick={() => logShare("shared", "line")} className="focus-ring rounded-xl border border-[#0E9F8A]/40 px-3 py-2 text-xs font-semibold text-[#0E9F8A] hover:bg-[#0E9F8A]/10">LINE 分享</a>
                <a href={whatsappUrl} target="_blank" rel="noreferrer" onClick={() => logShare("shared", "whatsapp")} className="focus-ring rounded-xl border border-[#0E9F8A]/40 px-3 py-2 text-xs font-semibold text-[#0E9F8A] hover:bg-[#0E9F8A]/10">WhatsApp 分享</a>
                <a href={facebookUrl} target="_blank" rel="noreferrer" onClick={() => logShare("shared", "facebook")} className="focus-ring rounded-xl border border-[#1877f2]/40 px-3 py-2 text-xs font-semibold text-[#8db4f5] hover:bg-[#1877f2]/10">Facebook 分享</a>
              </div>
              <p className="mt-2 text-[11px] text-muted">點連結就會自動帶入你的邀請碼，對方用連結註冊就算是你邀請的。</p>
            </div>
            <div className="mt-4 rounded-2xl border border-[var(--line)] bg-[#F4FAF9] p-4 text-sm leading-7">
              <p className="font-semibold">獎勵怎麼算</p>
              <p className="mt-1 text-muted">
                好友透過你的連結註冊並完成帳號後，你獲得 {mine.data.rewards.inviterNova} Nova
                {mine.data.rewards.inviterProDays > 0 ? `＋ Nova Pro ${mine.data.rewards.inviterProDays} 天體驗` : ""}；
                好友獲得 {mine.data.rewards.inviteeNova} Nova 迎新獎勵。
              </p>
              <p className="mt-1 text-xs text-muted">
                邀請獎勵要等好友真的開始使用 StudyNova 才會發放（防刷機制）；每位好友只會發放一次獎勵；邀請自己不算數。
                每天最多發放 {mine.data.rewards.maxRewardsPerDay} 位好友的邀請獎勵，超過的部分會順延到隔天。獎勵由系統自動發放，不需要手動領取。
              </p>
            </div>
          </>
        )}
      </Card>

      <Card title="🏆 邀請等級" subtitle="分享越多、加入的好友越多，等級越高，獎勵越好。只計算已發放獎勵的好友。">
        {mine.loading && <Skeleton lines={4} />}
        {mine.data && (
          <>
            <div className="flex items-center justify-between gap-2 text-sm">
              <span className="font-semibold">
                {mine.data.tierProgress.currentTierId ? `目前等級：${mine.data.tierProgress.currentTierId.toUpperCase()}` : "目前尚未達成任何等級"}
              </span>
              <span className="shrink-0 tabular-nums text-muted">
                {mine.data.tierProgress.nextTier
                  ? `下一級 ${mine.data.tierProgress.nextTier.id.toUpperCase()}：${mine.data.tierProgress.rewardedCount}/${mine.data.tierProgress.nextTier.friends} 人 · ${mine.data.tierProgress.pct}%`
                  : `已達成最高等級（${mine.data.tierProgress.rewardedCount} 人）`}
              </span>
            </div>
            <div className="mt-2">
              <Progress value={mine.data.tierProgress.pct} tone="gold" />
            </div>
            {mine.data.quotaBonus > 0 && (
              <p className="mt-2 text-xs text-[#92400e]">你目前的邀請額度加成：每日額度 ＋{mine.data.quotaBonus}（已加進下面各功能的每日上限）。</p>
            )}
            <div className="mt-3 space-y-2">
              {mine.data.tiers.map((tier) => {
                const reached = mine.data!.tierProgress.rewardedCount >= tier.friends;
                return (
                  <div key={tier.id} className={`glass-soft flex flex-wrap items-center justify-between gap-2 rounded-xl p-3 ${reached ? "border-[#B45309]/50" : ""}`}>
                    <div className="min-w-0">
                      <p className="text-sm font-semibold">
                        {tier.id.toUpperCase()}・{tier.friends} 位好友
                        {reached && <span className="ml-2 text-xs text-[#92400e]">✓ 已達成</span>}
                      </p>
                      <p className="mt-0.5 text-xs text-muted">{tierRewardText(tier)}</p>
                    </div>
                    <Badge tone={reached ? "gold" : "muted"}>{reached ? "已領取" : `${tier.friends} 人`}</Badge>
                  </div>
                );
              })}
            </div>
            <p className="mt-3 text-xs text-muted">等級獎勵包含 Nova、Pro 天數與每日額度加成；額度加成是永久的，會直接加到你每個有限額功能的每日上限。</p>
          </>
        )}
      </Card>

      <Card title="📊 今日總用量" subtitle="你今天詢問 AI 的用量。邀請好友可以賺每日額度加成。">
        {quotas.loading && <Skeleton lines={4} />}
        {quotas.error && <ErrorState message={quotas.error} onRetry={quotas.reload} />}
        {quotas.data && !totalUsage && (
          <EmptyState icon="📊" title="今日還沒有用量" hint={quotas.data.isPro ? "你是 Nova Pro，詢問 AI 目前不限量。" : "問 Novi 後，這裡會顯示你的 AI 額度用量。"} />
        )}
        {quotas.data && totalUsage && (
          <>
            <div className="flex items-center justify-between gap-2 text-sm">
              <span className="font-semibold">今日總用量</span>
              <span className="shrink-0 tabular-nums">{totalUsage.used}/{totalUsage.limit} · {totalUsage.pct}%</span>
            </div>
            <div className="mt-2">
              <Progress value={totalUsage.pct} tone={totalUsage.pct >= 90 ? "gold" : "cyan"} />
            </div>
            <div className="mt-3 space-y-2.5">
              {quotaRows.filter((q) => !q.unlimited && q.limit > 0).slice(0, 5).map((q) => (
                <div key={q.feature}>
                  <div className="flex items-center justify-between gap-2 text-[11px]">
                    <span className="min-w-0 truncate text-muted">{q.label}{q.proOnly ? " · Pro" : ""}</span>
                    <span className="shrink-0 tabular-nums">{q.used}/{q.limit} · {q.pct}%</span>
                  </div>
                  <div className="mt-1 h-1.5 overflow-hidden rounded-full bg-[#f1f5f9]">
                    <div className={`h-full rounded-full ${q.pct >= 90 ? "bg-rose-400" : q.pct >= 70 ? "bg-amber-300" : "bg-[#1cb0f6]"}`} style={{ width: `${q.pct}%` }} />
                  </div>
                </div>
              ))}
            </div>
            <p className="mt-3 text-xs text-muted">想提高每日額度？邀請好友達成等級可以獲得永久的每日額度加成（見上方邀請等級）。</p>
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
