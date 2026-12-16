"use client";

import { useMemo, useState } from "react";
import { Button, Card, EmptyState, Field, Input, Select, Textarea, useToast } from "@/components/ui";
import { apiPost, apiPut, errorMessage, useApi } from "@/lib/api";
import GiftEventCard, { type UserGiftEvent } from "@/components/GiftEventCard";
import {
  DEFAULT_GIFT_PRIZES,
  giftPrizesTotal,
  normalizeGiftPrize,
  parseGiftPrizes,
  prizeRewardText,
  type GiftEventStatus,
  type GiftEventWindow,
  type GiftPrize,
  type GiftPrizeKind,
} from "@/server/giftbox";

type SettingsRow = { key: string; value: Record<string, unknown> };

type WinnerRow = {
  id: string;
  userId: string;
  displayName: string | null;
  novaId: string | null;
  eventId: string | null;
  eventTitle: string | null;
  claimDate: string;
  prizeId: string;
  prizeLabel: string;
  grantedAt: string;
};

type AdminEvent = {
  id: string;
  title: string;
  announcementTitle: string;
  announcementBody: string;
  status: GiftEventStatus;
  startDate: string;
  endDate: string;
  dailyOpenTime: string;
  maxDrawsPerUser: number;
  prizes: GiftPrize[];
  window: GiftEventWindow;
  active: boolean;
  createdAt: string;
  updatedAt: string;
  draws: number;
};

type Analytics = {
  event: AdminEvent;
  totalDraws: number;
  uniqueDrawers: number;
  perDay: Array<{ date: string; count: number }>;
  distribution: Array<{ prizeId: string; prizeLabel: string; count: number; percent: number }>;
};

const KIND_LABELS: Record<GiftPrizeKind, string> = { nova: "Nova", xp: "XP", membership: "Pro 天數", membership_permanent: "永久 Pro" };

const STATUS_LABELS: Record<GiftEventStatus, string> = { draft: "草稿", scheduled: "已排程", live: "進行中", ended: "已結束" };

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

function todayPlus(days: number): string {
  const d = new Date(Date.now() + 480 * 60_000 + days * 86_400_000);
  return d.toISOString().slice(0, 10);
}

function PrizeTableEditor({ prizes, onChange }: { prizes: GiftPrize[]; onChange: (next: GiftPrize[]) => void }) {
  const total = useMemo(() => giftPrizesTotal(prizes), [prizes]);
  // Every edit goes through normalizeGiftPrize, so state (and therefore
  // the payload and the 實際發放 preview) can never carry a non-kind
  // amount the admin did not explicitly opt into as a combo.
  const updatePrize = (id: string, patch: Partial<GiftPrize>) =>
    onChange(prizes.map((row) => (row.id === id ? normalizeGiftPrize({ ...normalizeGiftPrize(row), ...patch }) : row)));
  // Switching kind resets to kind-only: combo is dropped and only an
  // amount matching the new kind (if the row already had one) survives.
  const changeKind = (prize: GiftPrize, kind: GiftPrizeKind) =>
    onChange(
      prizes.map((row) =>
        row.id === prize.id
          ? normalizeGiftPrize({
              id: row.id,
              label: row.label,
              kind,
              ...(kind === "nova" && prize.nova ? { nova: prize.nova } : {}),
              ...(kind === "xp" && prize.xp ? { xp: prize.xp } : {}),
              ...(kind === "membership" && prize.days ? { days: prize.days } : {}),
              probability: row.probability,
            })
          : row,
      ),
    );
  return (
    <div className="space-y-3">
      {prizes.map((rawPrize) => {
        const prize = normalizeGiftPrize(rawPrize);
        // Kind-only by default: show just the amount field matching the
        // kind (none for permanent Pro). Extra fields appear only when
        // 組合獎勵 is explicitly checked; permanent Pro never shows days.
        const showNova = prize.kind === "nova" || prize.combo === true;
        const showXp = prize.kind === "xp" || prize.combo === true;
        const showDays = prize.kind === "membership" || (prize.combo === true && prize.kind !== "membership_permanent");
        return (
        <div key={prize.id} className="rounded-xl border border-[var(--line)] p-3">
          <div className="grid gap-2 sm:grid-cols-2 lg:grid-cols-6">
            <Field label="獎品名稱">
              <Input value={prize.label} onChange={(e) => updatePrize(prize.id, { label: e.target.value })} />
            </Field>
            <Field label="種類">
              <Select value={prize.kind} onChange={(e) => changeKind(prize, e.target.value as GiftPrizeKind)}>
                {(Object.keys(KIND_LABELS) as GiftPrizeKind[]).map((kind) => (
                  <option key={kind} value={kind}>{KIND_LABELS[kind]}</option>
                ))}
              </Select>
            </Field>
            {showNova && (
              <Field label={prize.kind === "nova" ? "Nova" : "額外 Nova"}>
                <Input type="number" min={1} value={amountValue(prize.nova)} onChange={(e) => updatePrize(prize.id, { nova: amountPatch(e.target.value) })} />
              </Field>
            )}
            {showXp && (
              <Field label={prize.kind === "xp" ? "XP" : "額外 XP"}>
                <Input type="number" min={1} value={amountValue(prize.xp)} onChange={(e) => updatePrize(prize.id, { xp: amountPatch(e.target.value) })} />
              </Field>
            )}
            {showDays && (
              <Field label={prize.kind === "membership" ? "Pro 天數" : "額外 Pro 天數"}>
                <Input type="number" min={1} value={amountValue(prize.days)} onChange={(e) => updatePrize(prize.id, { days: amountPatch(e.target.value) })} />
              </Field>
            )}
            <Field label="機率（%）">
              <Input type="number" min={0} step={0.5} value={String(prize.probability)} onChange={(e) => updatePrize(prize.id, { probability: Number(e.target.value) || 0 })} />
            </Field>
          </div>
          <label className="mt-2 flex items-center gap-2 text-xs text-muted">
            <input
              type="checkbox"
              checked={prize.combo === true}
              onChange={(e) => updatePrize(prize.id, { combo: e.target.checked ? true : undefined })}
            />
            組合獎勵（額外加發其他種類；不勾選就只發「{KIND_LABELS[prize.kind]}」這一種）
          </label>
          <div className="mt-2 flex items-center justify-between gap-2">
            <span className="text-xs text-muted">
              實際發放：{prizeRewardText(prize)}
              {prize.kind === "membership_permanent" ? "（永久，不需填天數）" : ""}
            </span>
            <Button size="sm" variant="ghost" disabled={prizes.length <= 1} onClick={() => onChange(prizes.filter((row) => row.id !== prize.id))}>刪除</Button>
          </div>
        </div>
        );
      })}
      <div className="flex flex-wrap items-center gap-3">
        <Button size="sm" variant="ghost" onClick={() => onChange([...prizes, { id: newPrizeId(), label: "新獎品", kind: "nova", nova: 10, probability: 0 }])}>新增獎品</Button>
        <span className={`text-xs font-bold tabular-nums ${Math.abs(total - 100) < 0.001 ? "text-[#0B3D36]" : "text-[#C92A2E]"}`}>機率合計：{total}%{Math.abs(total - 100) < 0.001 ? "（正確）" : "（必須是 100%）"}</span>
      </div>
    </div>
  );
}

type EventForm = {
  title: string;
  announcementTitle: string;
  announcementBody: string;
  startDate: string;
  endDate: string;
  dailyOpenTime: string;
  maxDrawsPerUser: number;
  prizes: GiftPrize[];
};

function defaultForm(savedPrizes: GiftPrize[]): EventForm {
  return {
    title: "",
    announcementTitle: "",
    announcementBody: "",
    startDate: todayPlus(0),
    endDate: todayPlus(6),
    dailyOpenTime: "20:00",
    maxDrawsPerUser: 1,
    prizes: savedPrizes.map(normalizeGiftPrize),
  };
}

export default function AdminGiftboxPage() {
  const toast = useToast();
  const settings = useApi<{ settings: SettingsRow[] }>("/admin/settings");
  const eventsApi = useApi<{ events: AdminEvent[] }>("/admin/giftbox/events");
  const allWinners = useApi<{ winners: WinnerRow[] }>("/admin/giftbox/winners");
  const savedPrizes = useMemo(
    () => parseGiftPrizes(settings.data?.settings.find((setting) => setting.key === "giftbox_prizes")?.value) ?? DEFAULT_GIFT_PRIZES,
    [settings.data],
  );
  const [editedPrizes, setEditedPrizes] = useState<GiftPrize[] | null>(null);
  const prizes = editedPrizes ?? savedPrizes;
  const [busy, setBusy] = useState(false);

  const [selectedId, setSelectedId] = useState<string | null>(null);
  const [form, setForm] = useState<EventForm | null>(null);
  const [editingId, setEditingId] = useState<string | null>(null);
  const [showPreview, setShowPreview] = useState(false);
  const analytics = useApi<Analytics>(selectedId ? `/admin/giftbox/events/${selectedId}/analytics` : null);
  const eventWinners = useApi<{ winners: WinnerRow[] }>(selectedId ? `/admin/giftbox/events/${selectedId}/winners` : null);

  const selected = eventsApi.data?.events.find((e) => e.id === selectedId) ?? null;
  const analyticsMaxPerDay = useMemo(
    () => Math.max(1, ...(analytics.data?.perDay.map((d) => d.count) ?? [1])),
    [analytics.data],
  );
  const formValid = useMemo(() => form !== null && form.title.trim() !== "" && parseGiftPrizes({ prizes: form.prizes }) !== null, [form]);

  const saveDefaultPrizes = async () => {
    if (parseGiftPrizes({ prizes }) === null) {
      toast.push("error", "獎品表無效：機率合計必須是 100%，且每列都要有名稱、機率與該種類的獎勵數量（永久 Pro 除外；組合獎勵需明確勾選）。");
      return;
    }
    setBusy(true);
    try {
      await apiPut("/admin/settings/giftbox_prizes", { value: { prizes: prizes.map(normalizeGiftPrize) } });
      await settings.reload();
      setEditedPrizes(null);
      toast.push("success", "預設獎品表已儲存，新活動會用它來預填");
    } catch (err) {
      toast.push("error", errorMessage(err));
    } finally {
      setBusy(false);
    }
  };

  const saveEvent = async () => {
    if (!form || !formValid) {
      toast.push("error", "活動資料無效：請填標題，獎品機率合計必須是 100%。");
      return;
    }
    setBusy(true);
    try {
      const payload = { ...form, prizes: form.prizes.map(normalizeGiftPrize) };
      if (editingId) {
        await apiPut(`/admin/giftbox/events/${editingId}`, payload);
        toast.push("success", "活動已更新");
      } else {
        const created = await apiPost<{ event: AdminEvent }>("/admin/giftbox/events", payload);
        setSelectedId(created.event.id);
        toast.push("success", "活動已建立（草稿），發布後才會公告給使用者");
      }
      await eventsApi.reload();
      setForm(null);
      setEditingId(null);
      setShowPreview(false);
    } catch (err) {
      toast.push("error", errorMessage(err));
    } finally {
      setBusy(false);
    }
  };

  const setStatus = async (event: AdminEvent, status: GiftEventStatus) => {
    setBusy(true);
    try {
      await apiPut(`/admin/giftbox/events/${event.id}`, { status });
      await eventsApi.reload();
      toast.push("success", status === "ended" ? "活動已結束" : status === "draft" ? "已回到草稿，公告已下架" : "已發布，公告已同步到全站");
    } catch (err) {
      toast.push("error", errorMessage(err));
    } finally {
      setBusy(false);
    }
  };

  const previewEvent: UserGiftEvent | null = form
    ? {
        id: editingId ?? "preview",
        title: form.title || "（活動標題）",
        announcementTitle: form.announcementTitle,
        announcementBody: form.announcementBody,
        status: "live",
        startDate: form.startDate,
        endDate: form.endDate,
        dailyOpenTime: form.dailyOpenTime,
        maxDrawsPerUser: form.maxDrawsPerUser,
        prizes: form.prizes.map(normalizeGiftPrize),
        window: { state: "open", nextOpenAt: null, opensAt: form.dailyOpenTime, closesAt: null },
        active: true,
        drawsUsed: 0,
        drawsLeft: form.maxDrawsPerUser,
      }
    : null;

  const winners = selectedId ? eventWinners.data?.winners ?? [] : allWinners.data?.winners ?? [];

  return (
    <div className="space-y-4">
      <div>
        <h1 className="text-lg font-black">🎁 禮物盒管理</h1>
        <p className="mt-1 text-xs leading-5 text-muted">
          禮物盒現在是管理員發送的活動：先寫公告讓大家期待，再不定時發送。活動期間每天 {`20:00`}（可改）開放抽獎，每人每活動限抽次數由你決定；大獎是永久 Nova Pro。獎品用真實的 Nova、XP、Pro 發放。
        </p>
        <p className="mt-1 text-xs leading-5 text-[#92400e]">
          上線前請先執行 pnpm db:migrate:release 套用 0143_gift_events.sql，否則禮物活動 API 會因為缺少資料表而失敗。
        </p>
      </div>

      <Card
        title="禮物活動"
        subtitle="建立活動 → 寫好公告 → 發布（公告同步到全站）→ 活動期間每天 20:00 開放抽獎。日期在結束前都可以改；有人抽過後就不能再改獎品表。"
        action={<Button size="sm" onClick={() => { setEditingId(null); setForm(defaultForm(savedPrizes)); setShowPreview(false); }}>新增活動</Button>}
      >
        {eventsApi.error ? (
          <p className="text-xs leading-5 text-[#C92A2E]">讀取失敗：{eventsApi.error}（若資料表尚未建立，請先套用 0143 遷移。）</p>
        ) : (
          <div className="space-y-2">
            {eventsApi.data?.events.map((event) => (
              <div key={event.id} className={`rounded-xl border p-3 ${selectedId === event.id ? "border-[#B45309]/60 bg-[#B45309]/5" : "border-[var(--line)]"}`}>
                <div className="flex flex-wrap items-center justify-between gap-2">
                  <button type="button" className="min-w-0 flex-1 text-left" onClick={() => setSelectedId(selectedId === event.id ? null : event.id)}>
                    <span className="text-sm font-bold">{event.title}</span>
                    <span className="ml-2 rounded-full bg-[#f1f5f9] px-2 py-0.5 text-[11px]">{STATUS_LABELS[event.status]}</span>
                    <span className="mt-0.5 block text-[11px] text-muted">
                      {event.startDate} ～ {event.endDate} · 每天 {event.dailyOpenTime} · 每人 {event.maxDrawsPerUser} 次 · 已抽 {event.draws} 次
                    </span>
                  </button>
                  <span className="flex flex-wrap gap-1.5">
                    <Button size="sm" variant="ghost" onClick={() => { setEditingId(event.id); setForm({ title: event.title, announcementTitle: event.announcementTitle, announcementBody: event.announcementBody, startDate: event.startDate, endDate: event.endDate, dailyOpenTime: event.dailyOpenTime, maxDrawsPerUser: event.maxDrawsPerUser, prizes: event.prizes.map(normalizeGiftPrize) }); setShowPreview(false); }}>編輯</Button>
                    {event.status === "draft" && <Button size="sm" onClick={() => void setStatus(event, "scheduled")}>發布公告</Button>}
                    {event.status === "scheduled" && <Button size="sm" onClick={() => void setStatus(event, "live")}>立即上線</Button>}
                    {(event.status === "scheduled" || event.status === "live") && <Button size="sm" variant="ghost" onClick={() => void setStatus(event, "ended")}>結束活動</Button>}
                    {event.status === "ended" && <Button size="sm" variant="ghost" onClick={() => void setStatus(event, "scheduled")}>重新開放</Button>}
                  </span>
                </div>
              </div>
            ))}
            {!eventsApi.data?.events.length && !eventsApi.loading && <EmptyState icon="🎁" title="還沒有禮物活動" />}
          </div>
        )}
      </Card>

      {form && (
        <Card title={editingId ? "編輯活動" : "新增活動"} subtitle="發布後公告會同步到全站（我的頁面禮物盒 + 站內公告）。">
          <div className="space-y-3">
            <div className="grid gap-2 sm:grid-cols-2">
              <Field label="活動標題"><Input value={form.title} onChange={(e) => setForm({ ...form, title: e.target.value })} placeholder="例如：聖誕禮物週" /></Field>
              <Field label="每日開放時間"><Input value={form.dailyOpenTime} onChange={(e) => setForm({ ...form, dailyOpenTime: e.target.value })} placeholder="20:00" /></Field>
              <Field label="開始日期"><Input type="date" value={form.startDate} onChange={(e) => setForm({ ...form, startDate: e.target.value })} /></Field>
              <Field label="結束日期"><Input type="date" value={form.endDate} onChange={(e) => setForm({ ...form, endDate: e.target.value })} /></Field>
              <Field label="每人可抽次數"><Input type="number" min={1} max={10} value={String(form.maxDrawsPerUser)} onChange={(e) => setForm({ ...form, maxDrawsPerUser: Math.max(1, Math.min(10, Number(e.target.value) || 1)) })} /></Field>
            </div>
            <Field label="公告標題（給使用者看的預告）"><Input value={form.announcementTitle} onChange={(e) => setForm({ ...form, announcementTitle: e.target.value })} placeholder="例如：🎁 聖誕禮物週來了！大獎是永久 Nova Pro" /></Field>
            <Field label="公告內容">
              <Textarea value={form.announcementBody} onChange={(e) => setForm({ ...form, announcementBody: e.target.value })} placeholder="寫給使用者的預告：活動時間、每天 20:00 開放、大獎是什麼……" rows={3} />
            </Field>
            <div>
              <p className="mb-2 text-xs font-bold">這個活動的獎品表</p>
              <PrizeTableEditor prizes={form.prizes} onChange={(prizes) => setForm({ ...form, prizes })} />
            </div>
            <div className="flex flex-wrap gap-2">
              <Button loading={busy} disabled={!formValid || busy} onClick={() => void saveEvent()}>{editingId ? "儲存修改" : "建立活動（草稿）"}</Button>
              <Button variant="ghost" onClick={() => setShowPreview((v) => !v)}>{showPreview ? "關閉預覽" : "預覽使用者看到的樣子"}</Button>
              <Button variant="ghost" onClick={() => { setForm(null); setEditingId(null); setShowPreview(false); }}>取消</Button>
            </div>
            {showPreview && previewEvent && (
              <div className="rounded-xl border border-[#B45309]/50 p-3">
                <p className="mb-2 text-xs font-bold text-[#92400e]">預覽（使用者在我的頁面禮物盒看到的樣子，預覽不會真的抽獎）</p>
                <GiftEventCard event={previewEvent} upcoming={null} canOpen={false} myClaim={null} onOpened={() => undefined} preview />
              </div>
            )}
          </div>
        </Card>
      )}

      {selected && (
        <Card title={`📊 抽獎分析 — ${selected.title}`} subtitle="這個活動的抽獎統計。">
          {analytics.error ? (
            <p className="text-xs text-[#C92A2E]">讀取失敗：{analytics.error}</p>
          ) : !analytics.data ? (
            <p className="text-xs text-muted">載入中…</p>
          ) : (
            <div className="space-y-3">
              <div className="grid grid-cols-3 gap-2 text-center">
                <div className="rounded-xl border border-[var(--line)] p-3"><p className="text-lg font-black tabular-nums">{analytics.data.totalDraws}</p><p className="text-[11px] text-muted">總抽獎次數</p></div>
                <div className="rounded-xl border border-[var(--line)] p-3"><p className="text-lg font-black tabular-nums">{analytics.data.uniqueDrawers}</p><p className="text-[11px] text-muted">參與人數</p></div>
                <div className="rounded-xl border border-[var(--line)] p-3"><p className="text-lg font-black tabular-nums">{analytics.data.totalDraws > 0 ? Math.round((analytics.data.totalDraws / Math.max(1, analytics.data.uniqueDrawers)) * 10) / 10 : 0}</p><p className="text-[11px] text-muted">人均抽獎次數</p></div>
              </div>
              <div>
                <p className="mb-1 text-xs font-bold">每日抽獎</p>
                {analytics.data.perDay.length === 0 ? <p className="text-xs text-muted">還沒有人抽獎。</p> : analytics.data.perDay.map((row) => (
                  <div key={row.date} className="flex items-center gap-2 py-1 text-xs">
                    <span className="w-24 shrink-0 tabular-nums text-muted">{row.date}</span>
                    <span className="h-3 rounded-full bg-[#1cb0f6]" style={{ width: `${Math.max(4, (row.count / analyticsMaxPerDay) * 100)}%` }} />
                    <span className="tabular-nums">{row.count}</span>
                  </div>
                ))}
              </div>
              <div>
                <p className="mb-1 text-xs font-bold">獎品分佈（實際開出）</p>
                {analytics.data.distribution.length === 0 ? <p className="text-xs text-muted">還沒有人抽獎。</p> : analytics.data.distribution.map((row) => (
                  <div key={row.prizeId} className="flex items-center gap-2 py-1 text-xs">
                    <span className="min-w-0 flex-1 truncate">{row.prizeLabel}</span>
                    <span className="h-3 rounded-full bg-[#B45309]" style={{ width: `${Math.max(4, row.percent)}%` }} />
                    <span className="shrink-0 tabular-nums">{row.count} 次 · {row.percent}%</span>
                  </div>
                ))}
              </div>
            </div>
          )}
        </Card>
      )}

      <Card title={selected ? `中獎紀錄 — ${selected.title}` : "中獎紀錄（全部活動，最近 100 筆）"} subtitle={selected ? "這個活動大家抽到了什麼。" : "所有使用者開禮物盒的中獎紀錄。點上面活動可以只看該活動。"}>
        {eventWinners.error || allWinners.error ? (
          <p className="text-xs leading-5 text-[#C92A2E]">讀取失敗（若資料表尚未建立，請先套用 0143 遷移。）</p>
        ) : (
          <div className="max-h-96 space-y-1 overflow-y-auto scroll-thin">
            {winners.map((row) => (
              <div key={row.id} className="flex items-center justify-between gap-2 border-b border-[var(--line)] py-1.5 text-xs">
                <span className="min-w-0 flex-1 truncate">{row.displayName ?? "（已刪除帳號）"}{row.novaId ? ` · ${row.novaId}` : ""}</span>
                <span className="shrink-0 truncate">{row.prizeLabel}</span>
                <span className="shrink-0 truncate text-muted">{row.eventTitle ?? "舊每日禮物盒"}</span>
                <span className="shrink-0 tabular-nums text-muted">{row.claimDate}</span>
              </div>
            ))}
            {!winners.length && <EmptyState icon="🎁" title="還沒有中獎紀錄" />}
          </div>
        )}
      </Card>

      <Card title="預設獎品表" subtitle="新增活動時會用這張表來預填；改這裡不會影響已經建立的活動。機率合計必須是 100%。">
        <PrizeTableEditor prizes={prizes} onChange={setEditedPrizes} />
        <div className="mt-3 flex flex-wrap items-center gap-3">
          <Button loading={busy} disabled={parseGiftPrizes({ prizes }) === null || busy} onClick={() => void saveDefaultPrizes()}>儲存預設獎品表</Button>
        </div>
      </Card>
    </div>
  );
}
