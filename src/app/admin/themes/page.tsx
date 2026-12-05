"use client";

import { useEffect, useMemo, useState } from "react";
import { Badge, Button, Card, EmptyState, Field, Input, Select, Skeleton, useToast } from "@/components/ui";
import { apiPut, errorMessage, useApi } from "@/lib/api";
import {
  DEFAULT_FESTIVAL_THEMES,
  FESTIVAL_KEYS,
  FESTIVAL_LABELS,
  FESTIVAL_META,
  SCHEDULABLE_FESTIVAL_KEYS,
  findOverlappingSchedules,
  parseFestivalMode,
  parseFestivalSchedules,
  type FestivalKey,
  type FestivalMode,
  type FestivalSchedule,
  type FestivalThemeSettings,
  type SchedulableFestivalKey,
} from "@/server/festival";

type SettingsRow = { key: string; value: Record<string, unknown> };

type ActiveThemeResponse = {
  theme: Record<string, unknown>;
  resolvedFestival: FestivalKey;
  mode: "auto" | "manual";
  source: "manual" | "schedule" | "default";
  scheduleId: string | null;
  schedule: FestivalSchedule | null;
};

function newScheduleId(): string {
  return globalThis.crypto?.randomUUID?.() ?? `sched-${Date.now()}-${Math.random().toString(36).slice(2, 8)}`;
}

function Swatches({ primary, accent, red }: { primary: string; accent: string; red: string }) {
  return (
    <span className="flex items-center gap-1" aria-label={`主色 ${primary}、輔色 ${accent}、紅色 ${red}`}>
      {[primary, accent, red].map((color) => (
        <span key={color} className="inline-block size-4 rounded-full border border-white/20" style={{ backgroundColor: color }} />
      ))}
    </span>
  );
}

function asColor(value: unknown, fallback: string): string {
  return typeof value === "string" && /^#[0-9a-fA-F]{6}$/.test(value) ? value : fallback;
}

export default function AdminThemesPage() {
  const toast = useToast();
  const settings = useApi<{ settings: SettingsRow[] }>("/admin/settings");
  const active = useApi<ActiveThemeResponse>("/theme/active");

  const [modeForm, setModeForm] = useState<FestivalMode>({ mode: "manual", manualFestival: "christmas" });
  const [schedules, setSchedules] = useState<FestivalSchedule[]>([]);
  const [editingFestival, setEditingFestival] = useState<SchedulableFestivalKey | null>(null);
  const [themeForm, setThemeForm] = useState<FestivalThemeSettings>(DEFAULT_FESTIVAL_THEMES.christmas);
  const [draft, setDraft] = useState<{ id: string | null; festival: SchedulableFestivalKey; start: string; end: string; enabled: boolean } | null>(null);
  const [busy, setBusy] = useState<string | null>(null);

  const settingValue = (key: string): Record<string, unknown> | undefined =>
    settings.data?.settings.find((setting) => setting.key === key)?.value;

  const themeSettingsOf = (festival: SchedulableFestivalKey): FestivalThemeSettings => {
    const saved = settingValue(`${festival}_theme`);
    return { ...DEFAULT_FESTIVAL_THEMES[festival], ...(saved ?? {}) } as FestivalThemeSettings;
  };

  useEffect(() => {
    if (!settings.data) return undefined;
    const timer = window.setTimeout(() => {
      const parsedMode = parseFestivalMode(settingValue("festival_mode"));
      if (parsedMode) {
        setModeForm(parsedMode);
      } else {
        const legacy = settingValue("active_festival");
        const legacyFestival = typeof legacy?.festival === "string" ? legacy.festival : undefined;
        if (legacyFestival === "christmas" || legacyFestival === "lunar-new-year" || legacyFestival === "double-11" || legacyFestival === "black-friday" || legacyFestival === "halloween") {
          setModeForm({ mode: "manual", manualFestival: legacy?.enabled === false ? "default" : (legacyFestival as FestivalKey) });
        } else if (legacy?.enabled === false) {
          setModeForm({ mode: "manual", manualFestival: "default" });
        } else {
          setModeForm({ mode: "auto", manualFestival: "christmas" });
        }
      }
      setSchedules(parseFestivalSchedules(settingValue("festival_schedules")));
    }, 0);
    return () => window.clearTimeout(timer);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [settings.data]);

  useEffect(() => {
    if (!editingFestival || !settings.data) return undefined;
    const timer = window.setTimeout(() => setThemeForm(themeSettingsOf(editingFestival)), 0);
    return () => window.clearTimeout(timer);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [editingFestival, settings.data]);

  async function refreshAll() {
    await settings.reload();
    await active.reload();
    window.dispatchEvent(new Event("studynova:theme-refresh"));
  }

  async function saveMode(next: FestivalMode) {
    setBusy("mode");
    try {
      await apiPut("/admin/settings/festival_mode", { value: { mode: next.mode, manualFestival: next.manualFestival } });
      if (next.mode === "manual") {
        // Keep the legacy key in sync so older reads still agree.
        await apiPut("/admin/settings/active_festival", {
          value: {
            festival: next.manualFestival === "default" ? "christmas" : next.manualFestival,
            enabled: next.manualFestival !== "default",
          },
        });
      }
      setModeForm(next);
      await refreshAll();
      toast.push("success", next.mode === "manual" ? `已手動切換為「${FESTIVAL_LABELS[next.manualFestival]}」，排程暫不生效` : "已改為自動模式，將依排程與台灣日期切換");
    } catch (err) {
      toast.push("error", errorMessage(err));
    } finally {
      setBusy(null);
    }
  }

  async function saveTheme() {
    if (!editingFestival) return;
    setBusy("theme");
    try {
      await apiPut(`/admin/settings/${editingFestival}_theme`, { value: { ...themeForm, festival: editingFestival } });
      await refreshAll();
      toast.push("success", `「${FESTIVAL_LABELS[editingFestival]}」主題設定已儲存，全站立即套用`);
    } catch (err) {
      toast.push("error", errorMessage(err));
    } finally {
      setBusy(null);
    }
  }

  const draftOverlaps = useMemo(() => {
    if (!draft || !draft.start || !draft.end) return [];
    return findOverlappingSchedules(schedules, { start: draft.start, end: draft.end }, draft.id ?? undefined);
  }, [draft, schedules]);

  async function saveSchedule() {
    if (!draft) return;
    if (!draft.start || !draft.end) {
      toast.push("error", "請填寫開始與結束日期");
      return;
    }
    if (draft.end < draft.start) {
      toast.push("error", "結束日期不能早於開始日期");
      return;
    }
    const next: FestivalSchedule[] = draft.id
      ? schedules.map((row) => (row.id === draft.id ? { id: row.id, festival: draft.festival, start: draft.start, end: draft.end, enabled: draft.enabled } : row))
      : [...schedules, { id: newScheduleId(), festival: draft.festival, start: draft.start, end: draft.end, enabled: draft.enabled }];
    setBusy("schedule");
    try {
      await apiPut("/admin/settings/festival_schedules", { value: { schedules: next } });
      setSchedules(next);
      setDraft(null);
      await refreshAll();
      toast.push("success", "排程已儲存；自動模式下會依台灣日期自動切換");
    } catch (err) {
      toast.push("error", errorMessage(err));
    } finally {
      setBusy(null);
    }
  }

  async function deleteSchedule(id: string) {
    if (!window.confirm("確定刪除這筆排程？")) return;
    const next = schedules.filter((row) => row.id !== id);
    setBusy("schedule");
    try {
      await apiPut("/admin/settings/festival_schedules", { value: { schedules: next } });
      setSchedules(next);
      await refreshAll();
      toast.push("success", "排程已刪除");
    } catch (err) {
      toast.push("error", errorMessage(err));
    } finally {
      setBusy(null);
    }
  }

  const resolved = active.data;
  const resolvedMeta = resolved ? FESTIVAL_META[resolved.resolvedFestival] : null;
  const sourceLabel = resolved
    ? resolved.source === "manual"
      ? "手動指定"
      : resolved.source === "schedule"
        ? "排程自動切換"
        : "預設主題"
    : "";

  return (
    <div className="space-y-4">
      <div>
        <h1 className="text-lg font-black">✦ 節慶主題專區</h1>
        <p className="mt-1 text-xs leading-5 text-muted">
          節慶主題、切換模式與排程都在這裡管理。自動模式依台灣日期每天判斷，不需要手動開關；手動指定優先於排程。儲存後全站立即套用，操作會寫入 Audit Log。
        </p>
      </div>

      <Card title="目前生效的主題" subtitle="全站現在看到的主題，以及它是怎麼被決定的。">
        {active.loading || !resolved ? (
          <Skeleton lines={3} />
        ) : (
          <div className="space-y-3">
            <div className="flex flex-wrap items-center gap-3">
              <span className="text-base font-black">{FESTIVAL_LABELS[resolved.resolvedFestival]}</span>
              <Badge tone={resolved.source === "schedule" ? "green" : resolved.source === "manual" ? "gold" : "muted"}>{sourceLabel}</Badge>
              <Badge tone={resolved.theme.enabled !== false && resolved.resolvedFestival !== "default" ? "cyan" : "muted"}>
                {resolved.resolvedFestival === "default" ? "未套用節慶" : "套用中"}
              </Badge>
              <Swatches
                primary={asColor(resolved.theme.primary, resolvedMeta?.primary ?? "#37d3ff")}
                accent={asColor(resolved.theme.accent, resolvedMeta?.accent ?? "#ffc857")}
                red={asColor(resolved.theme.red, resolvedMeta?.red ?? "#e0526e")}
              />
            </div>
            {resolved.source === "schedule" && resolved.schedule && (
              <p className="text-xs text-muted">
                排程「{FESTIVAL_LABELS[resolved.schedule.festival]}」：{resolved.schedule.start} ～ {resolved.schedule.end}（台灣日期，含首尾兩天）
              </p>
            )}
            {resolved.resolvedFestival !== "default" && typeof resolved.theme.title === "string" && resolved.theme.title ? (
              <p className="text-xs leading-5 text-muted">
                橫幅標題：<span className="font-semibold text-white/85">{resolved.theme.title}</span>
                {typeof resolved.theme.subtitle === "string" && resolved.theme.subtitle ? `　${resolved.theme.subtitle}` : ""}
              </p>
            ) : (
              <p className="text-xs text-muted">預設主題不顯示節慶橫幅。</p>
            )}
            <p className="text-xs text-muted">模式：{resolved.mode === "auto" ? "自動（依排程）" : "手動指定"}</p>
          </div>
        )}
      </Card>

      <Card title="切換模式" subtitle="手動指定會立刻生效，且優先於所有排程；切回自動才會再依排程切換。">
        <div className="space-y-3">
          <div className="flex flex-wrap gap-2">
            <Button variant={modeForm.mode === "auto" ? undefined : "ghost"} onClick={() => setModeForm({ ...modeForm, mode: "auto" })}>
              自動（依排程）
            </Button>
            <Button variant={modeForm.mode === "manual" ? undefined : "ghost"} onClick={() => setModeForm({ ...modeForm, mode: "manual" })}>
              手動指定
            </Button>
          </div>
          {modeForm.mode === "manual" && (
            <Field label="手動套用的主題">
              <Select value={modeForm.manualFestival} onChange={(e) => setModeForm({ ...modeForm, manualFestival: e.target.value as FestivalKey })}>
                {FESTIVAL_KEYS.map((key) => (
                  <option key={key} value={key}>{FESTIVAL_LABELS[key]}</option>
                ))}
              </Select>
            </Field>
          )}
          <div>
            <Button disabled={busy === "mode"} onClick={() => void saveMode(modeForm)}>
              {busy === "mode" ? "儲存中…" : "儲存模式"}
            </Button>
          </div>
        </div>
      </Card>

      <Card title="主題一覽" subtitle="點「編輯設定」調整該主題的顏色、強度與橫幅文案；「立即套用」會直接改為手動指定。">
        <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
          {FESTIVAL_KEYS.map((key) => {
            const isDefault = key === "default";
            const theme = isDefault ? null : themeSettingsOf(key as SchedulableFestivalKey);
            const meta = FESTIVAL_META[key];
            const isActive = resolved?.resolvedFestival === key;
            return (
              <div key={key} className={`rounded-2xl border p-3 ${isActive ? "border-cyan-300/50 bg-cyan-300/5" : "border-[var(--line)]"}`}>
                <div className="flex items-center justify-between gap-2">
                  <span className="text-sm font-bold">{FESTIVAL_LABELS[key]}</span>
                  {isActive && <Badge tone="cyan">生效中</Badge>}
                </div>
                <div className="mt-2 flex items-center justify-between gap-2">
                  <Swatches primary={theme?.primary ?? meta.primary} accent={theme?.accent ?? meta.accent} red={theme?.red ?? meta.red} />
                  {!isDefault && <Badge tone={theme?.enabled === false ? "rose" : "green"}>{theme?.enabled === false ? "已停用" : "啟用"}</Badge>}
                </div>
                <p className="mt-2 truncate text-xs text-muted">{isDefault ? "使用網站原本配色，不顯示節慶橫幅。" : theme?.title || meta.title}</p>
                <div className="mt-3 flex gap-2">
                  {!isDefault && (
                    <Button size="sm" variant="ghost" onClick={() => setEditingFestival(key as SchedulableFestivalKey)}>
                      編輯設定
                    </Button>
                  )}
                  <Button
                    size="sm"
                    variant="ghost"
                    disabled={busy === "mode"}
                    onClick={() => void saveMode({ mode: "manual", manualFestival: key })}
                  >
                    立即套用
                  </Button>
                </div>
              </div>
            );
          })}
        </div>
      </Card>

      {editingFestival && (
        <Card title={`編輯主題：${FESTIVAL_LABELS[editingFestival]}`} subtitle="儲存後全站立即套用；橫幅會顯示這裡的標題與副標題。">
          <div className="space-y-4">
            <div className="grid gap-3 sm:grid-cols-2">
              <label className="flex items-center justify-between rounded-xl border border-[var(--line)] px-3 py-2 text-sm">
                <span>啟用這個主題</span>
                <input type="checkbox" checked={themeForm.enabled} onChange={(e) => setThemeForm({ ...themeForm, enabled: e.target.checked })} className="accent-[#37d3ff]" />
              </label>
              <Field label="主題強度">
                <Select value={themeForm.intensity} onChange={(e) => setThemeForm({ ...themeForm, intensity: e.target.value as FestivalThemeSettings["intensity"] })}>
                  <option value="soft">柔和</option>
                  <option value="balanced">平衡</option>
                  <option value="festive">節慶</option>
                </Select>
              </Field>
            </div>
            <div className="grid gap-3 sm:grid-cols-2">
              <Field label="橫幅標題"><Input value={themeForm.title} onChange={(e) => setThemeForm({ ...themeForm, title: e.target.value })} /></Field>
              <Field label="橫幅副標題"><Input value={themeForm.subtitle} onChange={(e) => setThemeForm({ ...themeForm, subtitle: e.target.value })} /></Field>
            </div>
            <div className="flex flex-wrap items-end gap-3 rounded-xl border border-[var(--line)] px-3 py-2">
              <label className="flex items-center gap-2 text-xs"><span>主色</span><input type="color" value={themeForm.primary} onChange={(e) => setThemeForm({ ...themeForm, primary: e.target.value })} /></label>
              <label className="flex items-center gap-2 text-xs"><span>輔色</span><input type="color" value={themeForm.accent} onChange={(e) => setThemeForm({ ...themeForm, accent: e.target.value })} /></label>
              <label className="flex items-center gap-2 text-xs"><span>紅色</span><input type="color" value={themeForm.red} onChange={(e) => setThemeForm({ ...themeForm, red: e.target.value })} /></label>
            </div>
            {editingFestival === "christmas" && (
              <div className="space-y-3">
                <p className="text-xs font-bold text-white/80">聖誕專屬效果</p>
                <div className="grid gap-3 sm:grid-cols-2">
                  {([["snow", "雪花效果"], ["novi", "聖誕 NOVA 外觀"], ["particles", "NOVA 閃爍粒子"], ["decorations", "進階聖誕裝飾"], ["sound", "馴鹿鈴聲"], ["reindeer", "隨機馴鹿事件"]] as const).map(([key, label]) => (
                    <label key={key} className="flex items-center justify-between rounded-xl border border-[var(--line)] px-3 py-2 text-sm">
                      <span>{label}</span>
                      <input type="checkbox" checked={themeForm[key] === true} onChange={(e) => setThemeForm({ ...themeForm, [key]: e.target.checked })} className="accent-[#37d3ff]" />
                    </label>
                  ))}
                </div>
                <div className="grid gap-3 sm:grid-cols-2">
                  <Field label="馴鹿 Nova 獎勵"><Input type="number" min={1} max={100} value={themeForm.reindeerNova ?? 8} onChange={(e) => setThemeForm({ ...themeForm, reindeerNova: Number(e.target.value) })} /></Field>
                  <Field label="馴鹿 XP 獎勵"><Input type="number" min={1} max={200} value={themeForm.reindeerXp ?? 12} onChange={(e) => setThemeForm({ ...themeForm, reindeerXp: Number(e.target.value) })} /></Field>
                </div>
              </div>
            )}
            <div className="flex gap-2">
              <Button disabled={busy === "theme"} onClick={() => void saveTheme()}>{busy === "theme" ? "儲存中…" : "儲存並套用"}</Button>
              <Button variant="ghost" onClick={() => setEditingFestival(null)}>關閉編輯</Button>
            </div>
          </div>
        </Card>
      )}

      <Card title="排程表" subtitle="自動模式下，系統每天用台灣日期比對這張表；開始與結束當天都算在內。重疊時以開始日期最早的排程為準。">
        <div className="space-y-3">
          {settings.loading ? (
            <Skeleton lines={3} />
          ) : schedules.length === 0 ? (
            <EmptyState icon="✦" title="還沒有排程" hint="新增一筆排程，自動模式下到期就會自動切換主題；沒有任何排程時顯示預設主題。" />
          ) : (
            <div className="space-y-2">
              {schedules.map((row) => (
                <div key={row.id} className="glass-soft flex flex-wrap items-center justify-between gap-3 p-3 text-xs">
                  <div>
                    <p className="font-semibold">
                      {FESTIVAL_LABELS[row.festival]} <Badge tone={row.enabled ? "green" : "muted"}>{row.enabled ? "啟用" : "停用"}</Badge>
                    </p>
                    <p className="mt-1 text-muted">{row.start} ～ {row.end}（台灣日期）</p>
                  </div>
                  <div className="flex gap-2">
                    <Button size="sm" variant="ghost" onClick={() => setDraft({ id: row.id, festival: row.festival, start: row.start, end: row.end, enabled: row.enabled })}>
                      編輯
                    </Button>
                    <Button size="sm" variant="ghost" disabled={busy === "schedule"} onClick={() => void deleteSchedule(row.id)}>
                      刪除
                    </Button>
                  </div>
                </div>
              ))}
            </div>
          )}
          {draft ? (
            <div className="space-y-3 rounded-2xl border border-cyan-300/20 bg-cyan-300/5 p-3">
              <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
                <Field label="主題">
                  <Select value={draft.festival} onChange={(e) => setDraft({ ...draft, festival: e.target.value as SchedulableFestivalKey })}>
                    {SCHEDULABLE_FESTIVAL_KEYS.map((key) => (
                      <option key={key} value={key}>{FESTIVAL_LABELS[key]}</option>
                    ))}
                  </Select>
                </Field>
                <Field label="開始（台灣日期）"><Input type="date" value={draft.start} onChange={(e) => setDraft({ ...draft, start: e.target.value })} /></Field>
                <Field label="結束（台灣日期）"><Input type="date" value={draft.end} onChange={(e) => setDraft({ ...draft, end: e.target.value })} /></Field>
                <label className="flex items-center justify-between rounded-xl border border-[var(--line)] px-3 py-2 text-sm">
                  <span>啟用這筆排程</span>
                  <input type="checkbox" checked={draft.enabled} onChange={(e) => setDraft({ ...draft, enabled: e.target.checked })} className="accent-[#37d3ff]" />
                </label>
              </div>
              {draftOverlaps.length > 0 && (
                <p className="text-xs leading-5 text-amber-300">
                  提醒：這段期間與以下已啟用的排程重疊（{draftOverlaps.map((row) => `${FESTIVAL_LABELS[row.festival]} ${row.start}～${row.end}`).join("、")}），重疊時以開始日期最早的排程為準。
                </p>
              )}
              <div className="flex gap-2">
                <Button disabled={busy === "schedule"} onClick={() => void saveSchedule()}>{busy === "schedule" ? "儲存中…" : draft.id ? "儲存修改" : "新增排程"}</Button>
                <Button variant="ghost" onClick={() => setDraft(null)}>取消</Button>
              </div>
            </div>
          ) : (
            <Button
              variant="ghost"
              onClick={() => setDraft({ id: null, festival: "christmas", start: "", end: "", enabled: true })}
            >
              ＋ 新增排程
            </Button>
          )}
        </div>
      </Card>
    </div>
  );
}
