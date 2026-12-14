"use client";

import Link from "next/link";
import { Button, Card, EmptyState, ErrorState, Skeleton, Stat } from "@/components/ui";
import { useApi } from "@/lib/api";
import { formatTaipeiDateTime } from "@/lib/date-time";

type Analytics = {
  missingTables?: string[];
  codesIssued: number;
  clicks: number;
  shares: number;
  sharesCreated: number;
  sharesCopied: number;
  sharesOpened: number;
  registrations: number;
  rewarded: number;
  conversion: { clickToRegister: number; registerToReward: number };
  rewards: { nova: number; proDays: number; quotaBonuses: { count: number; totalDaily: number } };
  tiers: Array<{ id: string; friends: number; users: number }>;
  topInviters: Array<{ userId: string; displayName: string; rewardedCount: number; novaEarned: number }>;
  recent: Array<{ id: string; inviterDisplayName: string; inviteeDisplayName: string; status: string; rewardNova: number; createdAt: string; rewardedAt: string | null }>;
  recentEvents: Array<{ id: string; referralId: string; eventType: string; createdAt: string }>;
};

const MISSING_TABLE_SQL: Record<string, string> = {
  user_quota_bonuses: "drizzle/0146_quota_bonuses.sql",
  membership_history: "drizzle/0189_membership_history.sql",
  referral_codes: "drizzle/0145_referral_codes.sql",
  referrals: "drizzle/0064_release_referral.sql",
  referral_events: "drizzle/0064_release_referral.sql",
  share_analytics: "drizzle/0083_generation_share_reading_bot.sql",
};

const STATUS_LABEL: Record<string, string> = { clicked: "已點擊", registered: "已加入・待獎勵", rewarded: "已發放獎勵" };

export default function AdminReferralsPage() {
  const analytics = useApi<Analytics>("/admin/referrals/analytics");

  return (
    <div className="space-y-4">
      <Card title="📣 分享與邀請分析" subtitle="邀請連結的分享、點擊、註冊、轉換率與發放的獎勵（包含邀請等級的每日額度加成）。" action={<Button size="sm" variant="outline" onClick={() => void analytics.reload()}>重新整理</Button>}>
        {analytics.loading && <Skeleton lines={6} />}
        {analytics.error && <ErrorState message={analytics.error} onRetry={analytics.reload} />}
        {analytics.data && (
          <>
            {(analytics.data.missingTables?.length ?? 0) > 0 && (
              <div className="mb-3 rounded-xl border border-amber-300 bg-amber-50 p-3 text-sm leading-6 text-amber-900">
                ⚠️ 資料表尚未建立：{analytics.data.missingTables!.join("、")}。相關數字先顯示為 0，其他分析照常。請在 Neon 執行：
                {analytics.data.missingTables!.map((table) => MISSING_TABLE_SQL[table] ?? table).filter((v, i, a) => a.indexOf(v) === i).join("、")}
                ，跑完重新整理這一頁即可。
              </div>
            )}
            <div className="grid grid-cols-2 gap-2 text-center sm:grid-cols-4">
              <Stat label="已發邀請碼" value={analytics.data.codesIssued} />
              <Stat label="分享次數" value={analytics.data.shares} hint={`複製 ${analytics.data.sharesCopied}・實際分享 ${analytics.data.sharesCreated}`} />
              <Stat label="連結被開啟" value={analytics.data.sharesOpened} />
              <Stat label="點擊紀錄" value={analytics.data.clicks} />
            </div>
            <div className="mt-2 grid grid-cols-2 gap-2 text-center sm:grid-cols-4">
              <Stat label="註冊人數" value={analytics.data.registrations} />
              <Stat label="已發放獎勵" value={analytics.data.rewarded} tone="cyan" />
              <Stat label="點擊→註冊" value={`${analytics.data.conversion.clickToRegister}%`} tone="cyan" />
              <Stat label="註冊→發放" value={`${analytics.data.conversion.registerToReward}%`} tone="cyan" />
            </div>
            <div className="mt-2 grid grid-cols-2 gap-2 text-center sm:grid-cols-3">
              <Stat label="已發 Nova" value={analytics.data.rewards.nova} tone="gold" />
              <Stat label="已發 Pro 天數" value={`${analytics.data.rewards.proDays} 天`} tone="cyan" />
              <Stat label="額度加成" value={`${analytics.data.rewards.quotaBonuses.count} 筆・每日 ＋${analytics.data.rewards.quotaBonuses.totalDaily}`} hint="邀請等級發放的每日額度加成" />
            </div>
            <p className="mt-3 text-xs leading-5 text-muted">
              轉換率說明：點擊→註冊是註冊人數除以點擊紀錄；註冊→發放是已發放獎勵人數除以註冊人數。邀請獎勵要等好友真的開始使用才發放，所以註冊→發放低於 100% 是正常的。獎勵與等級的金額在
              <Link href="/admin/system" className="mx-1 underline">後台 → 系統 → 開放設定 → 邀請好友獎勵／邀請等級</Link>
              調整。
            </p>
          </>
        )}
      </Card>

      <Card title="🏆 各等級達成人數" subtitle="有多少使用者已達成各邀請等級（只計算已發放獎勵的好友）。">
        {analytics.loading && <Skeleton lines={3} />}
        {analytics.data && analytics.data.tiers.length === 0 && <EmptyState icon="🏆" title="還沒有設定邀請等級" />}
        {analytics.data && analytics.data.tiers.length > 0 && (
          <div className="space-y-2">
            {analytics.data.tiers.map((tier) => (
              <div key={tier.id} className="glass-soft flex flex-wrap items-center justify-between gap-2 rounded-xl p-3">
                <p className="text-sm font-semibold">{tier.id.toUpperCase()}・{tier.friends} 位好友</p>
                <p className="text-sm tabular-nums text-muted">{tier.users} 人已達成</p>
              </div>
            ))}
          </div>
        )}
      </Card>

      <Card title="🥇 邀請排行榜" subtitle="發放獎勵最多的邀請人（前 10 名）。">
        {analytics.loading && <Skeleton lines={3} />}
        {analytics.data && analytics.data.topInviters.length === 0 && <EmptyState icon="🥇" title="還沒有人獲得邀請獎勵" />}
        {analytics.data && analytics.data.topInviters.length > 0 && (
          <div className="space-y-2">
            {analytics.data.topInviters.map((row, i) => (
              <div key={row.userId} className="glass-soft flex flex-wrap items-center justify-between gap-2 rounded-xl p-3">
                <p className="min-w-0 truncate text-sm font-semibold">{i + 1}. {row.displayName}</p>
                <p className="shrink-0 text-xs text-muted tabular-nums">{row.rewardedCount} 位好友・已賺 {row.novaEarned} Nova</p>
              </div>
            ))}
          </div>
        )}
      </Card>

      <Card title="🕒 最近邀請紀錄" subtitle="最近 20 筆邀請（不含只有點擊、沒有註冊的紀錄）。">
        {analytics.loading && <Skeleton lines={4} />}
        {analytics.data && analytics.data.recent.length === 0 && <EmptyState icon="🕒" title="還沒有邀請紀錄" />}
        {analytics.data && analytics.data.recent.length > 0 && (
          <div className="space-y-2">
            {analytics.data.recent.map((row) => (
              <div key={row.id} className="glass-soft flex flex-wrap items-center justify-between gap-2 rounded-xl p-3">
                <div className="min-w-0">
                  <p className="truncate text-sm font-semibold">{row.inviterDisplayName} → {row.inviteeDisplayName}</p>
                  <p className="mt-0.5 text-xs text-muted">
                    {formatTaipeiDateTime(row.createdAt)}
                    {row.rewardedAt ? `・獎勵發放：${formatTaipeiDateTime(row.rewardedAt)}` : ""}
                  </p>
                </div>
                <span className="shrink-0 text-xs font-semibold text-[#92400e]">{STATUS_LABEL[row.status] ?? row.status}{row.status === "rewarded" ? ` ＋${row.rewardNova} Nova` : ""}</span>
              </div>
            ))}
          </div>
        )}
      </Card>
    </div>
  );
}
