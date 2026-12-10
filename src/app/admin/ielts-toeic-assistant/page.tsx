"use client";

import { useState } from "react";
import { Button, Card, EmptyState, ErrorState, Field, Input, Select, Skeleton, useToast } from "@/components/ui";
import { apiPut, errorMessage, useApi } from "@/lib/api";
import {
  DEFAULT_ZONE_ASSISTANT_SETTINGS,
  ZONE_ASSISTANT_NAMES,
  ZONE_ASSISTANT_SETTING_KEYS,
  type ZoneAssistantLanguage,
  type ZoneAssistantSettings,
  type ZoneAssistantStrictness,
  type ZoneAssistantTone,
  type ZoneAssistantZone,
} from "@/lib/zone-assistant";

type SettingsResponse = { settings: Array<{ key: string; value: Record<string, unknown> }> };

const ZONES: Array<{ zone: ZoneAssistantZone; title: string; hint: string }> = [
  { zone: "ielts", title: ZONE_ASSISTANT_NAMES.ielts, hint: "Ivy・雅思學術組：Band 評分標準、聽力 Part 1–4、寫作與口說策略。" },
  { zone: "toeic", title: ZONE_ASSISTANT_NAMES.toeic, hint: "Victor・多益聽力與閱讀：Part 1–4 策略、商務詞彙、分數估算（僅供參考）。" },
];

function readSettings(data: SettingsResponse | null, zone: ZoneAssistantZone): ZoneAssistantSettings {
  const raw = (data?.settings.find((s) => s.key === ZONE_ASSISTANT_SETTING_KEYS[zone])?.value ?? {}) as Partial<ZoneAssistantSettings>;
  return { ...DEFAULT_ZONE_ASSISTANT_SETTINGS, ...raw };
}

function ZoneSettingsForm({ zone, title, hint, initial, onSaved }: { zone: ZoneAssistantZone; title: string; hint: string; initial: ZoneAssistantSettings; onSaved: () => Promise<void> }) {
  const toast = useToast();
  const [form, setForm] = useState<ZoneAssistantSettings>(initial);
  const [saving, setSaving] = useState(false);

  async function save() {
    setSaving(true);
    try {
      await apiPut(`/admin/settings/${ZONE_ASSISTANT_SETTING_KEYS[zone]}`, { value: form });
      toast.push("success", `${title}設定已更新`);
      await onSaved();
    } catch (err) {
      toast.push("error", errorMessage(err));
    } finally {
      setSaving(false);
    }
  }

  return (
    <Card title={title} subtitle={hint}>
      <div className="grid gap-4 sm:grid-cols-2">
        <Field label="語氣">
          <Select value={form.tone} onChange={(event) => setForm({ ...form, tone: event.target.value as ZoneAssistantTone })}>
            <option value="professional">專業（直接、不廢話）</option>
            <option value="encouraging">鼓勵（先肯定再糾正）</option>
            <option value="strict">嚴格（直接點出錯誤）</option>
          </Select>
        </Field>
        <Field label="講解語言">
          <Select value={form.language} onChange={(event) => setForm({ ...form, language: event.target.value as ZoneAssistantLanguage })}>
            <option value="zh-TW">繁體中文（預設）</option>
            <option value="en">全英文</option>
            <option value="bilingual">中英對照</option>
          </Select>
        </Field>
        <Field label="嚴格程度">
          <Select value={form.strictness} onChange={(event) => setForm({ ...form, strictness: event.target.value as ZoneAssistantStrictness })}>
            <option value="standard">標準</option>
            <option value="strict">嚴格（錯誤零容忍）</option>
            <option value="lenient">寬鬆</option>
          </Select>
        </Field>
        <Field label="引用依據">
          <label className="flex h-10 items-center gap-2 rounded-xl border border-[var(--line)] px-3 text-sm">
            <input
              type="checkbox"
              checked={form.showEvidence}
              onChange={(event) => setForm({ ...form, showEvidence: event.target.checked })}
              className="accent-[#8b5cf6]"
            />
            回覆結尾附上「引用依據」段落
          </label>
        </Field>
        <Field label="語音偏好（名稱片段，可空）" hint="瀏覽器朗讀時優先用的語音，例如 Google UK English Female；留空＝自動挑最自然的。找不到時會自動改用其他語音，不會報錯。">
          <Input value={form.voiceName ?? ""} onChange={(event) => setForm({ ...form, voiceName: event.target.value })} placeholder="留空＝自動" />
        </Field>
        <Field label="語音偏好語言">
          <Select value={form.voiceLang ?? "auto"} onChange={(event) => setForm({ ...form, voiceLang: event.target.value as ZoneAssistantSettings["voiceLang"] })}>
            <option value="auto">自動（Ivy 英式、Victor 美式）</option>
            <option value="en-GB">英式英文（en-GB）</option>
            <option value="en-US">美式英文（en-US）</option>
          </Select>
        </Field>
      </div>
      <p className="mt-3 text-xs text-[var(--muted)]">
        無論怎麼設定，助理都必須引用題目或聽力稿原文作證據；不知道的答案一律說「我不知道」，不會編造。TOEIC 分數永遠只給估計，並標示非官方成績。
      </p>
      <Button className="mt-4" onClick={save} loading={saving}>
        儲存{title}設定
      </Button>
    </Card>
  );
}

export default function AdminIeltsToeicAssistantPage() {
  const settings = useApi<SettingsResponse>("/admin/settings");

  if (settings.loading) return <Skeleton lines={8} />;
  if (settings.error) return <ErrorState message={settings.error} onRetry={() => void settings.reload()} />;
  if (!settings.data) return <EmptyState title="讀取不到設定" hint="請重新整理頁面再試一次。" />;

  return (
    <div className="space-y-4">
      <p className="text-sm text-[var(--muted)]">
        IELTS 與 TOEIC 專區助理的設定各自獨立，改完立即生效（新對話開始套用）。助理是獨立於 Novi 的考試教練，更專業、更嚴格。
      </p>
      {ZONES.map(({ zone, title, hint }) => {
        const initial = readSettings(settings.data, zone);
        return (
          <ZoneSettingsForm
            // Remount (resetting the form) only when the stored settings actually change.
            key={`${zone}-${JSON.stringify(initial)}`}
            zone={zone}
            title={title}
            hint={hint}
            initial={initial}
            onSaved={() => settings.reload()}
          />
        );
      })}
    </div>
  );
}
