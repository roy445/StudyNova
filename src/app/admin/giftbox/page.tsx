"use client";

import { useMemo, useState } from "react";
import { Button, Card, EmptyState, Field, Input, Select, useToast } from "@/components/ui";
import { apiPut, errorMessage, useApi } from "@/lib/api";
import {
  DEFAULT_GIFT_PRIZES,
  giftPrizesTotal,
  parseGiftPrizes,
  prizeRewardText,
  type GiftPrize,
  type GiftPrizeKind,
} from "@/server/giftbox";

type SettingsRow = { key: string; value: Record<string, unknown> };

type WinnerRow = {
  id: string;
  userId: string;
  displayName: string | null;
  novaId: string | null;
  claimDate: string;
  prizeId: string;
  prizeLabel: string;
  grantedAt: string;
};

const KIND_LABELS: Record<GiftPrizeKind, string> = { nova: "Nova", xp: "XP", membership: "Pro 天數" };

function newPrizeId(): string {
  return `prize-${Date.now().toString(36)}-${Math.random().toString(36).slice(2, 6)}`;
}

function amountValue(value: number | undefined): string {
  return value === undefined ? "" : String(value);
}

function amountPatch(value: string): number | undefined {
  const n = Math.floor(Number(value));
  return Number.isFinite(n) && n > 0 ? n : undefined;
}

export default function AdminGiftboxPage() {
  const toast = useToast();
  const settings = useApi<{ settings: SettingsRow[] }>("/admin/settings");
  const winners = useApi<{ winners: WinnerRow[] }>("/admin/giftbox/winners");
  const savedPrizes = useMemo(
    () => parseGiftPrizes(settings.data?.settings.find((setting) => setting.key === "giftbox_prizes")?.value) ?? DEFAULT_GIFT_PRIZES,
    [settings.data],
  );
  const [editedPrizes, setEditedPrizes] = useState<GiftPrize[] | null>(null);
  const prizes = editedPrizes ?? savedPrizes;
  const [busy, setBusy] = useState(false);

  const total = useMemo(() => giftPrizesTotal(prizes), [prizes]);
  const valid = useMemo(() => parseGiftPrizes({ prizes }) !== null, [prizes]);

  const updatePrize = (id: string, patch: Partial<GiftPrize>) =>
    setEditedPrizes(prizes.map((row) => (row.id === id ? { ...row, ...patch } : row)));

  const save = async () => {
    if (!valid) {
      toast.push("error", "獎品表無效：機率合計必須是 100%，且每列都要有名稱、機率與至少一種獎勵。");
      return;
    }
    setBusy(true);
    try {
      await apiPut("/admin/settings/giftbox_prizes", { value: { prizes } });
      await settings.reload();
      setEditedPrizes(null);
      toast.push("success", "禮物盒獎品表已儲存，全站立即套用");
    } catch (err) {
      toast.push("error", errorMessage(err));
    } finally {
      setBusy(false);
    }
  };

  return (
    <div className="space-y-4">
      <div>
        <h1 className="text-lg font-black">🎁 禮物盒管理</h1>
        <p className="mt-1 text-xs leading-5 text-muted">
          每天每人限開一次（台灣時間），中獎機率會公開顯示在我的頁面禮物盒。獎品用真實的 Nova、XP、Pro 天數發放；修改獎品表後立即生效。
        </p>
        <p className="mt-1 text-xs leading-5 text-[#ffd98a]">
          上線前請先執行 pnpm db:migrate:release 套用 0142_giftbox_claims.sql，否則禮物盒 API 會因為缺少資料表而失敗。
        </p>
      </div>

      <Card title="獎品表" subtitle="機率合計必須是 100%。種類只是顯示分類，實際發放看下方的 Nova、XP、Pro 天數欄位。">
        <div className="space-y-3">
          {prizes.map((prize) => (
            <div key={prize.id} className="rounded-xl border border-[var(--line)] p-3">
              <div className="grid gap-2 sm:grid-cols-2 lg:grid-cols-6">
                <Field label="獎品名稱">
                  <Input value={prize.label} onChange={(e) => updatePrize(prize.id, { label: e.target.value })} />
                </Field>
                <Field label="種類">
                  <Select value={prize.kind} onChange={(e) => updatePrize(prize.id, { kind: e.target.value as GiftPrizeKind })}>
                    {(Object.keys(KIND_LABELS) as GiftPrizeKind[]).map((kind) => (
                      <option key={kind} value={kind}>{KIND_LABELS[kind]}</option>
                    ))}
                  </Select>
                </Field>
                <Field label="Nova">
                  <Input type="number" min={0} value={amountValue(prize.nova)} onChange={(e) => updatePrize(prize.id, { nova: amountPatch(e.target.value) })} />
                </Field>
                <Field label="XP">
                  <Input type="number" min={0} value={amountValue(prize.xp)} onChange={(e) => updatePrize(prize.id, { xp: amountPatch(e.target.value) })} />
                </Field>
                <Field label="Pro 天數">
                  <Input type="number" min={0} value={amountValue(prize.days)} onChange={(e) => updatePrize(prize.id, { days: amountPatch(e.target.value) })} />
                </Field>
                <Field label="機率（%）">
                  <Input type="number" min={0} step={0.5} value={String(prize.probability)} onChange={(e) => updatePrize(prize.id, { probability: Number(e.target.value) || 0 })} />
                </Field>
              </div>
              <div className="mt-2 flex items-center justify-between gap-2">
                <span className="text-xs text-muted">實際發放：{prizeRewardText(prize)}</span>
                <Button size="sm" variant="ghost" disabled={prizes.length <= 1} onClick={() => setEditedPrizes(prizes.filter((row) => row.id !== prize.id))}>刪除</Button>
              </div>
            </div>
          ))}
        </div>
        <div className="mt-3 flex flex-wrap items-center gap-3">
          <Button size="sm" variant="ghost" onClick={() => setEditedPrizes([...prizes, { id: newPrizeId(), label: "新獎品", kind: "nova", nova: 10, probability: 0 }])}>新增獎品</Button>
          <span className={`text-xs font-bold tabular-nums ${Math.abs(total - 100) < 0.001 ? "text-emerald-300" : "text-rose-300"}`}>機率合計：{total}%{Math.abs(total - 100) < 0.001 ? "（正確）" : "（必須是 100%）"}</span>
          <Button loading={busy} disabled={!valid || busy} onClick={() => void save()}>儲存獎品表</Button>
        </div>
      </Card>

      <Card title="中獎紀錄（最近 100 筆）" subtitle="所有使用者開禮物盒的中獎紀錄。">
        {winners.error ? (
          <p className="text-xs leading-5 text-rose-300">讀取失敗：{winners.error}（若資料表尚未建立，請先套用 0142 遷移。）</p>
        ) : (
          <div className="max-h-96 space-y-1 overflow-y-auto scroll-thin">
            {winners.data?.winners.map((row) => (
              <div key={row.id} className="flex items-center justify-between gap-2 border-b border-[var(--line)] py-1.5 text-xs">
                <span className="min-w-0 flex-1 truncate">{row.displayName ?? "（已刪除帳號）"}{row.novaId ? ` · ${row.novaId}` : ""}</span>
                <span className="shrink-0 truncate">{row.prizeLabel}</span>
                <span className="shrink-0 tabular-nums text-muted">{row.claimDate}</span>
              </div>
            ))}
            {!winners.data?.winners.length && !winners.loading && <EmptyState icon="🎁" title="還沒有中獎紀錄" />}
          </div>
        )}
      </Card>
    </div>
  );
}
