"use client";

import Link from "next/link";
import { Leaderboard, type LeaderboardData } from "@/components/Leaderboard";
import { useApi } from "@/lib/api";

export default function LeaderboardPage() {
  const board = useApi<LeaderboardData>("/exam-leaderboard");

  return (
    <div className="space-y-4">
      <header>
        <h1 className="text-xl font-bold sm:text-2xl">🏆 排行榜</h1>
        <p className="text-xs text-muted sm:text-sm">看看大家刷了多少題——排名來自真實的限時段考完成紀錄。</p>
      </header>

      <Leaderboard data={board.data} loading={board.loading} error={board.error} onRetry={() => void board.reload()} />

      <p className="text-center text-xs text-muted">
        <Link href="/dashboard" className="underline underline-offset-2">
          回儀表板
        </Link>
      </p>
    </div>
  );
}
