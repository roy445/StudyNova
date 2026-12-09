"use client";

/**
 * Admin: IELTS / TOEIC 專區總覽 (/admin/ielts-toeic).
 *
 * All numbers come from GET /admin/ielts-toeic/overview — real DB counts,
 * never invented. A section whose query fails shows its error and leaves
 * counts blank instead of guessing 0.
 *
 * - 單字集管理：發布 / 取消發布 calls the existing
 *   PATCH /admin/exam-vocabulary/:id { published }. The zone vocab UI
 *   (GET /exam-vocabulary/:id) only lists published sets, so this toggle
 *   is the browser-only fix for an empty zone vocab — no Neon SQL needed.
 * - 聽力圖片：TOEIC Part 1 六張照片 + 稽核確認需要圖片的聽力題目
 *   （audit map: src/lib/listening-question-images.ts）。路徑可編輯，
 *   存到 platformSettings（part1: `toeic_part1_images`，題目圖：
 *   `listening_question_images`，都只存覆寫值，未覆寫走預設檔名）。
 *   預覽用靜默 fallback：檔案缺失時隱藏圖片、只顯示提示文字，絕不
 *   顯示破圖 icon。
 * - 閱讀 / VOA：migration 旗標 — 閱讀 0 篇 = migration 0157 尚未執行，
 *   VOA 測驗 0 題 = migration 0158 尚未執行（admin-only 提示，不會出
 *   現在學生端；學生端只有誠實的空狀態）。
 */
import { useState } from "react";
import { Badge, Button, Card, EmptyState, ErrorState, Input, Skeleton, Stat, useToast } from "@/components/ui";
import { apiPatch, apiPut, errorMessage, useApi } from "@/lib/api";
import { DEFAULT_TOEIC_PART1_IMAGES } from "@/lib/toeic-part1-images";
import { defaultListeningQuestionImagePath } from "@/lib/listening-question-images";

type Overview = {
  listening: { byZonePart: Array<{ zone: string; part: string; sets: number | null; questions: number | null }>; error?: string };
  vocabulary: { sets: Array<{ id: string; title: string; examLabel: string; published: boolean; enabled: boolean; wordCount: number | null; missing: boolean }>; error?: string };
  reading: { byZone: Array<{ zone: string; passages: number | null; questions: number | null }>; migration0157Run: boolean | null; error?: string };
  voa: { stories: number | null; quizQuestions: number | null; migration0158Run: boolean | null; error?: string };
  speaking: { settings: { freeDailyGrant: number; proDailyGrant: number; maxTicketsHeld: number; sessionMinutes: number; graceMinutes: number } | null; error?: string };
  readingLists: { passages: Array<{ id: string; zone: string; category: string; title: string; questionCount: number | null }>; error?: string };
  voaLists: { stories: Array<{ id: string; title: string; quizQuestionCount: number | null }>; error?: string };
};

type Part1Response = {
  rows: Array<{ sortOrder: number; setId: string | null; title: string | null; imagePath: string; isDefault: boolean; missingSet: boolean }>;
};

type QuestionImagesResponse = {
  rows: Array<{
    key: string; setId: string; qIndex: number; label: string;
    zone: string | null; part: string | null; sortOrder: number | null;
    setTitle: string | null; question: string | null;
    imagePath: string; isDefault: boolean; missingInDb: boolean;
  }>;
};

const ZONE_LABEL: Record<string, string> = { ielts: "IELTS", toeic: "TOEIC" };

function zoneLabel(zone: string): string {
  return ZONE_LABEL[zone] ?? zone;
}

/** Silent-fallback preview: a missing file hides the image, never a broken icon. */
function ImagePreview({ src, alt }: { src: string; alt: string }) {
  const [failed, setFailed] = useState(false);
  if (!src) return <span className="text-xs text-muted">尚未設定圖片路徑</span>;
  if (failed) return <span className="text-xs text-muted">圖片不存在或尚未上傳（{src}）</span>;
  return (
    // eslint-disable-next-line @next/next/no-img-element
    <img
      src={src}
      alt={alt}
      className="h-16 w-28 shrink-0 rounded-lg border border-[var(--line)] object-cover"
      onError={() => setFailed(true)}
    />
  );
}

function Part1ImagesCard() {
  const toast = useToast();
  const data = useApi<Part1Response>("/admin/ielts-toeic/part1-images");
  const [paths, setPaths] = useState<Record<string, string> | null>(null);
  const [saving, setSaving] = useState(false);
  const rows = data.data?.rows ?? [];
  const current: Record<string, string> = paths ?? Object.fromEntries(rows.map((r) => [String(r.sortOrder), r.imagePath]));

  async function save(next: Record<string, string>) {
    setSaving(true);
    try {
      // Only store overrides: anything equal to the default is left out so
      // it keeps resolving to the default filename.
      const overrides: Record<string, string> = {};
      for (const [key, value] of Object.entries(next)) {
        const trimmed = value.trim();
        if (trimmed && trimmed !== DEFAULT_TOEIC_PART1_IMAGES[Number(key)]) overrides[key] = trimmed;
      }
      await apiPut("/admin/ielts-toeic/part1-images", { images: overrides });
      toast.push("success", "Part 1 照片路徑已更新");
      setPaths(null);
      await data.reload();
    } catch (err) {
      toast.push("error", errorMessage(err));
    } finally {
      setSaving(false);
    }
  }

  return (
    <Card
      title="TOEIC 聽力 Part 1 照片（6 組）"
      subtitle="每組照片對應一個 Part 1 題組；路徑可改，存到平台設定 toeic_part1_images（只存覆寫值）。學生端由 GET /listening/part1-images 讀取同一份設定。"
    >
      {data.loading && <Skeleton lines={4} />}
      {data.error && <ErrorState message={data.error} onRetry={data.reload} />}
      {!data.loading && !data.error && (
        <div className="space-y-3">
          {rows.map((row) => (
            <div key={row.sortOrder} className="flex flex-wrap items-center gap-3 rounded-xl border border-[var(--line)] p-3">
              <ImagePreview key={current[String(row.sortOrder)] ?? ""} src={current[String(row.sortOrder)] ?? ""} alt={row.title ?? `Part 1 第 ${row.sortOrder} 組`} />
              <div className="min-w-40 flex-1">
                <p className="text-sm font-medium">
                  第 {row.sortOrder} 組{row.title ? `・${row.title}` : ""}
                  {!row.title && <Badge tone="rose">題組尚未建立（0149 未執行）</Badge>}
                </p>
                <Input
                  value={current[String(row.sortOrder)] ?? ""}
                  onChange={(e) => setPaths({ ...current, [String(row.sortOrder)]: e.target.value })}
                  placeholder="/toeic-p1-office.webp"
                  aria-label={`第 ${row.sortOrder} 組照片路徑`}
                />
                {!row.isDefault && <p className="mt-1 text-xs text-muted">已覆寫預設值（預設：{DEFAULT_TOEIC_PART1_IMAGES[row.sortOrder]}）。</p>}
              </div>
              <Button
                variant="ghost"
                onClick={() => {
                  const next = { ...current, [String(row.sortOrder)]: DEFAULT_TOEIC_PART1_IMAGES[row.sortOrder] ?? "" };
                  setPaths(next);
                }}
              >
                恢復預設
              </Button>
            </div>
          ))}
          <div className="flex gap-2">
            <Button onClick={() => void save(current)} disabled={saving}>{saving ? "儲存中…" : "儲存全部路徑"}</Button>
            <Button variant="ghost" onClick={() => setPaths(null)}>取消修改</Button>
          </div>
          <p className="text-xs text-muted">預覽圖片不存在時會顯示提示文字，不會出現破圖 icon；學生端照片也用同樣的靜默 fallback。</p>
        </div>
      )}
    </Card>
  );
}

function QuestionImagesCard() {
  const toast = useToast();
  const data = useApi<QuestionImagesResponse>("/admin/ielts-toeic/question-images");
  const [paths, setPaths] = useState<Record<string, string> | null>(null);
  const [saving, setSaving] = useState(false);
  const rows = data.data?.rows ?? [];
  const current: Record<string, string> = paths ?? Object.fromEntries(rows.map((r) => [r.key, r.imagePath]));

  function defaultFor(row: QuestionImagesResponse["rows"][number]): string {
    if (row.zone && row.part && row.sortOrder !== null) {
      return defaultListeningQuestionImagePath(row.zone, row.part, row.sortOrder, row.qIndex);
    }
    return "";
  }

  async function save(next: Record<string, string>) {
    setSaving(true);
    try {
      const overrides: Record<string, string> = {};
      for (const row of rows) {
        const trimmed = (next[row.key] ?? "").trim();
        if (trimmed && trimmed !== defaultFor(row)) overrides[row.key] = trimmed;
      }
      await apiPut("/admin/ielts-toeic/question-images", { images: overrides });
      toast.push("success", "題目圖片路徑已更新");
      setPaths(null);
      await data.reload();
    } catch (err) {
      toast.push("error", errorMessage(err));
    } finally {
      setSaving(false);
    }
  }

  return (
    <Card
      title="聽力題目圖片（地圖／圖表等需要圖片的題目）"
      subtitle="清單來自稽核對照表 src/lib/listening-question-images.ts（LISTENING_QUESTION_IMAGE_MAP），只有被稽核確認需要圖片的題目會出現在這裡。檔名規則：listening-qimg-{zone}-p{part}-{sort_order}-{n}.webp。學生端由 GET /listening/question-images 讀取同一份設定。"
    >
      {data.loading && <Skeleton lines={3} />}
      {data.error && <ErrorState message={data.error} onRetry={data.reload} />}
      {!data.loading && !data.error && rows.length === 0 && (
        <EmptyState
          title="目前沒有標記需要圖片的題目"
          hint="稽核還在進行中：專區頁面正在逐一檢查 48 組聽力題目，確認需要圖片（地圖、圖表、平面圖標示等）的題目後會填入對照表，這裡才會出現項目。這不是錯誤，請勿自行猜測填入。"
        />
      )}
      {!data.loading && !data.error && rows.length > 0 && (
        <div className="space-y-3">
          {rows.map((row) => (
            <div key={row.key} className="flex flex-wrap items-center gap-3 rounded-xl border border-[var(--line)] p-3">
              <ImagePreview key={current[row.key] ?? ""} src={current[row.key] ?? ""} alt={row.label} />
              <div className="min-w-40 flex-1">
                <p className="text-sm font-medium">
                  {row.zone ? `${zoneLabel(row.zone)} Part ${row.part}` : "題庫未建立"}
                  {row.sortOrder !== null ? `・第 ${row.sortOrder} 組` : ""}・第 {row.qIndex} 題・{row.label}
                  {row.missingInDb && <Badge tone="rose">題庫中找不到此題</Badge>}
                </p>
                {row.setTitle && <p className="text-xs text-muted">{row.setTitle}</p>}
                {row.question && <p className="mt-1 line-clamp-2 text-xs text-muted">{row.question}</p>}
                <Input
                  value={current[row.key] ?? ""}
                  onChange={(e) => setPaths({ ...current, [row.key]: e.target.value })}
                  placeholder={defaultFor(row)}
                  aria-label={`${row.label}圖片路徑`}
                />
                {!row.isDefault && <p className="mt-1 text-xs text-muted">已覆寫預設值（預設：{defaultFor(row)}）。</p>}
              </div>
              <Button
                variant="ghost"
                onClick={() => setPaths({ ...current, [row.key]: defaultFor(row) })}
              >
                恢復預設
              </Button>
            </div>
          ))}
          <div className="flex gap-2">
            <Button onClick={() => void save(current)} disabled={saving}>{saving ? "儲存中…" : "儲存全部路徑"}</Button>
            <Button variant="ghost" onClick={() => setPaths(null)}>取消修改</Button>
          </div>
        </div>
      )}
    </Card>
  );
}

export default function AdminIeltsToeicPage() {
  const toast = useToast();
  const overview = useApi<Overview>("/admin/ielts-toeic/overview");
  const [toggling, setToggling] = useState<string | null>(null);

  async function togglePublish(setId: string, published: boolean) {
    setToggling(setId);
    try {
      await apiPatch(`/admin/exam-vocabulary/${setId}`, { published });
      toast.push("success", published ? "已發布，專區單字頁現在可以列出此單字集" : "已取消發布，專區單字頁將不再列出此單字集");
      await overview.reload();
    } catch (err) {
      toast.push("error", errorMessage(err));
    } finally {
      setToggling(null);
    }
  }

  if (overview.loading) return <Skeleton lines={8} />;
  if (overview.error) return <ErrorState message={overview.error} onRetry={() => void overview.reload()} />;
  if (!overview.data) return <EmptyState title="讀取不到專區資料" hint="請重新整理頁面再試一次。" />;

  const data = overview.data;
  const totalSets = data.listening.byZonePart.reduce((sum, r) => sum + (r.sets ?? 0), 0);
  const totalQuestions = data.listening.byZonePart.reduce((sum, r) => sum + (r.questions ?? 0), 0);

  return (
    <div className="space-y-4">
      <p className="text-sm text-[var(--muted)]">
        IELTS 與 TOEIC 專區的內容總覽與設定。所有數字都是直接讀資料庫的即時統計；讀不到的項目會顯示錯誤，不會用 0 充數。
      </p>

      <Card title="專區總覽" subtitle="聽力題組／題目、單字、閱讀、VOA、口說票設定的即時數量。">
        {data.listening.error && <ErrorState message={`聽力統計讀取失敗：${data.listening.error}`} />}
        {!data.listening.error && (
          <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
            <Stat label="聽力題組" value={String(totalSets)} hint="IELTS + TOEIC 全部 Part" />
            <Stat label="聽力題目" value={String(totalQuestions)} hint="全部題組的題目總數" />
            <Stat label="VOA 故事" value={data.voa.stories === null ? "讀取失敗" : String(data.voa.stories)} hint="每日聽力故事" />
            <Stat label="VOA 測驗題" value={data.voa.quizQuestions === null ? "讀取失敗" : String(data.voa.quizQuestions)} hint="全部故事的測驗題總數" />
          </div>
        )}
        {!data.listening.error && (
          <table className="mt-4 w-full text-sm">
            <thead>
              <tr className="text-left text-muted">
                <th className="py-1 pr-2">專區</th>
                <th className="py-1 pr-2">Part</th>
                <th className="py-1 pr-2">題組</th>
                <th className="py-1">題目</th>
              </tr>
            </thead>
            <tbody>
              {data.listening.byZonePart.map((row) => (
                <tr key={`${row.zone}-${row.part}`} className="border-t border-[var(--line)]">
                  <td className="py-1 pr-2">{zoneLabel(row.zone)}</td>
                  <td className="py-1 pr-2">Part {row.part}</td>
                  <td className="py-1 pr-2">{row.sets === null ? "—" : row.sets}</td>
                  <td className="py-1">{row.questions === null ? "—" : row.questions}</td>
                </tr>
              ))}
              {data.listening.byZonePart.length === 0 && (
                <tr><td colSpan={4} className="py-2 text-muted">目前沒有聽力題組（0147–0149 尚未執行）。</td></tr>
              )}
            </tbody>
          </table>
        )}
        {(data.reading.migration0157Run === false || data.voa.migration0158Run === false) && (
          <div className="mt-4 space-y-2 rounded-xl border border-rose-300 bg-rose-50 p-3 text-sm dark:border-rose-900 dark:bg-rose-950">
            <p className="font-medium">尚未執行的 migration（Neon）：</p>
            {data.reading.migration0157Run === false && (
              <p>閱讀文章為 0 篇 — migration 0157（閱讀）尚未在 Neon 執行，閱讀專區目前是空的。</p>
            )}
            {data.voa.migration0158Run === false && (
              <p>VOA 測驗為 0 題 — migration 0158（VOA 測驗）尚未在 Neon 執行，VOA 測驗目前是空的。</p>
            )}
            <p className="text-xs text-muted">這是管理員專用的提醒，不會顯示在學生端；學生端只會看到誠實的「目前沒有內容」空狀態。</p>
          </div>
        )}
        {data.reading.error && <ErrorState message={`閱讀統計讀取失敗：${data.reading.error}`} />}
        {data.voa.error && <ErrorState message={`VOA 統計讀取失敗：${data.voa.error}`} />}
        {data.speaking.error && <ErrorState message={`口說票設定讀取失敗：${data.speaking.error}`} />}
        {data.speaking.settings && (
          <p className="mt-4 text-sm text-muted">
            口說票：免費每日 {data.speaking.settings.freeDailyGrant} 張、Pro 每日 {data.speaking.settings.proDailyGrant} 張、
            持有上限 {data.speaking.settings.maxTicketsHeld} 張、每場 {data.speaking.settings.sessionMinutes} 分鐘、
            重進寬限 {data.speaking.settings.graceMinutes} 分鐘。
            <a className="ml-1 underline" href="/admin/speaking-tickets">調整規則</a>
          </p>
        )}
      </Card>

      <Card
        title="單字集管理"
        subtitle="專區單字集的發布狀態。專區單字頁只列出「已發布」的單字集 — 若 TOEIC 單字在專區是空的，按「發布」即可修復，不需要跑 Neon SQL。"
      >
        {data.vocabulary.error && <ErrorState message={`單字集讀取失敗：${data.vocabulary.error}`} />}
        {!data.vocabulary.error && (
          <div className="space-y-3">
            {data.vocabulary.sets.map((set) => (
              <div key={set.id} className="flex flex-wrap items-center gap-3 rounded-xl border border-[var(--line)] p-3">
                <div className="min-w-40 flex-1">
                  {set.missing ? (
                    <p className="text-sm font-medium">{set.id} <Badge tone="rose">單字集尚未建立</Badge></p>
                  ) : (
                    <p className="text-sm font-medium">
                      {set.title}（{set.examLabel}）
                      {set.published ? <Badge tone="green">已發布</Badge> : <Badge tone="muted">未發布</Badge>}
                      {!set.enabled && <Badge tone="rose">已停用</Badge>}
                    </p>
                  )}
                  <p className="text-xs text-muted">
                    {set.missing
                      ? "資料庫裡沒有這個單字集（migration 0150／0151 尚未執行）。"
                      : `單字 ${set.wordCount === null ? "讀取失敗" : `${set.wordCount.toLocaleString()} 個`}・專區單字頁${set.published ? "可以" : "無法"}列出此單字集。`}
                  </p>
                </div>
                {!set.missing && (
                  <Button
                    variant={set.published ? "ghost" : undefined}
                    disabled={toggling === set.id}
                    onClick={() => void togglePublish(set.id, !set.published)}
                  >
                    {toggling === set.id ? "處理中…" : set.published ? "取消發布" : "發布"}
                  </Button>
                )}
              </div>
            ))}
            {data.vocabulary.sets.length === 0 && <EmptyState title="讀不到單字集" hint="請檢查 migration 0150／0151 是否已執行。" />}
          </div>
        )}
      </Card>

      <Part1ImagesCard />
      <QuestionImagesCard />

      <Card title="閱讀文章" subtitle="各專區的閱讀文章與題數（唯讀）。">
        {data.readingLists.error && <ErrorState message={`閱讀清單讀取失敗：${data.readingLists.error}`} />}
        {!data.readingLists.error && data.reading.migration0157Run === false && (
          <p className="mb-3 rounded-xl border border-rose-300 bg-rose-50 p-3 text-sm dark:border-rose-900 dark:bg-rose-950">
            閱讀文章為 0 篇 — migration 0157 尚未在 Neon 執行。
          </p>
        )}
        {!data.readingLists.error && data.readingLists.passages.length === 0 && data.reading.migration0157Run !== false && (
          <EmptyState title="目前沒有閱讀文章" hint="請檢查 migration 0157 是否已執行。" />
        )}
        {!data.readingLists.error && data.readingLists.passages.length > 0 && (
          <table className="w-full text-sm">
            <thead>
              <tr className="text-left text-muted">
                <th className="py-1 pr-2">專區</th>
                <th className="py-1 pr-2">分類</th>
                <th className="py-1 pr-2">標題</th>
                <th className="py-1">題目</th>
              </tr>
            </thead>
            <tbody>
              {data.readingLists.passages.map((p) => (
                <tr key={p.id} className="border-t border-[var(--line)]">
                  <td className="py-1 pr-2">{zoneLabel(p.zone)}</td>
                  <td className="py-1 pr-2">{p.category}</td>
                  <td className="py-1 pr-2">{p.title}</td>
                  <td className="py-1">{p.questionCount === null ? "—" : `${p.questionCount} 題`}</td>
                </tr>
              ))}
            </tbody>
          </table>
        )}
      </Card>

      <Card title="VOA 測驗" subtitle="每則 VOA 故事的測驗題數（唯讀）。">
        {data.voaLists.error && <ErrorState message={`VOA 清單讀取失敗：${data.voaLists.error}`} />}
        {!data.voaLists.error && data.voa.migration0158Run === false && (
          <p className="mb-3 rounded-xl border border-rose-300 bg-rose-50 p-3 text-sm dark:border-rose-900 dark:bg-rose-950">
            VOA 測驗為 0 題 — migration 0158 尚未在 Neon 執行。
          </p>
        )}
        {!data.voaLists.error && data.voaLists.stories.length === 0 && data.voa.migration0158Run !== false && (
          <EmptyState title="目前沒有 VOA 故事" hint="請檢查 migration 0152 是否已執行。" />
        )}
        {!data.voaLists.error && data.voaLists.stories.length > 0 && (
          <table className="w-full text-sm">
            <thead>
              <tr className="text-left text-muted">
                <th className="py-1 pr-2">故事標題</th>
                <th className="py-1">測驗題</th>
              </tr>
            </thead>
            <tbody>
              {data.voaLists.stories.map((s) => (
                <tr key={s.id} className="border-t border-[var(--line)]">
                  <td className="py-1 pr-2">{s.title}</td>
                  <td className="py-1">{s.quizQuestionCount === null ? "—" : `${s.quizQuestionCount} 題`}</td>
                </tr>
              ))}
            </tbody>
          </table>
        )}
      </Card>

      <Card title="相關設定" subtitle="專區的其他管理頁面。">
        <div className="flex flex-wrap gap-2">
          <a className="rounded-xl border border-[var(--line)] px-3 py-2 text-sm underline" href="/admin/ielts-toeic-assistant">
            IELTS／TOEIC 助理設定（Ivy／Victor）
          </a>
          <a className="rounded-xl border border-[var(--line)] px-3 py-2 text-sm underline" href="/admin/speaking-tickets">
            口說票規則
          </a>
        </div>
      </Card>
    </div>
  );
}
