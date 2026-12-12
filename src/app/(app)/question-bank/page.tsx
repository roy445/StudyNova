"use client";
import Link from "next/link";
import { Suspense } from "react";
import { useSearchParams } from "next/navigation";
import { Badge, Card, EmptyState, ErrorState, Skeleton } from "@/components/ui";
import { useApi } from "@/lib/api";
import { formatTaipeiDateTime } from "@/lib/date-time";
import { compressScope, gradeLabel, type LevelHub } from "@/lib/level-map";
import {
  GRADE_CHOICES,
  SEMESTER_CHOICES,
  activityGradeMatchesOrUngraded,
  activityMatchesSemester,
  activitySemesterValue,
  hubGradeMatchesOrUngraded,
  hubGradeValue,
  hubMatchesSemester,
  hubSemesterValue,
  isCivicsOnlyActivity,
  parseGradeParam,
  parseSemesterParam,
  semesterLabel,
  visibleActivitySubjects,
  type GradeChoice,
  type SemesterChoice,
} from "@/lib/question-bank";

/**
 * 題庫大雜燴：所有學生可以用的刷題入口都在這裡選，先選年級、再選學期、再挑題目。
 * 只列真實資料：段考專區（exam hubs）、段考衝刺（exam-prep 活動）、
 * 單字模擬考（exam-vocabulary 單字集）。隱藏功能不列：
 * IELTS / TOEIC 專區（非管理員不可見）、每週小考、挑戰 PK、歷屆試題、線上學習。
 * 公民段考專區已隱藏（Wei 2026-12-12 全心做英文）：段考專區由
 * /exam-hubs/available 在伺服器端濾掉；段考衝刺在這裡濾（見下方）。
 * 年級與學期一律來自資料本身的真實欄位（見 src/lib/question-bank.ts），絕不推測：
 * - 年級：段考專區看 hub.grade／formalScope.grade；段考衝刺看 activity.grade（只收高中）；
 *   單字集沒有 grade 欄位，全部放在「不分學期」區（見下方）。
 * - 學期：段考衝刺看 activity.semester（自由文字，正規化成上／下學期）；
 *   段考專區目前沒有任何學期資料（exam_hubs 與 formalScope 都沒有 semester，
 *   題庫的 semester 欄位也從不寫入）——提案是寫 formalScope.semester，見 lib 說明。
 *   在那之前，所有段考專區都進「不分學期」區；單字集沒有學期欄位，永久放在「不分學期」。
 * 年級／學期選擇用 ?grade=1&semester=1，可分享、可加書籤；不存設定，每次進來重新選。
 */

type HubsResponse = { hubs: LevelHub[] };
type PrepActivity = {
  id: string; name: string; examName: string; educationLevel: string; grade: number;
  semester: string;
  openAt: string | null; closeAt: string | null; effectiveStatus: string;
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

function HubCard({ hub }: { hub: LevelHub }) {
  return (
    <Link href={`/exam-hubs/${hub.id}`} className="block">
      <Card
        title={hub.name}
        subtitle={`${gradeLabel(hubGradeValue(hub)) ?? ""} ${hubScopeText(hub)}`.trim() || "段考"}
      >
        <div className="flex flex-wrap items-center gap-2">
          <Badge tone="green">共 {hub.questionCount} 題</Badge>
          {hub.closeAt && <span className="text-xs text-muted">開放至 {formatTaipeiDateTime(hub.closeAt)}</span>}
        </div>
        <p className="mt-3 text-sm font-semibold text-[var(--mint-teal-dark)]">開始限時段考 →</p>
      </Card>
    </Link>
  );
}

function ActivityCard({ activity }: { activity: PrepActivity }) {
  const status = PREP_STATUS[activity.effectiveStatus] ?? PREP_STATUS.draft;
  return (
    <Link href={`/exam-prep/${activity.id}`} className="block">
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
          {visibleActivitySubjects(activity.subjects).map((subject) => (
            <span key={subject.id} className="rounded-full border-2 border-[#1e293b] bg-white px-3 py-1.5 text-xs font-semibold text-[#334155]">{subject.subject}</span>
          ))}
        </div>
        <p className="mt-3 text-sm font-semibold text-[var(--mint-teal-dark)]">查看活動資訊 →</p>
      </Card>
    </Link>
  );
}

function QuestionBankInner() {
  const params = useSearchParams();
  const grade = parseGradeParam(params.get("grade"));
  const semester = parseSemesterParam(params.get("semester"));
  const hubsApi = useApi<HubsResponse>("/exam-hubs/available");
  const prepApi = useApi<PrepResponse>("/exam-prep/available");
  const vocabApi = useApi<VocabCatalog>("/exam-vocabulary/catalog");
  const loading = hubsApi.loading || prepApi.loading || vocabApi.loading;
  const error = hubsApi.error ?? prepApi.error ?? vocabApi.error;
  const hubs = hubsApi.data?.hubs ?? [];
  // 段考衝刺：整個活動的科目都是公民才整筆隱藏（公民已隱藏，見上方說明）。
  const activities = (prepApi.data?.activities ?? []).filter((activity) => !isCivicsOnlyActivity(activity));
  const vocabSets = vocabApi.data?.enabled ? vocabApi.data.sets : [];

  const reloadAll = () => { hubsApi.reload(); prepApi.reload(); vocabApi.reload(); };

  // 第一步：還沒選年級，先選年級。
  if (!grade) {
    const countForGrade = (g: GradeChoice) =>
      hubs.filter((hub) => hubGradeMatchesOrUngraded(hub, g)).length +
      activities.filter((activity) => activityGradeMatchesOrUngraded(activity, g)).length +
      vocabSets.length;
    return (
      <div className="space-y-6">
        <header>
          <p className="text-xs uppercase tracking-[0.2em] text-[var(--mint-teal-dark)]">StudyNova / Question Bank</p>
          <h1 className="mt-1 text-2xl font-bold">題庫大雜燴</h1>
          <p className="mt-1 text-sm text-muted">先選年級、再選學期、再挑題目：段考專區、段考衝刺、單字模擬考。</p>
        </header>

        {loading && <Card><Skeleton lines={6} /></Card>}
        {error && <ErrorState message={error} onRetry={reloadAll} />}

        {!loading && !error && (
          <>
            <div className="grid gap-3">
              {GRADE_CHOICES.map((g) => (
                <Link
                  key={g}
                  href={`/question-bank?grade=${g}`}
                  className="group block rounded-[28px] border-2 border-[#1e293b] bg-white p-5 shadow-[0_4px_0_#1e293b] transition hover:-translate-y-0.5 focus:outline-none focus:ring-2 focus:ring-[#0E9F8A]/50"
                >
                  <span className="flex items-center justify-between gap-3">
                    <span>
                      <span className="block text-xl font-black text-[#1e293b]">{gradeLabel(g)}題庫</span>
                      <span className="mt-1 block text-xs text-muted">共 {countForGrade(g)} 個練習</span>
                    </span>
                    <span className="shrink-0 text-lg text-[#94A3B8] transition group-hover:translate-x-0.5 group-hover:text-[#0E9F8A]" aria-hidden="true">→</span>
                  </span>
                </Link>
              ))}
            </div>
            <p className="text-xs leading-5 text-muted">單字模擬考不分年級、不分學期，每個年級都能看到；段考專區與段考衝刺只顯示該年級的內容。</p>
          </>
        )}
      </div>
    );
  }

  const gradeHubs = hubs.filter((hub) => hubGradeMatchesOrUngraded(hub, grade));
  const gradeActivities = activities.filter((activity) => activityGradeMatchesOrUngraded(activity, grade));

  // 第二步：選了年級、還沒選學期，先選學期。
  if (!semester) {
    const countForSemester = (s: SemesterChoice) =>
      gradeHubs.filter((hub) => hubMatchesSemester(hub, s)).length +
      gradeActivities.filter((activity) => activityMatchesSemester(activity, s)).length +
      gradeHubs.filter((hub) => hubSemesterValue(hub) === null).length +
      gradeActivities.filter((activity) => activitySemesterValue(activity) === null).length +
      vocabSets.length;
    return (
      <div className="space-y-6">
        <header>
          <p className="text-xs uppercase tracking-[0.2em] text-[var(--mint-teal-dark)]">StudyNova / Question Bank</p>
          <h1 className="mt-1 text-2xl font-bold">{gradeLabel(grade)}題庫</h1>
          <p className="mt-1 text-sm text-muted">再選學期：上學期、下學期。</p>
        </header>

        <div className="flex flex-wrap items-center gap-2">
          <Link href="/question-bank" className="focus-ring rounded-full border-2 border-[#1e293b] bg-white px-4 py-2 text-sm font-bold text-[#1e293b]">← 選擇年級</Link>
          {GRADE_CHOICES.map((g) => (
            <Link
              key={g}
              href={`/question-bank?grade=${g}`}
              aria-current={g === grade ? "true" : undefined}
              className={`focus-ring rounded-full border-2 px-4 py-2 text-sm font-bold ${g === grade ? "border-[#1e293b] bg-[#0E9F8A] text-white" : "border-[#1e293b] bg-white text-[#1e293b]"}`}
            >
              {gradeLabel(g)}
            </Link>
          ))}
        </div>

        {loading && <Card><Skeleton lines={6} /></Card>}
        {error && <ErrorState message={error} onRetry={reloadAll} />}

        {!loading && !error && (
          <>
            <div className="grid gap-3">
              {SEMESTER_CHOICES.map((s) => (
                <Link
                  key={s}
                  href={`/question-bank?grade=${grade}&semester=${s}`}
                  className="group block rounded-[28px] border-2 border-[#1e293b] bg-white p-5 shadow-[0_4px_0_#1e293b] transition hover:-translate-y-0.5 focus:outline-none focus:ring-2 focus:ring-[#0E9F8A]/50"
                >
                  <span className="flex items-center justify-between gap-3">
                    <span>
                      <span className="block text-xl font-black text-[#1e293b]">{gradeLabel(grade)}{semesterLabel(s)}題庫</span>
                      <span className="mt-1 block text-xs text-muted">共 {countForSemester(s)} 個練習</span>
                    </span>
                    <span className="shrink-0 text-lg text-[#94A3B8] transition group-hover:translate-x-0.5 group-hover:text-[#0E9F8A]" aria-hidden="true">→</span>
                  </span>
                </Link>
              ))}
            </div>
            <p className="text-xs leading-5 text-muted">不分學期的練習（例如尚未標示學期的段考專區、單字模擬考）兩個學期都能看到。</p>
          </>
        )}
      </div>
    );
  }

  // 第三步：年級＋學期都選了，顯示該年級該學期的練習，加上不分學期區。
  const semesterHubs = gradeHubs.filter((hub) => hubMatchesSemester(hub, semester));
  const semesterActivities = gradeActivities.filter((activity) => activityMatchesSemester(activity, semester));
  const ungradedHubs = gradeHubs.filter((hub) => hubSemesterValue(hub) === null);
  const ungradedActivities = gradeActivities.filter((activity) => activitySemesterValue(activity) === null);
  const hasAnything = semesterHubs.length + semesterActivities.length + ungradedHubs.length + ungradedActivities.length + vocabSets.length > 0;
  const gradeSemesterTitle = `${gradeLabel(grade)}${semesterLabel(semester)}`;

  return (
    <div className="space-y-6">
      <header>
        <p className="text-xs uppercase tracking-[0.2em] text-[var(--mint-teal-dark)]">StudyNova / Question Bank</p>
        <h1 className="mt-1 text-2xl font-bold">{gradeSemesterTitle}題庫</h1>
        <p className="mt-1 text-sm text-muted">先選年級、再選學期、再挑題目：段考專區、段考衝刺、單字模擬考。</p>
        {!loading && !error && (
          <p className="mt-2 text-xs font-semibold text-muted">
            共 {semesterHubs.length} 個段考專區・{semesterActivities.length} 個段考衝刺活動・{vocabSets.length} 套單字
          </p>
        )}
      </header>

      <div className="flex flex-wrap items-center gap-2">
        <Link href="/question-bank" className="focus-ring rounded-full border-2 border-[#1e293b] bg-white px-4 py-2 text-sm font-bold text-[#1e293b]">← 選擇年級</Link>
        <Link href={`/question-bank?grade=${grade}`} className="focus-ring rounded-full border-2 border-[#1e293b] bg-white px-4 py-2 text-sm font-bold text-[#1e293b]">← 選擇學期</Link>
        {GRADE_CHOICES.map((g) => (
          <Link
            key={g}
            href={`/question-bank?grade=${g}`}
            aria-current={g === grade ? "true" : undefined}
            className={`focus-ring rounded-full border-2 px-4 py-2 text-sm font-bold ${g === grade ? "border-[#1e293b] bg-[#0E9F8A] text-white" : "border-[#1e293b] bg-white text-[#1e293b]"}`}
          >
            {gradeLabel(g)}
          </Link>
        ))}
        {SEMESTER_CHOICES.map((s) => (
          <Link
            key={s}
            href={`/question-bank?grade=${grade}&semester=${s}`}
            aria-current={s === semester ? "true" : undefined}
            className={`focus-ring rounded-full border-2 px-4 py-2 text-sm font-bold ${s === semester ? "border-[#1e293b] bg-[#0E9F8A] text-white" : "border-[#1e293b] bg-white text-[#1e293b]"}`}
          >
            {semesterLabel(s)}
          </Link>
        ))}
      </div>

      {loading && <Card><Skeleton lines={6} /></Card>}
      {error && <ErrorState message={error} onRetry={reloadAll} />}

      {!loading && !error && !hasAnything && (
        <EmptyState icon="⌁" title={`${gradeSemesterTitle}目前還沒有題目`} hint="管理員開放符合這個年級與學期的題目後，這裡會自動顯示。" />
      )}

      {!loading && !error && hasAnything && (
        <>
          <section aria-label="段考專區" className="space-y-3">
            <h2 className="text-lg font-black text-[#1e293b]">段考專區</h2>
            {!semesterHubs.length && <EmptyState icon="⌁" title="這個學期目前沒有開放的段考專區" hint="管理員開放符合這個年級與學期的段考專區後，這裡會自動顯示。" />}
            {semesterHubs.map((hub) => <HubCard key={hub.id} hub={hub} />)}
          </section>

          <section aria-label="段考衝刺" className="space-y-3">
            <h2 className="text-lg font-black text-[#1e293b]">段考衝刺</h2>
            {!semesterActivities.length && <EmptyState icon="⌁" title="這個學期目前沒有段考衝刺活動" hint="管理員建立並開放段考衝刺活動後，活動會出現在這裡。" />}
            {semesterActivities.map((activity) => <ActivityCard key={activity.id} activity={activity} />)}
          </section>

          <section aria-label="不分學期" className="space-y-3">
            <h2 className="text-lg font-black text-[#1e293b]">不分學期</h2>
            <p className="text-xs leading-5 text-muted">這些練習沒有學期資料，兩個學期都能看到。</p>
            {!ungradedHubs.length && !ungradedActivities.length && !vocabSets.length && (
              <EmptyState icon="⌁" title="目前沒有不分學期的練習" hint="管理員建立內容後，這裡會出現。" />
            )}
            {ungradedHubs.map((hub) => <HubCard key={hub.id} hub={hub} />)}
            {ungradedActivities.map((activity) => <ActivityCard key={activity.id} activity={activity} />)}
            {vocabSets.length > 0 && (
              <>
                <h3 className="pt-1 text-base font-black text-[#1e293b]">單字模擬考</h3>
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
              </>
            )}
          </section>
        </>
      )}
    </div>
  );
}

export default function QuestionBankPage() {
  return (
    <Suspense fallback={<div className="space-y-6"><Card><Skeleton lines={6} /></Card></div>}>
      <QuestionBankInner />
    </Suspense>
  );
}
