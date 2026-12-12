"use client";
import Link from "next/link";
import { Badge, Card, EmptyState, ErrorState, Skeleton } from "@/components/ui";
import { useApi } from "@/lib/api";
import { formatTaipeiDateTime } from "@/lib/date-time";
import { compressScope, gradeLabel, hubGrade, type LevelHub } from "@/lib/level-map";

/**
 * 題庫大雜燴：所有學生可以用的刷題入口都在這裡選。
 * 只列真實資料：段考專區（exam hubs）、段考衝刺（exam-prep 活動）、
 * 單字模擬考（exam-vocabulary 單字集）。隱藏功能不列：
 * IELTS / TOEIC 專區（非管理員不可見）、每週小考、挑戰 PK。
 */

type HubsResponse = { hubs: LevelHub[] };
type PrepActivity = {
  id: string; name: string; examName: string; educationLevel: string; grade: number;
  semester: string; openAt: string | null; closeAt: string | null; effectiveStatus: string;
  subjects: Array<{ id: string; subject: string; chapters: string[]; units: string[] }>;
};
type PrepResponse = { activities: PrepActivity[] };
type VocabCatalog = {
  enabled: boolean; totalItems: number;
  sets: Array<{ id: string; title: string; description: string; examLabel: string; itemCount: number; unitCount: number }>;
};

const PREP_STATUS: Record<string, { label: string; tone: "green" | "gold" | "rose" | "muted" | "cyan" }> = {
  open: { label: "開放中", tone: "green" },
  scheduled: { label: "預約開放", tone: "gold" },
  closed: { label: "已關閉", tone: "muted" },
  pending_review: { label: "題目審核中", tone: "gold" },
  draft: { label: "準備中", tone: "muted" },
  archived: { label: "已封存", tone: "muted" },
};

function hubScopeText(hub: LevelHub): string {
  const scope = hub.formalScope;
  if (!scope) return "";
  const items = (scope.units?.length ? scope.units : scope.chapters ?? []).filter(Boolean);
  return [scope.subject, compressScope(items)].filter(Boolean).join("・");
}

export default function QuestionBankPage() {
  const hubsApi = useApi<HubsResponse>("/exam-hubs/available");
  const prepApi = useApi<PrepResponse>("/exam-prep/available");
  const vocabApi = useApi<VocabCatalog>("/exam-vocabulary/catalog");
  const loading = hubsApi.loading || prepApi.loading || vocabApi.loading;
  const error = hubsApi.error ?? prepApi.error ?? vocabApi.error;
  const hubs = hubsApi.data?.hubs ?? [];
  const activities = prepApi.data?.activities ?? [];
  const vocabSets = vocabApi.data?.enabled ? vocabApi.data.sets : [];

  return (
    <div className="space-y-6">
      <header>
        <p className="text-xs uppercase tracking-[0.2em] text-[var(--mint-teal-dark)]">StudyNova / Question Bank</p>
        <h1 className="mt-1 text-2xl font-bold">題庫大雜燴</h1>
        <p className="mt-1 text-sm text-muted">所有刷題都在這裡選：段考專區、段考衝刺、單字模擬考。</p>
        {!loading && !error && (
          <p className="mt-2 text-xs font-semibold text-muted">
            共 {hubs.length} 個段考專區・{activities.length} 個段考衝刺活動・{vocabSets.length} 套單字
          </p>
        )}
      </header>

      {loading && <Card><Skeleton lines={6} /></Card>}
      {error && <ErrorState message={error} onRetry={() => { hubsApi.reload(); prepApi.reload(); vocabApi.reload(); }} />}

      {!loading && !error && (
        <>
          <section aria-label="段考專區" className="space-y-3">
            <h2 className="text-lg font-black text-[#1e293b]">段考專區</h2>
            {!hubs.length && <EmptyState icon="⌁" title="目前沒有開放的段考專區" hint="管理員開放符合你的學校、學制與年級後，這裡會自動顯示。" />}
            {hubs.map((hub) => (
              <Link key={hub.id} href={`/exam-hubs/${hub.id}`} className="block">
                <Card
                  title={hub.name}
                  subtitle={`${gradeLabel(hubGrade(hub)) ?? ""} ${hubScopeText(hub)}`.trim() || "段考"}
                >
                  <div className="flex flex-wrap items-center gap-2">
                    <Badge tone="green">共 {hub.questionCount} 題</Badge>
                    {hub.closeAt && <span className="text-xs text-muted">開放至 {formatTaipeiDateTime(hub.closeAt)}</span>}
                  </div>
                  <p className="mt-3 text-sm font-semibold text-[var(--mint-teal-dark)]">開始限時段考 →</p>
                </Card>
              </Link>
            ))}
          </section>

          <section aria-label="段考衝刺" className="space-y-3">
            <h2 className="text-lg font-black text-[#1e293b]">段考衝刺</h2>
            {!activities.length && <EmptyState icon="⌁" title="目前沒有段考衝刺活動" hint="管理員建立並開放段考衝刺活動後，活動會出現在這裡。" />}
            {activities.map((activity) => {
              const status = PREP_STATUS[activity.effectiveStatus] ?? PREP_STATUS.draft;
              return (
                <Link key={activity.id} href={`/exam-prep/${activity.id}`} className="block">
                  <Card
                    title={activity.name}
                    subtitle={`${activity.examName}・${activity.educationLevel === "senior" ? "高中" : "國中"}${activity.grade}${activity.semester ? `・${activity.semester}` : ""}`}
                  >
                    <div className="flex flex-wrap items-center gap-2">
                      <Badge tone={status.tone}>{status.label}</Badge>
                      {activity.openAt && <span className="text-xs text-muted">開放：{formatTaipeiDateTime(activity.openAt)}</span>}
                      {activity.closeAt && <span className="text-xs text-muted">截止：{formatTaipeiDateTime(activity.closeAt)}</span>}
                    </div>
                    <div className="mt-3 flex flex-wrap gap-2">
                      {activity.subjects.map((subject) => (
                        <span key={subject.id} className="rounded-full border-2 border-[#1e293b] bg-white px-3 py-1.5 text-xs font-semibold text-[#334155]">{subject.subject}</span>
                      ))}
                    </div>
                    <p className="mt-3 text-sm font-semibold text-[var(--mint-teal-dark)]">查看活動資訊 →</p>
                  </Card>
                </Link>
              );
            })}
          </section>

          {vocabApi.data?.enabled && (
            <section aria-label="單字模擬考" className="space-y-3">
              <h2 className="text-lg font-black text-[#1e293b]">單字模擬考</h2>
              {!vocabSets.length && <EmptyState icon="⌁" title="目前沒有單字集" hint="管理員建立單字集後，這裡會出現可以模擬考的單字集。" />}
              {vocabSets.map((set) => (
                <Link key={set.id} href={`/exam-vocabulary?set=${set.id}`} className="block">
                  <Card title={set.title} subtitle={set.examLabel || set.description}>
                    <div className="flex flex-wrap items-center gap-2">
                      <Badge tone="cyan">共 {set.itemCount} 個單字</Badge>
                      <span className="text-xs text-muted">{set.unitCount} 個單元・可組 10 / 20 / 30 題模擬考</span>
                    </div>
                    <p className="mt-3 text-sm font-semibold text-[var(--mint-teal-dark)]">開始練習 →</p>
                  </Card>
                </Link>
              ))}
            </section>
          )}
        </>
      )}
    </div>
  );
}
