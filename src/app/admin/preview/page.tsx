"use client";

import { useMemo, useState } from "react";
import { Badge, Button, Card, Field, Input, Select, useToast } from "@/components/ui";
import { PREVIEW_PRESET_GROUPS, buildPreviewSrc } from "@/lib/preview-presets";
import { resolveReportPageUrl } from "@/lib/report";
import { FESTIVAL_KEYS, FESTIVAL_LABELS, type FestivalKey } from "@/server/festival";

type PreviewWidth = "desktop" | "mobile" | "full";

const WIDTHS: Array<{ key: PreviewWidth; label: string; px: string }> = [
  { key: "desktop", label: "桌機 1280", px: "1280px" },
  { key: "mobile", label: "手機 390", px: "390px" },
  { key: "full", label: "全寬", px: "100%" },
];

const FESTIVAL_OPTIONS = [
  { key: "", label: "目前上線的主題（預設）" },
  ...FESTIVAL_KEYS.filter((key) => key !== "default").map((key) => ({ key, label: FESTIVAL_LABELS[key] })),
];

export default function AdminPreviewPage() {
  const toast = useToast();
  const [selectedPath, setSelectedPath] = useState("/");
  const [selectedLabel, setSelectedLabel] = useState("首頁");
  const [festival, setFestival] = useState("");
  const [width, setWidth] = useState<PreviewWidth>("desktop");
  const [customUrl, setCustomUrl] = useState("");
  const [reloadKey, setReloadKey] = useState(0);

  const src = useMemo(() => buildPreviewSrc(selectedPath, festival || null), [selectedPath, festival]);
  const activeWidth = WIDTHS.find((w) => w.key === width) ?? WIDTHS[0];
  const activeFestival = festival ? FESTIVAL_LABELS[festival as FestivalKey] : null;

  const goTo = (path: string, label: string) => {
    setSelectedPath(path);
    setSelectedLabel(label);
    setCustomUrl("");
  };

  const goCustom = () => {
    const resolved = resolveReportPageUrl(customUrl || null);
    if (!resolved) {
      toast.push("error", "請輸入站內路徑（例如 /dashboard），不要輸入完整網址。");
      return;
    }
    setSelectedPath(resolved);
    setSelectedLabel(resolved);
  };

  return (
    <div className="space-y-4">
      <Card
        title="預覽中心"
        subtitle="不用切換頁面，直接在後台看使用者實際看到的畫面。預覽和登入共用同一個帳號，所以登入後頁面會以管理員身分呈現。"
      >
        <div className="flex flex-wrap items-end gap-3">
          <Field label="節慶主題預覽" hint="只影響這個預覽畫面，不會改到上線的主題，也不會影響其他訪客。">
            <Select value={festival} onChange={(event) => setFestival(event.target.value)} aria-label="節慶主題預覽">
              {FESTIVAL_OPTIONS.map((option) => (
                <option key={option.key} value={option.key}>{option.label}</option>
              ))}
            </Select>
          </Field>
          <Field label="預覽寬度">
            <div className="flex gap-2">
              {WIDTHS.map((w) => (
                <Button key={w.key} size="sm" variant={width === w.key ? "primary" : "ghost"} onClick={() => setWidth(w.key)}>
                  {w.label}
                </Button>
              ))}
            </div>
          </Field>
          <Button size="sm" variant="ghost" onClick={() => setReloadKey((k) => k + 1)}>重新載入</Button>
          <a href={src} target="_blank" rel="noreferrer" className="pb-2.5 text-sm font-bold text-[#7dd3fc] underline">在新分頁開啟 →</a>
        </div>
        <div className="mt-3 flex gap-2">
          <Input
            value={customUrl}
            onChange={(event) => setCustomUrl(event.target.value)}
            onKeyDown={(event) => { if (event.key === "Enter") goCustom(); }}
            placeholder="輸入站內路徑，例如 /dashboard 或 /announcements"
            aria-label="自訂預覽網址"
          />
          <Button onClick={goCustom}>前往</Button>
        </div>
      </Card>

      <div className="grid items-start gap-4 lg:grid-cols-[280px_1fr]">
        <Card title="預覽清單" subtitle="點一下就換頁">
          <div className="space-y-4">
            {PREVIEW_PRESET_GROUPS.map((group) => (
              <div key={group.label}>
                <p className="text-xs font-black uppercase tracking-wider text-muted">{group.label}</p>
                <p className="mt-0.5 text-[11px] text-muted">{group.description}</p>
                <div className="mt-2 space-y-1.5">
                  {group.items.map((item) => {
                    const active = item.path === selectedPath;
                    return (
                      <button
                        key={item.path}
                        type="button"
                        onClick={() => goTo(item.path, item.label)}
                        className={`focus-ring block w-full rounded-xl border px-3 py-2 text-left text-sm transition ${active ? "border-cyan-300/50 bg-cyan-300/10 font-bold" : "border-[var(--line)] bg-white/[0.02] hover:bg-white/5"}`}
                        aria-current={active ? "true" : undefined}
                      >
                        {item.label}
                        {item.note ? <span className="mt-0.5 block text-[11px] font-normal leading-4 text-muted">{item.note}</span> : null}
                      </button>
                    );
                  })}
                </div>
              </div>
            ))}
          </div>
        </Card>

        <Card
          title={<span className="flex flex-wrap items-center gap-2">預覽：{selectedLabel} {activeFestival ? <Badge tone="cyan">{activeFestival}預覽</Badge> : null}</span>}
          subtitle={src}
        >
          <div className="mx-auto w-full overflow-hidden rounded-2xl border border-[var(--line)] bg-[#060915]" style={{ maxWidth: activeWidth.px }}>
            <iframe key={`${src}-${reloadKey}`} src={src} title={`預覽：${selectedLabel}`} className="block h-[720px] w-full border-0" />
          </div>
          <p className="mt-3 text-xs leading-5 text-muted">在預覽內點連結換頁後，主題預覽會回到目前上線的設定；要再看主題預覽，請重新選一次主題。匯出、下載這類動作會在預覽外開啟。</p>
        </Card>
      </div>

      <Card title="無法預覽的東西" subtitle="這些不是預覽中心的問題，是頁面本身的性質">
        <ul className="list-disc space-y-1 pl-5 text-sm leading-6 text-muted">
          <li>動態內容頁（公告內容、課程章節、段考專區等）需要真實的 id：先預覽清單頁，在預覽內點連結進去，或在上方輸入完整路徑。</li>
          <li>短網址（/s/…）本身沒有畫面，只會轉址。</li>
          <li>即時 PK 需要兩位玩家同時在場，無法用一個畫面預覽對戰過程。</li>
          <li>登入頁在已登入時可能會直接轉向（依頁面本身的行為）。</li>
        </ul>
      </Card>
    </div>
  );
}
