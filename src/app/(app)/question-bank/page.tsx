"use client";
import Link from "next/link";
import { Suspense } from "react";
import { useSearchParams } from "next/navigation";
import { Badge, Card, EmptyState, ErrorState, Skeleton } from "@/components/ui";
import { ZoneHeader } from "@/components/brand";
import { useApi } from "@/lib/api";
import { formatTaipeiDateTime } from "@/lib/date-time";
import { gradeLabel, type LevelHub } from "@/lib/level-map";
import {
  GRADE_CHOICES,
  SEMESTER_CHOICES,
  hubGradeMatchesOrUngraded,
  hubMatchesSection,
  hubMatchesSemester,
  hubSectionValue,
  hubSemesterValue,
  classifyMockHubs,
  isGsatHub,
  isMockHub,
  isWeisPaperHub,
  parseGradeParam,
  parseSemesterParam,
  SECTION_CHOICES,
  sectionLabel,
  semesterLabel,
  type GradeChoice,
  type SemesterChoice,
} from "@/lib/question-bank";

/**
 * 題庫大雜燴：Wei 給的英文試卷都在這裡選，先選年級、再選學期、再挑題目。
 * 只列真實資料：段考試卷（exam hubs）。段考衝刺已於 2026-12-14 移除
 * （Wei：現在根本就沒有段考衝刺的東西），不再列活動。
 * 英文專用（Wei 2026-12-12：整個網站都是英文為主，不會有其他科目的題目）：
 * 段考試卷只收 Wei 給的英文試卷（formalScope.subject === "英文"），由
 * /exam-hubs/available 在伺服器端濾掉，這裡再濾一次。
 * 單字已於 2026-12-12 隱藏，不再是題庫的資料來源。隱藏功能不列：
 * IELTS / TOEIC 專區（非管理員不可見）、每週小考、挑戰 PK、線上學習、
 * 公民段考試卷與非英文試卷。題庫不分科目——全部都是英文試卷。
 * 年級與學期一律來自資料本身的真實欄位（見 src/lib/question-bank.ts），絕不推測：
 * - 年級：段考試卷看 hub.grade／formalScope.grade。
 * - 學期：段考試卷看 formalScope.semester（1＝上學期，2＝下學期）。
 *   還沒有學期資料的段考試卷進「不分學期」區。
 * - 段：段考試卷再按 hub.examNumber 分一段／二段／三段（見 src/lib/question-bank.ts
 *   hubSectionValue：期末考＝三段，名字有「第幾次」就按那個次數）；認不得的進
 *   「未分類」區另列，絕不丟掉。
 * 年級／學期選擇用 ?grade=1&semester=1，可分享、可加書籤；不存設定，每次進來重新選。
 */

type HubsResponse = { hubs: LevelHub[] };
function HubCard({ hub }: { hub: LevelHub }) {
  return (
    <Link href={`/exam-hubs/${hub.id}`} prefetch={false} className="block">
      <Card title={hub.name}>
        <div className="flex flex-wrap items-center gap-2">
          <Badge tone="green">共 {hub.questionCount} 題</Badge>
          {hub.closeAt && <span className="text-xs text-muted">開放至 {formatTaipeiDateTime(hub.closeAt)}</span>}
        </div>
        <p className="mt-3 text-sm font-semibold text-[var(--mint-teal-dark)]">開始限時段考 →</p>
      </Card>
    </Link>
  );
}

function QuestionBankInner() {
  const params = useSearchParams();
  const grade = parseGradeParam(params.get("grade"));
  const semester = parseSemesterParam(params.get("semester"));
  // 題庫要看全部年級（Wei 2026-12-13）：/exam-hubs/available 預設只回學生
  // 自己的年級，那樣高二／高三的卡片永遠是 0。?grade=all 抓全部年級，
  // 年級／學期／段的分流在下面用題庫自己的規則做。
  const hubsApi = useApi<HubsResponse>("/exam-hubs/available?grade=all");
  const loading = hubsApi.loading;
  const error = hubsApi.error;
  // 段考試卷只收 Wei 給的英文試卷（伺服器端已濾過，這裡再濾一次）。
  const hubs = (hubsApi.data?.hubs ?? []).filter((hub) => isWeisPaperHub(hub));

  const reloadAll = () => { hubsApi.reload(); };
  const mockYears = classifyMockHubs(hubs);
  if (params.get("mock") === "1") {
    const mockYearParam = params.get("mockYear");
    const mockYear = mockYearParam ? Number(mockYearParam) : null;
    const yearGroup = mockYears.find((y) => y.year === mockYear);
    const mockRegion = params.get("mockRegion");
    const regionGroup = yearGroup?.regions.find((r) => r.region === mockRegion);
    const cardCls = "group block rounded-[28px] border-2 border-[#9a3412] bg-[#fff7ed] p-5 shadow-[0_4px_0_#9a3412] transition hover:-translate-y-0.5";
    return (
      <div className="zone-theme-question-bank space-y-6">
        <ZoneHeader zone="question-bank" kicker="StudyNova / Mock Exams" title="模擬考" subtitle="先選學年度，再選地區，最後選細分試卷。" />
        <div className="flex flex-wrap gap-2 text-sm font-bold">
          <Link href="/question-bank" className="rounded-full border-2 border-[#1e293b] bg-white px-4 py-2">← 題庫大雜燴</Link>
          {yearGroup && <Link href="/question-bank?mock=1" className="rounded-full border-2 border-[#9a3412] bg-white px-4 py-2">{yearGroup.year} 學年度</Link>}
          {regionGroup && <span className="rounded-full border-2 border-[#9a3412] bg-[#9a3412] px-4 py-2 text-white">{regionGroup.region}</span>}
        </div>
        {loading && <Card><Skeleton lines={6} /></Card>}
        {error && <ErrorState message={error} onRetry={reloadAll} />}
        {!loading && !error && mockYears.length === 0 && <EmptyState icon="⌁" title="模擬考尚未開放" hint="模擬考試卷匯入後會出現在這裡。" />}
        {!loading && !error && !yearGroup && mockYears.map((y) => (
          <Link key={String(y.year)} href={`/question-bank?mock=1&mockYear=${y.year ?? ""}`} className={cardCls}>
            <span className="block text-xl font-black text-[#7c2d12]">{y.year ? `${y.year} 學年度` : "學年度未標示"}</span>
            <span className="mt-1 block text-xs text-muted">{y.regions.map(r=>r.region).join("・")}・共 {y.hubs.length} 份</span>
          </Link>
        ))}
        {!loading && !error && yearGroup && !regionGroup && yearGroup.regions.map((r) => (
          <Link key={r.region} href={`/question-bank?mock=1&mockYear=${yearGroup.year}&mockRegion=${encodeURIComponent(r.region)}`} className={cardCls}>
            <span className="block text-xl font-black text-[#7c2d12]">{r.region}</span>
            <span className="mt-1 block text-xs text-muted">{r.subdivisions.map(x=>x.label).join("・")}・共 {r.hubs.length} 份</span>
          </Link>
        ))}
        {!loading && !error && regionGroup && regionGroup.subdivisions.map((sub) => (
          <section key={sub.label} className="space-y-2">
            <h3 className="text-sm font-black text-[#9a3412]">{sub.label}</h3>
            {sub.hubs.map((hub) => (
              <Link key={hub.id} href={`/exam-hubs/${hub.id}`} prefetch={false} className={cardCls}>
                <span className="block text-base font-black text-[#7c2d12]">{hub.name}</span>
                <span className="mt-1 block text-xs text-muted">共 {hub.questionCount} 題・限時 100 分鐘・自動計分滿分 {hub.targetScore ?? 72} 分</span>
              </Link>
            ))}
          </section>
        ))}
      </div>
    );
  }

  // 第一步：還沒選年級，先選年級。
  if (!grade) {
    const countForGrade = (g: GradeChoice) =>
      hubs.filter((hub) => !isMockHub(hub) && !isGsatHub(hub) && hubGradeMatchesOrUngraded(hub, g)).length;
    return (
      <div className="zone-theme-question-bank space-y-6">
        <ZoneHeader zone="question-bank" kicker="StudyNova / Question Bank" title="題庫大雜燴" subtitle="段考試卷再按一段、二段、三段分開列；學測歷屆與模擬考也在這裡。" />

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
                      <span className="block text-xl font-black text-[#1e293b]">{gradeLabel(g)}英文題庫</span>
                      <span className="mt-1 block text-xs text-muted">共 {countForGrade(g)} 個練習</span>
                    </span>
                    <span className="shrink-0 text-lg text-[#94A3B8] transition group-hover:translate-x-0.5 group-hover:text-[#0E9F8A]" aria-hidden="true">→</span>
                  </span>
                </Link>
              ))}
            </div>
            {/* 學測歷屆試題就在題庫裡（Wei 2026-12-14）：不另外占導覽列。
                按年份不分年級，任何年級都能做；數量是真的 hub 數，還沒匯入
                時也看得到入口，進去會誠實顯示尚未開放。 */}
            <Link
              href="/gsat"
              className="group block rounded-[28px] border-2 border-[#4338ca] bg-[#eef2ff] p-5 shadow-[0_4px_0_#4338ca] transition hover:-translate-y-0.5 focus:outline-none focus:ring-2 focus:ring-[#4338ca]/50"
            >
              <span className="flex items-center justify-between gap-3">
                <span>
                  <span className="block text-xl font-black text-[#3730a3]">學測歷屆試題</span>
                  <span className="mt-1 block text-xs leading-5 text-muted">
                    111–115 學測英文・聽力練習專區・不分年級
                    {hubs.some((hub) => isGsatHub(hub)) ? `・共 ${hubs.filter((hub) => isGsatHub(hub)).length} 份試卷` : ""}
                  </span>
                </span>
                <span className="shrink-0 text-lg text-[#94A3B8] transition group-hover:translate-x-0.5 group-hover:text-[#4338ca]" aria-hidden="true">→</span>
              </span>
            </Link>
            <Link href="/question-bank?mock=1" className="group block rounded-[28px] border-2 border-[#9a3412] bg-[#fff7ed] p-5 shadow-[0_4px_0_#9a3412] transition hover:-translate-y-0.5">
              <span className="block text-xl font-black text-[#7c2d12]">模擬考</span>
              <span className="mt-1 block text-xs leading-5 text-muted">先選學年度，再選地區與細分・不分年級・限時 100 分鐘{hubs.some(h=>isMockHub(h)) ? `・共 ${hubs.filter(h=>isMockHub(h)).length} 份試卷` : ""}</span>
            </Link>
            <p className="text-xs leading-5 text-muted">段考試卷只顯示該年級的內容；學測與模擬考不分年級。</p>
          </>
        )}
      </div>
    );
  }

  const gradeHubs = hubs.filter((hub) => hubGradeMatchesOrUngraded(hub, grade));

  // 第二步：選了年級、還沒選學期，先選學期。
  if (!semester) {
    const countForSemester = (s: SemesterChoice) =>
      gradeHubs.filter((hub) => hubMatchesSemester(hub, s)).length +
      gradeHubs.filter((hub) => hubSemesterValue(hub) === null).length;
    return (
      <div className="zone-theme-question-bank space-y-6">
        <ZoneHeader zone="question-bank" kicker="StudyNova / Question Bank" title={`${gradeLabel(grade)}英文題庫`} subtitle="再選學期：上學期、下學期。" />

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
                      <span className="block text-xl font-black text-[#1e293b]">{gradeLabel(grade)}{semesterLabel(s)}英文題庫</span>
                      <span className="mt-1 block text-xs text-muted">共 {countForSemester(s)} 個練習</span>
                    </span>
                    <span className="shrink-0 text-lg text-[#94A3B8] transition group-hover:translate-x-0.5 group-hover:text-[#0E9F8A]" aria-hidden="true">→</span>
                  </span>
                </Link>
              ))}
            </div>
            <p className="text-xs leading-5 text-muted">不分學期的練習（例如尚未標示學期的段考試卷）兩個學期都能看到。</p>
          </>
        )}
      </div>
    );
  }

  // 第三步：年級＋學期都選了，顯示該年級該學期的練習，加上不分學期區。
  const semesterHubs = gradeHubs.filter((hub) => hubMatchesSemester(hub, semester));
  const ungradedHubs = gradeHubs.filter((hub) => hubSemesterValue(hub) === null);
  const unsectionedHubs = semesterHubs.filter((hub) => hubSectionValue(hub) === null);
  const hasAnything = semesterHubs.length + ungradedHubs.length > 0;
  const gradeSemesterTitle = `${gradeLabel(grade)}${semesterLabel(semester)}`;

  return (
    <div className="zone-theme-question-bank space-y-6">
      <ZoneHeader zone="question-bank" kicker="StudyNova / Question Bank" title={`${gradeSemesterTitle}英文題庫`} subtitle="先選年級、再選學期、再挑題目。">
        {!loading && !error && (
          <p className="mt-2 text-xs font-semibold text-muted">
            共 {semesterHubs.length} 份段考試卷
          </p>
        )}
      </ZoneHeader>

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
          <section aria-label="段考試卷" className="space-y-3">
            <h2 className="text-lg font-black text-[#1e293b]">段考試卷</h2>
            {!semesterHubs.length && <EmptyState icon="⌁" title="這個學期目前沒有開放的段考試卷" hint="管理員開放符合這個年級與學期的段考試卷後，這裡會自動顯示。" />}
            {semesterHubs.length > 0 && (
              <>
                {SECTION_CHOICES.map((section) => {
                  const sectionHubs = semesterHubs.filter((hub) => hubMatchesSection(hub, section));
                  return (
                    <div key={section} className="space-y-3">
                      <h3 className="text-base font-black text-[#1e293b]">{sectionLabel(section)}</h3>
                      {!sectionHubs.length && (
                        <EmptyState icon="⌁" title={`${sectionLabel(section)}目前還沒有題目`} hint="管理員開放這個段的試卷後，這裡會自動顯示。" />
                      )}
                      {sectionHubs.map((hub) => <HubCard key={hub.id} hub={hub} />)}
                    </div>
                  );
                })}
                {unsectionedHubs.length > 0 && (
                  <div className="space-y-3">
                    <h3 className="text-base font-black text-[#1e293b]">未分類</h3>
                    <p className="text-xs leading-5 text-muted">這些試卷沒有標示是第幾段，先列在這裡，不會被藏起來。</p>
                    {unsectionedHubs.map((hub) => <HubCard key={hub.id} hub={hub} />)}
                  </div>
                )}
              </>
            )}
          </section>

          <section aria-label="不分學期" className="space-y-3">
            <h2 className="text-lg font-black text-[#1e293b]">不分學期</h2>
            <p className="text-xs leading-5 text-muted">這些練習沒有學期資料，兩個學期都能看到。</p>
            {!ungradedHubs.length && (
              <EmptyState icon="⌁" title="目前沒有不分學期的練習" hint="管理員建立內容後，這裡會出現。" />
            )}
            {ungradedHubs.map((hub) => <HubCard key={hub.id} hub={hub} />)}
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
