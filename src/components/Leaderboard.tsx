"use client";

import Link from "next/link";
import { Button, Card, EmptyState, ErrorState, Skeleton } from "@/components/ui";
import { UserAvatar } from "@/components/UserAvatar";

export type LeaderboardEntry = {
  rank: number;
  displayName: string;
  avatarSeed: string;
  avatarChoice: string;
  equippedFrameCode: string | null;
  completedQuestions: number;
  correctAnswers: number;
  attempts: number;
  isMe: boolean;
};

export type LeaderboardData = {
  metric: "completedQuestions";
  entries: LeaderboardEntry[];
  myRank: LeaderboardEntry | null;
  totalUsers: number;
};

type LeaderboardProps = {
  data: LeaderboardData | null;
  loading: boolean;
  error: string | null;
  onRetry: () => void;
};

function LeaderboardRow({ entry }: { entry: LeaderboardEntry }) {
  const name = entry.displayName?.trim() || "同學";
  return (
    <div
      className={`flex min-w-0 items-center gap-2 rounded-xl border px-3 py-2.5 text-sm sm:gap-3 ${
        entry.isMe ? "border-[var(--mint-teal)] bg-[var(--mint-teal-soft)]" : "border-[var(--line)]"
      }`}
    >
      <span
        className={`w-8 shrink-0 text-center text-sm font-bold tabular-nums ${
          entry.rank <= 3 ? "text-[var(--mint-teal-dark)]" : "text-muted"
        }`}
      >
        #{entry.rank}
      </span>
      <UserAvatar avatarSeed={entry.avatarSeed} avatarChoice={entry.avatarChoice} frameCode={entry.equippedFrameCode} displayName={name} size={36} />
      <span className="min-w-0 flex-1 truncate font-semibold">
        {entry.isMe ? "你" : name}
        {entry.isMe && <span className="ml-2 rounded-full bg-[var(--mint-teal)] px-2 py-0.5 text-[11px] font-bold text-white">我的排名</span>}
      </span>
      <span className="shrink-0 text-right">
        <span className="block font-bold tabular-nums">完成 {entry.completedQuestions} 題</span>
        <span className="block text-xs text-muted tabular-nums">
          答對 {entry.correctAnswers} 題・{entry.attempts} 次測驗
        </span>
      </span>
    </div>
  );
}

export function Leaderboard({ data, loading, error, onRetry }: LeaderboardProps) {
  const myRankOutsideTop = data?.myRank && data.myRank.rank > data.entries.length ? data.myRank : null;

  return (
    <Card
      title="🏆 排行榜"
      subtitle="依限時段考已完成題數排名；同題數以答對題數決勝，再同分以較早完成者優先。只有真正完成過測驗的同學才會上榜。"
    >
      {loading && <Skeleton lines={5} />}
      {error && <ErrorState message={error} onRetry={onRetry} />}
      {!loading && !error && data && (
        <>
          {data.entries.length === 0 ? (
            <EmptyState
              icon="🏆"
              title="還沒有人完成測驗"
              hint="先去刷一題吧，完成一次限時段考就會出現在這裡。"
              action={
                <Link href="/exam-hubs">
                  <Button>去刷題</Button>
                </Link>
              }
            />
          ) : (
            <>
              <p className="mb-3 text-xs text-muted tabular-nums">共 {data.totalUsers} 位同學上榜</p>
              <div className="space-y-2">
                {data.entries.map((entry) => (
                  <LeaderboardRow key={entry.rank} entry={entry} />
                ))}
              </div>
              {myRankOutsideTop && (
                <div className="mt-3 rounded-xl border border-[var(--mint-teal)] bg-[var(--mint-teal-soft)] p-3 text-sm">
                  <p className="font-semibold">你的排名：第 {myRankOutsideTop.rank} 名</p>
                  <p className="mt-0.5 text-xs text-muted tabular-nums">
                    完成 {myRankOutsideTop.completedQuestions} 題・答對 {myRankOutsideTop.correctAnswers} 題・
                    {myRankOutsideTop.attempts} 次測驗
                  </p>
                </div>
              )}
              <div className="mt-3 text-center">
                <Link href="/exam-hubs">
                  <Button variant="outline" size="sm">
                    去刷題，往上衝
                  </Button>
                </Link>
              </div>
            </>
          )}
        </>
      )}
    </Card>
  );
}
