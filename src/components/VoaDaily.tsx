"use client";

import { useState } from "react";
import { Badge, Button, Card, EmptyState, ErrorState, Skeleton, useToast } from "@/components/ui";
import { apiPost, useApi } from "@/lib/api";

export const VOA_CREDIT = "來源：VOA Learning English（美國政府作品，公有領域）";

type VoaStory = { id: string; title: string; audioUrl: string; transcript: string; level: string; sourceUrl: string };
type VoaToday = { story: VoaStory | null };

const LEVEL_LABEL: Record<string, string> = { beginner: "初級", intermediate: "中級" };

export default function VoaDaily() {
  const toast = useToast();
  const today = useApi<VoaToday>("/voa/today");
  const [showTranscript, setShowTranscript] = useState(false);
  const [completed, setCompleted] = useState(false);
  const [busy, setBusy] = useState(false);

  const story = today.data?.story ?? null;

  const complete = async () => {
    if (!story || busy || completed) return;
    setBusy(true);
    try {
      const result = await apiPost<{ completed: boolean }>(`/voa/${story.id}/complete`, {});
      if (result.completed) {
        setCompleted(true);
        toast.push("success", "今日 VOA 聽力已完成！");
      }
    } catch (error) {
      toast.push("error", error instanceof Error ? error.message : "完成記錄失敗，請稍後再試");
    } finally {
      setBusy(false);
    }
  };

  return (
    <Card title="VOA 每日聽力" subtitle="每天一篇 VOA Learning English，先聽再看逐字稿。">
      {today.loading && <Skeleton lines={4} />}
      {today.error && <ErrorState message={today.error} onRetry={today.reload} />}
      {!today.loading && !today.error && !story && (
        <EmptyState title="今日 VOA 聽力尚未準備好" hint="管理員匯入 VOA 故事後，這裡每天會輪播一篇新的聽力。" />
      )}
      {story && (
        <div className="space-y-4">
          <div className="flex flex-wrap items-start justify-between gap-2">
            <div className="min-w-0">
              <p className="break-words text-lg font-black text-white">{story.title}</p>
              <p className="mt-1 text-xs text-muted">{VOA_CREDIT}</p>
            </div>
            <Badge tone={story.level === "beginner" ? "cyan" : "violet"}>{LEVEL_LABEL[story.level] ?? story.level}</Badge>
          </div>
          <audio controls preload="none" src={story.audioUrl} className="min-h-11 w-full">
            你的瀏覽器不支援音訊播放，請改用其他瀏覽器。
          </audio>
          <div>
            <Button variant="outline" size="sm" onClick={() => setShowTranscript((value) => !value)}>
              {showTranscript ? "隱藏逐字稿" : "顯示逐字稿"}
            </Button>
            {showTranscript && (
              <div className="mt-3 max-h-72 overflow-y-auto whitespace-pre-wrap rounded-xl border border-white/10 bg-black/20 p-4 text-sm leading-7 text-slate-100">
                {story.transcript}
              </div>
            )}
            {!showTranscript && <p className="mt-2 text-xs text-muted">建議先完整聽一次，再對照逐字稿檢查沒聽懂的地方。</p>}
          </div>
          <div className="flex flex-wrap items-center gap-3">
            {completed ? (
              <Badge tone="green">✓ 今日聽力已完成</Badge>
            ) : (
              <Button className="w-full sm:w-auto" loading={busy} onClick={() => void complete()}>
                完成今日聽力
              </Button>
            )}
            {story.sourceUrl && (
              <a href={story.sourceUrl} target="_blank" rel="noopener noreferrer" className="text-xs text-cyan-200 underline">
                在 VOA 官網查看原文 →
              </a>
            )}
          </div>
        </div>
      )}
    </Card>
  );
}
