"use client";

/**
 * Admin: speaking ticket settings (口說票規則).
 * All numbers are admin-adjustable and stored in platformSettings under
 * speaking_ticket_settings. Defaults (confirmed by Wei 2026-12-07):
 * free daily 1, Pro daily 3, 7-day streak +2, invite +2, daily tasks +1,
 * max held 10, session 60 min, re-entry grace 10 min. Tickets are never
 * sold — there is no purchase path.
 */
import { useState } from "react";
import { Button, Card, ErrorState, Field, Input, Skeleton, useToast } from "@/components/ui";
import { apiPut, errorMessage, useApi } from "@/lib/api";
import { DEFAULT_SPEAKING_TICKET_SETTINGS, type SpeakingTicketSettings } from "@/lib/speaking";

type SettingsResponse = { settings: SpeakingTicketSettings };

const FIELDS: Array<{ key: keyof SpeakingTicketSettings; label: string; hint: string; min: number; max: number }> = [
  { key: "freeDailyGrant", label: "免費每日贈送（張／天）", hint: "免費用戶每天可領的口說票。", min: 0, max: 10 },
  { key: "proDailyGrant", label: "Pro 每日贈送（張／天）", hint: "Pro 用戶每天可領的口說票。", min: 0, max: 10 },
  { key: "dailyTasksBonus", label: "完成每日任務獎勵（張）", hint: "完成當天全部每日任務時加發的票。", min: 0, max: 10 },
  { key: "streak7Bonus", label: "連續 7 天獎勵（張）", hint: "每達成 7 天連續學習時加發的票。", min: 0, max: 20 },
  { key: "inviteBonus", label: "邀請好友獎勵（張／人）", hint: "每有一位受邀好友符合獎勵資格時加發的票。", min: 0, max: 20 },
  { key: "maxTicketsHeld", label: "持有上限（張）", hint: "超過上限的贈送不會存入，避免囤票。", min: 1, max: 100 },
  { key: "sessionMinutes", label: "每場練習長度（分鐘）", hint: "一張票可練多久；時間到自動結束並產生總結。", min: 15, max: 120 },
  { key: "graceMinutes", label: "斷線重進寬限（分鐘）", hint: "同一場練習斷線後幾分鐘內重進不重扣票。", min: 0, max: 60 },
];

export default function SpeakingTicketsAdminPage() {
  const toast = useToast();
  const data = useApi<SettingsResponse>("/speaking/admin/settings");
  const [form, setForm] = useState<SpeakingTicketSettings | null>(null);
  const [saving, setSaving] = useState(false);
  const current: SpeakingTicketSettings = form ?? data.data?.settings ?? DEFAULT_SPEAKING_TICKET_SETTINGS;

  function set(key: keyof SpeakingTicketSettings, value: string) {
    const n = Number(value);
    setForm({ ...current, [key]: Number.isFinite(n) ? Math.floor(n) : current[key] });
  }

  async function save() {
    setSaving(true);
    try {
      await apiPut("/speaking/admin/settings", current);
      toast.push("success", "口說票規則已更新");
      await data.reload();
      setForm(null);
    } catch (err) {
      toast.push("error", errorMessage(err));
    } finally {
      setSaving(false);
    }
  }

  return (
    <div className="space-y-4">
      <Card title="口說票規則" subtitle="一張票 = 一場 60 分鐘口說練習。票只能用賺的（每日贈送、每日任務、連續學習、邀請好友），沒有販售管道。">
        {data.loading && <Skeleton lines={4} />}
        {data.error && <ErrorState message={data.error} onRetry={data.reload} />}
        {!data.loading && !data.error && (
          <div className="space-y-4">
            {FIELDS.map((f) => (
              <Field key={f.key} label={f.label} hint={f.hint}>
                <Input type="number" min={f.min} max={f.max} value={String(current[f.key])} onChange={(e) => set(f.key, e.target.value)} />
              </Field>
            ))}
            <div className="flex gap-2">
              <Button onClick={save} disabled={saving}>{saving ? "儲存中…" : "儲存設定"}</Button>
              <Button
                variant="ghost"
                onClick={() => setForm({ ...DEFAULT_SPEAKING_TICKET_SETTINGS })}
              >
                恢復預設值
              </Button>
            </div>
            <p className="text-xs text-muted">
              預設值：免費每日 1 張、Pro 每日 3 張、每日任務 +1 張、連續 7 天 +2 張、邀請好友 +2 張、持有上限 10 張、每場 60 分鐘、重進寬限 10 分鐘。
              改動立即生效，正在進行中的場次不受影響。
            </p>
          </div>
        )}
      </Card>
    </div>
  );
}
