"use client";

import { useMemo } from "react";
import Link from "next/link";
import { Badge, Button, Card, EmptyState, Skeleton } from "@/components/ui";
import GiftEventCard, { type UserGiftEvent } from "@/components/GiftEventCard";
import GiftRain from "@/components/GiftRain";
import { useApi } from "@/lib/api";
import type { GiftPrize } from "@/server/giftbox";

type GiftboxStatusResponse = {
  event: UserGiftEvent | null;
  upcoming: UserGiftEvent | null;
  canOpen: boolean;
  myClaim: { prizeId: string; prizeLabel: string; claimDate: string; grantedAt: string } | null;
};

/**
 * 沒有進行中活動時用的範例活動：只看排版與開獎動畫，不會真的發放獎勵。
 * 獎品表用禮物盒原本的預設分配（合計 100%）。
 */
function buildSampleEvent(): UserGiftEvent {
  const today = new Date();
  const pad = (n: number) => String(n).padStart(2, "0");
  const date = (d: Date) => `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`;
  const end = new Date(today);
  end.setDate(end.getDate() + 7);
  const prizes: GiftPrize[] = [
    { id: "sample-nova-10", label: "Nova +10", kind: "nova", nova: 10, probability: 40 },
    { id: "sample-nova-30", label: "Nova +30", kind: "nova", nova: 30, probability: 25 },
    { id: "sample-nova-60", label: "Nova +60", kind: "nova", nova: 60, probability: 15 },
    { id: "sample-nova-100-xp-50", label: "Nova +100、XP +50", kind: "nova", nova: 100, xp: 50, probability: 10 },
    { id: "sample-xp-150", label: "XP +150", kind: "xp", xp: 150, probability: 5 },
    { id: "sample-pro-1", label: "Nova Pro 1 天", kind: "membership", days: 1, probability: 3 },
    { id: "sample-pro-3", label: "Nova Pro 3 天", kind: "membership", days: 3, probability: 1.5 },
    { id: "sample-pro-7", label: "Nova Pro 7 天", kind: "membership", days: 7, probability: 0.5 },
  ];
  return {
    id: "sample",
    title: "範例禮物活動",
    announcementTitle: "範例禮物活動（預覽）",
    announcementBody: "這是範例活動，僅供預覽排版與開獎動畫，不會真的發放獎勵。",
    status: "live",
    startDate: date(today),
    endDate: date(end),
    dailyOpenTime: "20:00",
    maxDrawsPerUser: 1,
    prizes,
    window: { state: "open", nextOpenAt: null, opensAt: "20:00", closesAt: null },
    active: true,
    drawsUsed: 0,
    drawsLeft: 1,
  };
}

export default function AdminGiftboxPreviewPage() {
  const status = useApi<GiftboxStatusResponse>("/giftbox/status");
  const sample = useMemo(() => buildSampleEvent(), []);
  const realEvent = status.data?.event ?? null;
  const realUpcoming = status.data?.upcoming ?? null;
  const hasReal = realEvent !== null || realUpcoming !== null;
  const shownEvent = realEvent ?? (hasReal ? null : sample);
  const shownPrizes = shownEvent?.prizes ?? realUpcoming?.prizes ?? [];

  return (
    <div className="space-y-4">
      <GiftRain />
      <Card
        title={<span className="flex flex-wrap items-center gap-2">禮物盒預覽 <Badge tone="gold">預覽</Badge></span>}
        subtitle="使用者在個人設定「禮物盒」看到的抽獎畫面。預覽模式只播開獎動畫，不會真的發放獎勵。"
        action={<Link href="/admin/giftbox" className="text-sm font-bold text-[#7dd3fc] underline">禮物盒管理・試播預覽 →</Link>}
      >
        {status.loading ? (
          <Skeleton lines={4} />
        ) : status.error ? (
          <EmptyState
            icon="🎁"
            title="禮物盒狀態載入失敗"
            hint={status.error}
            action={<Button size="sm" onClick={() => void status.reload()}>重試</Button>}
          />
        ) : (
          <>
            <p className="mb-3 text-xs leading-5 text-muted">
              {hasReal
                ? "目前有進行中的活動，以下是該活動的實際內容（預覽模式，不會真的發放）。"
                : "目前沒有進行中的活動，以下是範例活動，僅供預覽排版與開獎動畫。"}
            </p>
            <GiftEventCard
              key={shownEvent?.id ?? "none"}
              event={shownEvent}
              upcoming={realUpcoming}
              canOpen={false}
              myClaim={null}
              onOpened={() => {}}
              preview
            />
          </>
        )}
      </Card>
      <Card
        title="中獎機率（公開）"
        subtitle={hasReal ? "這個活動的全部獎品與機率，合計 100%。" : "範例獎品表，合計 100%（不是真的活動）。"}
      >
        {shownPrizes.length === 0 ? (
          <EmptyState icon="🎁" title="目前沒有獎品" hint="沒有進行中的活動，也沒有可預覽的獎品表。" />
        ) : (
          <div className="space-y-2">
            {shownPrizes.map((prize) => (
              <div key={prize.id} className="flex items-center justify-between gap-2 border-b border-[var(--line)] pb-2 last:border-0 last:pb-0">
                <div>
                  <div className="text-sm font-bold">{prize.label}</div>
                  <div className="text-xs text-muted">{prize.probability}%</div>
                </div>
                <div className="h-2 w-40 overflow-hidden rounded-full bg-white/10">
                  <div className="h-full rounded-full bg-gradient-to-r from-[#ffc857] to-[#ff9f43]" style={{ width: `${Math.max(prize.probability, 1)}%` }} />
                </div>
              </div>
            ))}
          </div>
        )}
      </Card>
    </div>
  );
}
