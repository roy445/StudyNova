"use client";

import Link from "next/link";
import { useState } from "react";
import { Button, Card, EmptyState, ErrorState, Skeleton } from "@/components/ui";
import { UserAvatar } from "@/components/UserAvatar";
import { CosmeticName, TitleBadge } from "@/components/CosmeticName";
import { apiPost, errorMessage } from "@/lib/api";

export type LeaderboardEntry = {
  rank: number; displayName: string; avatarSeed: string; avatarUrl?: string | null;
  avatarChoice: string; equippedFrameCode: string | null; equippedTitleCode?: string | null;
  equippedNameStyleCode?: string | null; equippedChestAvatarCode?: string | null;
  grade: number; gradeLabel: string; points: number; questions: number;
  lifetimePoints: number; chestTier: number; isMe: boolean;
  completedQuestions: number; correctAnswers: number; attempts: number;
};
export type ChestView = {
  tier: number; threshold: number; name: string; rarity: string; emoji: string;
  rewards: Array<{ kind: string; code: string; name: string }>;
  claimed: boolean; unlockable: boolean;
};
export type LeaderboardData = {
  metric: string; board: string; monthKey: string; myGrade: number; migrationMissing: boolean;
  entries: LeaderboardEntry[]; myRank: LeaderboardEntry | null; totalUsers: number;
  gapToAbove: number | null; lifetimePoints: number; chests: ChestView[];
  nextChest: { tier: number; name: string; threshold: number; remaining: number } | null;
};
const BOARDS = [
  { key: "grade1", label: "高一" }, { key: "grade2", label: "高二" }, { key: "grade3", label: "高三" },
  { key: "honor", label: "全站榮譽" }, { key: "lifetime", label: "終身累計" },
] as const;
const CROWNS = ["👑", "🥈", "🥉"];

function Avatar({ entry, size }: { entry: LeaderboardEntry; size: number }) {
  return <UserAvatar avatarSeed={entry.avatarSeed} avatarUrl={entry.avatarUrl} chestAvatarCode={entry.equippedChestAvatarCode}
    frameCode={entry.equippedFrameCode} displayName={entry.displayName} size={size} />;
}
function Podium({ entries }: { entries: LeaderboardEntry[] }) {
  const top = entries.slice(0, 3);
  if (!top.length) return null;
  const order = [top[1], top[0], top[2]].filter(Boolean);
  return (
    <div className="flex items-end justify-center gap-2 sm:gap-4" aria-label="前三名頒獎台">
      {order.map((e) => {
        const first = e.rank === 1;
        return (
          <div key={e.rank} className={`flex min-w-0 flex-1 flex-col items-center rounded-2xl border px-2 pb-3 pt-2 text-center ${first ? "border-amber-300 bg-amber-50 shadow-md" : "border-[var(--line)] bg-white/60"}`}
            style={{ marginBottom: first ? 18 : 0 }}>
            <span aria-hidden="true" className={first ? "text-3xl" : "text-2xl"}>{CROWNS[e.rank - 1]}</span>
            <Avatar entry={e} size={first ? 96 : 72} />
            <span className="mt-1 rounded-full bg-[var(--mint-teal)] px-2 py-0.5 text-[11px] font-black text-white">第 {e.rank} 名</span>
            <CosmeticName name={e.isMe ? "你" : e.displayName?.trim() || "同學"} nameStyleCode={e.equippedNameStyleCode} className="mt-1 max-w-full truncate font-black" />
            <TitleBadge titleCode={e.equippedTitleCode} className="mt-0.5 max-w-full" />
            <span className="mt-1 text-sm font-black tabular-nums">{e.points.toLocaleString()} 分</span>
            <span className="text-[11px] text-muted tabular-nums">{e.gradeLabel}・完成 {e.questions} 題</span>
          </div>
        );
      })}
    </div>
  );
}
function Row({ entry }: { entry: LeaderboardEntry }) {
  return (
    <div className={`flex min-w-0 items-center gap-2 rounded-xl border px-3 py-2.5 text-sm sm:gap-3 ${entry.isMe ? "border-[var(--mint-teal)] bg-[var(--mint-teal-soft)]" : "border-[var(--line)]"}`}>
      <span className="w-8 shrink-0 text-center font-black tabular-nums">#{entry.rank}</span>
      <Avatar entry={entry} size={40} />
      <span className="flex min-w-0 flex-1 flex-wrap items-center gap-x-2 gap-y-1">
        <CosmeticName name={entry.isMe ? "你" : entry.displayName?.trim() || "同學"} nameStyleCode={entry.equippedNameStyleCode} className="max-w-full truncate font-semibold" />
        <TitleBadge titleCode={entry.equippedTitleCode} className="max-w-[9rem] shrink" />
        <span className="text-[11px] text-muted">{entry.gradeLabel}{entry.chestTier > 0 ? `・寶箱 Lv.${entry.chestTier}` : ""}</span>
        {entry.isMe && <span className="rounded-full bg-[var(--mint-teal)] px-2 py-0.5 text-[11px] font-bold text-white">我的排名</span>}
      </span>
      <span className="shrink-0 text-right">
        <span className="block font-black tabular-nums">{entry.points.toLocaleString()} 分</span>
        <span className="block text-xs text-muted tabular-nums">完成 {entry.questions} 題</span>
      </span>
    </div>
  );
}

export function Leaderboard({ data, loading, error, onRetry, board, onBoardChange }: {
  data: LeaderboardData | null; loading: boolean; error: string | null;
  onRetry: () => void; board: string; onBoardChange: (b: string) => void;
}) {
  const [claiming, setClaiming] = useState<number | null>(null);
  const [opened, setOpened] = useState<number | null>(null);
  const [claimError, setClaimError] = useState<string | null>(null);
  const claim = async (tier: number) => {
    setClaiming(tier); setClaimError(null);
    try {
      await apiPost(`/leaderboard/chests/${tier}/claim`);
      setOpened(tier);
      onRetry();
    } catch (err) { setClaimError(errorMessage(err)); }
    finally { setClaiming(null); }
  };
  const rest = data?.entries.slice(3) ?? [];
  const myOutside = data?.myRank && data.myRank.rank > data.entries.length ? data.myRank : null;
  const progress = data?.nextChest ? Math.min(100, Math.round((data.lifetimePoints / data.nextChest.threshold) * 100)) : 100;
  return (
    <div className="space-y-4 pb-24">
      <div className="flex gap-1.5 overflow-x-auto pb-1" role="tablist" aria-label="排行榜分頁">
        {BOARDS.map((b) => (
          <button key={b.key} role="tab" aria-selected={board === b.key} onClick={() => onBoardChange(b.key)}
            className={`shrink-0 rounded-full px-3.5 py-1.5 text-sm font-bold ${board === b.key ? "bg-[var(--mint-teal)] text-white" : "border border-[var(--line)] bg-white/70"}`}>
            {b.label}{data && b.key === `grade${data.myGrade}` ? "・我" : ""}
          </button>
        ))}
      </div>
      <Card title="🏆 排行榜" subtitle={board === "lifetime" ? "終身累計積分（永不清零）" : board === "honor" ? "本月全站榮譽榜（只展示、不發獎）" : `本月累計積分（${data?.monthKey ?? ""}，每月 1 日重新計算）`}>
        {loading && <Skeleton lines={5} />}
        {error && <ErrorState message={error} onRetry={onRetry} />}
        {!loading && !error && data && (data.entries.length === 0 ? (
          <EmptyState icon="🏆" title="這個榜還沒有人上榜" hint="完成題庫、每日簽到、分享好友都能累積積分。"
            action={<Link href="/question-bank"><Button>去刷題</Button></Link>} />
        ) : (
          <>
            <p className="mb-3 text-xs text-muted tabular-nums">共 {data.totalUsers} 位同學上榜</p>
            <Podium entries={data.entries} />
            <div className="mt-3 space-y-2">{rest.map((e) => <Row key={e.rank} entry={e} />)}</div>
          </>
        ))}
      </Card>

      {data && (
        <Card title="🎁 終身寶箱" subtitle={`終身累計 ${data.lifetimePoints.toLocaleString()} 分${data.nextChest ? `・下一箱「${data.nextChest.name}」還差 ${data.nextChest.remaining.toLocaleString()} 分` : "・全部寶箱已開啟"}`}>
          <div className="mb-3 h-3 overflow-hidden rounded-full bg-[var(--mint-teal-soft)]" role="progressbar" aria-valuenow={progress} aria-valuemin={0} aria-valuemax={100}>
            <div className="h-full rounded-full bg-[var(--mint-teal)] transition-all" style={{ width: `${progress}%` }} />
          </div>
          {claimError && <p className="mb-2 text-sm font-bold text-red-600">{claimError}</p>}
          <div className="grid grid-cols-2 gap-3 sm:grid-cols-3">
            {data.chests.map((c) => (
              <div key={c.tier} className={`flex flex-col items-center gap-1.5 rounded-2xl border p-3 text-center ${c.unlockable ? "border-amber-300 bg-amber-50" : "border-[var(--line)]"}`}>
                <span aria-hidden="true" className={`text-4xl ${opened === c.tier ? "chest-open-pop" : ""}`}>{c.claimed ? "📭" : "🎁"}</span>
                <p className="text-sm font-black">{c.emoji} {c.name}</p>
                <p className="text-[11px] text-muted">{c.rarity}・{c.threshold.toLocaleString()} 分</p>
                <ul className="text-left text-xs text-muted">{c.rewards.map((r) => <li key={r.code}>・{r.name}</li>)}</ul>
                <div className="mt-auto w-full pt-1">
                  {c.claimed ? <Button size="sm" variant="outline" className="w-full" disabled>✓ 已開啟</Button>
                    : c.unlockable ? <Button size="sm" className="w-full" loading={claiming === c.tier} onClick={() => void claim(c.tier)}>開寶箱</Button>
                    : <Button size="sm" variant="outline" className="w-full" disabled>還差 {(c.threshold - data.lifetimePoints).toLocaleString()} 分</Button>}
                </div>
              </div>
            ))}
          </div>
          <p className="mt-3 text-xs text-muted">寶箱內容固定、開箱前看得到，不是抽獎；每箱只能開一次、不可購買。獎勵到 <Link href="/shop" className="underline underline-offset-2">商店</Link> 裝備。</p>
        </Card>
      )}

      <Card title="📋 排名規則" subtitle="積分怎麼算、獎勵怎麼發">
        <ul className="list-disc space-y-1.5 pl-5 text-sm">
          <li>獲得 1 Nova＝累計 1 分；花 Nova 買裝飾<b>不扣分、不掉排名</b>。</li>
          <li>只計題庫、每日簽到、分享邀請；優惠碼、禮物盒、後台調整不計，避免洗榜。</li>
          <li>試卷要<b>全部題目都作答</b>才計排行榜積分；中途交卷或未答滿就結算不計分（成績照常記錄）。</li>
          <li>高一／高二／高三分開排名，每月 1 日重新計算；每月每年級前 3 名得專屬頭像框（金冠／銀月／銅書）。</li>
          <li>每月每年級前 5 名各得一張專屬兌換券，到商店二選一：領 Nova 點數（第 1 名 500、2 名 400、3 名 300、4 名 200、5 名 100），或兌換任一純裝飾禮包（頭像框＋稱號＋名稱樣式）。券不能購買，領到的 Nova 不計排行榜積分，60 天內有效。</li>
          <li>做低年級試卷積分折算：低一個年級 50%、低兩個年級 25%（Nova 照發，只影響積分）。學測歷屆與聽力 100%。</li>
          <li>同分比本月完成題數，再同分比誰先達到該分數。</li>
          <li>每月第一次計分鎖定參賽年級，中途改年級下個月才生效；9/1 升年級進新賽季，終身累計與寶箱保留。</li>
          <li>寶箱看終身累計，永不清零；歷史積分由過去題庫／簽到／分享紀錄回算（舊紀錄未存試卷年級，歷史不折算）。</li>
        </ul>
      </Card>

      {data?.myRank && (
        <div className="fixed inset-x-3 bottom-24 z-20 mx-auto max-w-2xl rounded-2xl border border-[var(--mint-teal)] bg-white/95 p-2 shadow-lg backdrop-blur sm:bottom-6">
          <Row entry={data.myRank} />
          <p className="px-2 pt-1 text-[11px] text-muted">
            {data.myRank.rank === 1 ? "你就是第一名，守住它！" : data.gapToAbove != null ? `與上一名差 ${data.gapToAbove.toLocaleString()} 分` : ""}
            {myOutside ? "（前 20 名之外）" : ""}
          </p>
        </div>
      )}
    </div>
  );
}
