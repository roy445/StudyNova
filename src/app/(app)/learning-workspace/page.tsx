"use client";

import Link from "next/link";
import { useRouter } from "next/navigation";
import { Badge, Button, Card } from "@/components/ui";
import { AIStudyWorkspace } from "@/features/study/panels-a";

export default function LearningWorkspacePage() {
  const router = useRouter();

  return (
    <main className="mx-auto w-full max-w-7xl space-y-5 pb-[calc(6rem+env(safe-area-inset-bottom))]">
      <header className="flex flex-wrap items-center justify-between gap-3 rounded-2xl border border-teal-300/25 bg-teal-300/[.04] p-4 sm:p-5">
        <div className="min-w-0">
          <div className="flex flex-wrap items-center gap-2">
            <Badge tone="cyan">StudyNova v1.2.0</Badge>
            <Badge tone="violet">獨立 AI 專區</Badge>
          </div>
          <h1 className="mt-2 text-2xl font-black text-[#1e293b] sm:text-3xl">AI 教材工作區</h1>
          <p className="mt-1 max-w-3xl text-sm leading-6 text-muted">這是一個獨立工作區。從教材匯入、內容理解到摘要、講義、單字、測驗、Novi、朗讀與複習，都在這裡完成；不會和學習中心其他工具混在同一個畫面。</p>
        </div>
        <Link href="/study" className="shrink-0"><Button size="sm" variant="ghost">回到學習中心</Button></Link>
      </header>
      <Card className="border border-violet-300/20 bg-violet-300/[.04] !p-4 sm:!p-5">
        <div className="grid gap-3 text-sm sm:grid-cols-3">
          <div><p className="font-bold text-[#0b6fa4]">一份教材</p><p className="mt-1 text-xs leading-5 text-muted">選取或上傳一次，後續所有功能沿用同一個教材 ID。</p></div>
          <div><p className="font-bold text-[#6d28d9]">一個工作區</p><p className="mt-1 text-xs leading-5 text-muted">整理、生成、問答與複習集中管理，來源與狀態清楚可追蹤。</p></div>
          <div><p className="font-bold text-[#92400e]">真實保存</p><p className="mt-1 text-xs leading-5 text-muted">沿用既有登入、權限、額度、Nova 與 AI provider 流程。</p></div>
        </div>
      </Card>
      <AIStudyWorkspace onNavigate={(tab) => router.push(`/study?tab=${encodeURIComponent(tab)}`)} />
    </main>
  );
}
