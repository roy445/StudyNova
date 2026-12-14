"use client";

import Link from "next/link";
import { useState } from "react";
import { Leaderboard, type LeaderboardData } from "@/components/Leaderboard";
import { useApi } from "@/lib/api";

export default function LeaderboardPage() {
  const [board, setBoard] = useState<string>("");
  const query = board ? `/exam-leaderboard?board=${board}` : "/exam-leaderboard";
  const data = useApi<LeaderboardData>(query, [board]);
  const activeBoard = board || data.data?.board || "grade1";
  return (
    <div className="space-y-4">
      <header>
        <h1 className="text-xl font-bold sm:text-2xl">🏆 排行榜</h1>
        <p className="text-xs text-muted sm:text-sm">分年級月榜公平競爭，終身累計開寶箱拿獨家裝飾。</p>
      </header>
      <Leaderboard data={data.data} loading={data.loading} error={data.error}
        onRetry={() => void data.reload()} board={activeBoard} onBoardChange={setBoard} />
      <p className="text-center text-xs text-muted">
        <Link href="/dashboard" className="underline underline-offset-2">回儀表板</Link>
      </p>
    </div>
  );
}
