"use client";

import { useMemo, useState } from "react";
import { Badge, Button, Card, EmptyState, ErrorState, Input, Modal, Select, Skeleton, Stat } from "@/components/ui";
import { BarChart, DonutChart, LineChart } from "@/components/charts";
import { useApi } from "@/lib/api";
import { formatTaipeiDateTime } from "@/lib/date-time";

/**
 * 題庫分析 (Wei 2026-12-14): replaces the old 題庫管理. Pick one paper
 * from 題庫大雜燴 （段考 papers by grade/semester/段， GSAT years, GSAT
 * listening sets) and see its real analysis + 作答記錄. Data comes from
 * /admin/question-bank-analytics (examHubUsageLogs + listeningAttempts);
 * empty papers honestly show 尚無作答記錄.
 */

type Paper = {
  kind: "hub" | "listening"; id: string; title: string;
  category: "semester" | "gsat" | "listening"; categoryLabel: string;
  grade: number | null; semester: number | null; section: number | null; status: string;
  attempts: number; completions: number; uniqueStudents: number;
  averagePercent: number | null; lastAttemptAt: string | null;
};
type Summary = {
  attempts: number; completions: number; uniqueStudents: number;
  completionRate: number | null; averagePercent: number | null;
  highestPercent: number | null; lowestPercent: number | null;
  averageDurationSeconds: number | null;
  medianPercent: number | null; stdDevPercent: number | null;
  passRate: number | null; highScoreRate: number | null; abandoned: number;
  fastestSeconds: number | null; slowestSeconds: number | null;
  distribution: Array<{ label: string; count: number }>;
  timeDistribution: Array<{ label: string; count: number }>;
};
type Attempt = {
  attemptId: string; userId: string; grade: number | null; sessionId: string; studentName: string; novaId: string;
  status: "completed" | "started"; startedAt: string | null; completedAt: string | null;
  durationSeconds: number | null; score: number | null; total: number | null; percent: number | null;
};
type Detail = {
  paper: { kind: string; id: string; title: string; categoryLabel: string };
  summary: Summary;
  perQuestion: Array<{ number: number; type: string; topic: string; answered: number; correct: number; correctRate: number | null; discrimination: number | null; optionDistribution: Array<{ letter: string; count: number; isCorrect: boolean }> }>;
  attempts: Attempt[];
  students: Array<{ userId: string; studentName: string; novaId: string; grade: number | null; attempts: number; completions: number; averagePercent: number | null; bestPercent: number | null; averageDurationSeconds: number | null; lastAt: string | null; trend: number[] }>;
  gradeBreakdown: Array<{ label: string; attempts: number; averagePercent: number | null }>;
  typeBreakdown: Array<{ type: string; answered: number; correct: number; correctRate: number | null }>;
  hasPerQuestionData: boolean;
};
type AttemptDetail = {
  studentName: string; novaId: string; score: number | null; total: number | null; completedAt: string | null;
  questions?: Array<{ number: number; stem: string; studentAnswer: string; correctAnswer: string; correct: boolean; explanation: string }>;
  report?: {
    questions: Array<{ number: number; type: string; stem: string; answered: boolean; correct: boolean | null; studentAnswer: unknown; correctAnswer: string[]; explanation: string; hasDetailedExplanation: boolean }>;
    translations: Array<{ number: number; studentAnswer: string; referenceAnswer: string; score: number | null; maxPoints: number; reason: string | null }>;
    essays: Array<{ number: number; studentAnswer: string; rubric: string; maxPoints: number }>;
    attempt: { hasPerQuestion: boolean; combinedScore: number | null; combinedTotal: number | null };
  };
};

const CATEGORY_FILTERS = [
  { key: "all", label: "全部" },
  { key: "semester", label: "段考" },
  { key: "gsat", label: "學測歷屆" },
  { key: "listening", label: "學測聽力" },
] as const;

function durationLabel(seconds: number | null) {
  if (!seconds) return "—";
  const m = Math.floor(seconds / 60); const s = seconds % 60;
  return m ? `${m} 分 ${s} 秒` : `${s} 秒`;
}
function answerText(value: unknown): string {
  if (Array.isArray(value)) return value.join("、") || "（未作答）";
  const text = String(value ?? "").trim();
  return text || "（未作答）";
}

export default function QuestionBankAnalyticsPage() {
  const papersApi = useApi<{ papers: Paper[] }>("/admin/question-bank-analytics/papers");
  const [category, setCategory] = useState<string>("all");
  const [grade, setGrade] = useState<string>("all");
  const [semester, setSemester] = useState<string>("all");
  const [section, setSection] = useState<string>("all");
  const [year, setYear] = useState<string>("all");
  const [search, setSearch] = useState("");
  const [selected, setSelected] = useState<Paper | null>(null);
  const [attemptId, setAttemptId] = useState<string | null>(null);
  const [fromDate, setFromDate] = useState("");
  const [toDate, setToDate] = useState("");
  const [studentSearch, setStudentSearch] = useState("");
  const [exportFormat, setExportFormat] = useState("pdf");
  const [studentId, setStudentId] = useState<string | null>(null);

  // 年級／學期／段只適用段考；學測歷屆與聽力以年份區分（年份在試卷名稱裡，
  // 後端沒有獨立 year 欄位，從名稱擷取 1xx 學年度或 20xx 年）。
  const paperYear = (title: string) => title.match(/(?:^|[^0-9])(1[0-9]{2}|20[0-9]{2})(?:[^0-9]|$)/)?.[1] ?? null;
  const years = useMemo(() => [...new Set((papersApi.data?.papers ?? [])
    .filter((p) => p.category === category)
    .map((p) => paperYear(p.title)).filter((y): y is string => Boolean(y)))].sort().reverse(),
  [papersApi.data, category]);
  const papers = useMemo(() => (papersApi.data?.papers ?? []).filter((p) =>
    (category === "all" || p.category === category) &&
    (category !== "semester" || grade === "all" || p.grade === Number(grade)) &&
    (category !== "semester" || semester === "all" || p.semester === Number(semester)) &&
    (category !== "semester" || section === "all" || p.section === Number(section)) &&
    (category === "semester" || category === "all" || year === "all" || paperYear(p.title) === year) &&
    (!search.trim() || p.title.includes(search.trim())),
  ), [papersApi.data, category, grade, semester, section, year, search]);

  const filterQuery = new URLSearchParams({ ...(fromDate ? { from: fromDate } : {}), ...(toDate ? { to: toDate } : {}), ...(studentSearch.trim() ? { student: studentSearch.trim() } : {}) }).toString();
  const detailApi = useApi<Detail>(selected ? `/admin/question-bank-analytics/papers/${selected.kind}/${selected.id}${filterQuery ? `?${filterQuery}` : ""}` : null, [selected?.kind, selected?.id, filterQuery]);
  const studentApi = useApi<{ student: { displayName: string; novaId: string; grade: number | null }; summary: { attempts: number; completions: number; averagePercent: number | null; averageDurationSeconds: number | null; trend: Array<{ at: string; paperTitle: string; percent: number | null }> }; attempts: Array<{ attemptId: string; paperTitle: string; status: string; at: string; durationSeconds: number | null; score: number | null; total: number | null; percent: number | null }> }>(
    studentId ? `/admin/question-bank-analytics/students/${studentId}` : null, [studentId]);
  const attemptApi = useApi<AttemptDetail>(
    selected && attemptId ? `/admin/question-bank-analytics/papers/${selected.kind}/${selected.id}/attempts/${attemptId}` : null,
    [selected?.kind, selected?.id, attemptId],
  );
  const detail = detailApi.data;
  const hardest = useMemo(() => [...(detail?.perQuestion ?? [])].filter((q) => q.correctRate !== null).sort((a, b) => (a.correctRate ?? 100) - (b.correctRate ?? 100)).slice(0, 10), [detail]);

  function downloadReport() {
    if (!selected) return;
    window.location.assign(`/api/v1/admin/question-bank-analytics/papers/${selected.kind}/${selected.id}/export?format=${exportFormat}${filterQuery ? `&${filterQuery}` : ""}`);
  }

  return (
    <div className="space-y-4">
      <header>
        <h1 className="text-xl font-black sm:text-2xl">題庫分析</h1>
        <p className="mt-1 text-xs leading-5 text-muted sm:text-sm">選一份題庫大雜燴的試卷，看作答分析與作答記錄。數字都來自真實作答，沒有作答就誠實顯示尚無記錄。</p>
      </header>

      <div className="print:hidden"><Card title="選擇試卷" subtitle="段考（年級／學期／段）、學測歷屆、學測聽力都在這裡。">
        <div className="flex flex-wrap gap-2">
          {CATEGORY_FILTERS.map((f) => (
            <Button key={f.key} size="sm" variant={category === f.key ? "primary" : "outline"} onClick={() => { setCategory(f.key); setGrade("all"); setSemester("all"); setSection("all"); setYear("all"); }}>{f.label}</Button>
          ))}
        </div>
        <div className="mt-3 grid gap-2 sm:grid-cols-4">
          {category === "semester" && (<>
            <Select value={grade} onChange={(e) => setGrade(e.target.value)} aria-label="年級">
              <option value="all">全部年級</option><option value="1">高一</option><option value="2">高二</option><option value="3">高三</option>
            </Select>
            <Select value={semester} onChange={(e) => setSemester(e.target.value)} aria-label="學期">
              <option value="all">全部學期</option><option value="1">上學期</option><option value="2">下學期</option>
            </Select>
            <Select value={section} onChange={(e) => setSection(e.target.value)} aria-label="段">
              <option value="all">全部段別</option><option value="1">一段</option><option value="2">二段</option><option value="3">三段</option>
            </Select>
          </>)}
          {(category === "gsat" || category === "listening") && years.length > 0 && (
            <Select value={year} onChange={(e) => setYear(e.target.value)} aria-label="年份">
              <option value="all">全部年份</option>
              {years.map((y) => <option key={y} value={y}>{y} 年</option>)}
            </Select>
          )}
          <Input value={search} onChange={(e) => setSearch(e.target.value)} placeholder="搜尋試卷名稱" aria-label="搜尋試卷" />
        </div>
        {category === "all" && <p className="mt-2 text-xs text-muted">選「段考」可依年級／學期／段篩選；選「學測歷屆／學測聽力」可依年份篩選。</p>}
        {papersApi.loading && <Skeleton lines={4} />}
        {papersApi.error && <ErrorState message={papersApi.error} onRetry={papersApi.reload} />}
        {!papersApi.loading && !papersApi.error && !papers.length && (
          <EmptyState icon="⌁" title="沒有符合條件的試卷" hint="換個篩選條件，或先確認試卷已匯入題庫大雜燴。" />
        )}
        <div className="mt-3 grid gap-2 lg:grid-cols-2">
          {papers.map((paper) => (
            <button key={`${paper.kind}:${paper.id}`} type="button" onClick={() => { setSelected(paper); setAttemptId(null); }}
              className={`rounded-2xl border-2 p-3 text-left transition ${selected?.id === paper.id && selected?.kind === paper.kind ? "border-[#0E9F8A] bg-[#D9F2EE]" : "border-[var(--line)] bg-white hover:border-[#0E9F8A]/60"}`}>
              <span className="flex flex-wrap items-center gap-2">
                <Badge tone={paper.category === "listening" ? "cyan" : paper.category === "gsat" ? "violet" : "green"}>{paper.categoryLabel}</Badge>
                <span className="min-w-0 flex-1 truncate text-sm font-bold">{paper.title}</span>
              </span>
              <span className="mt-1 block text-xs text-muted">
                作答 {paper.attempts} 次・完成 {paper.completions} 次・{paper.uniqueStudents} 位學生
                {paper.averagePercent !== null ? `・平均 ${paper.averagePercent}%` : "・尚無完成記錄"}
                {paper.lastAttemptAt ? `・最近 ${formatTaipeiDateTime(paper.lastAttemptAt)}` : ""}
              </span>
            </button>
          ))}
        </div>
      </Card></div>

      {selected && (
        <>
          {detailApi.loading && <Card><Skeleton lines={6} /></Card>}
          {detailApi.error && <ErrorState message={detailApi.error} onRetry={detailApi.reload} />}
          {detail && (
            <>
              <Card title={`${detail.paper.title}・分析`} subtitle={detail.paper.categoryLabel}
                action={<span className="flex flex-wrap items-center gap-2 print:hidden">
                  <Select className="w-auto" value={exportFormat} onChange={(e) => setExportFormat(e.target.value)} aria-label="匯出格式">
                    <option value="pdf">PDF 報告</option><option value="xlsx">Excel (XLSX)</option><option value="csv">CSV 作答記錄</option>
                    <option value="docx">Word (DOCX)</option><option value="json">JSON</option><option value="md">Markdown</option><option value="txt">TXT</option>
                  </Select>
                  <Button size="sm" variant="outline" onClick={downloadReport}>下載報告</Button>
                  <Button size="sm" variant="outline" onClick={() => window.print()}>列印</Button>
                </span>}>
                {detail.summary.attempts === 0 ? (
                  <EmptyState icon="⌁" title="尚無作答記錄" hint="學生開始作答這份試卷後，這裡會出現分析與記錄。" />
                ) : (
                  <>
                    <div className="mb-3 grid gap-2 print:hidden sm:grid-cols-3">
                      <Input type="date" value={fromDate} onChange={(e) => setFromDate(e.target.value)} aria-label="開始日期" />
                      <Input type="date" value={toDate} onChange={(e) => setToDate(e.target.value)} aria-label="結束日期" />
                      <Input value={studentSearch} onChange={(e) => setStudentSearch(e.target.value)} placeholder="搜尋學生姓名或 NOVA ID" aria-label="搜尋學生" />
                    </div>
                    <div className="grid grid-cols-2 gap-2 sm:grid-cols-4">
                      <Stat label="作答次數" value={detail.summary.attempts} tone="cyan" />
                      <Stat label="完成次數" value={detail.summary.completions} />
                      <Stat label="作答學生" value={detail.summary.uniqueStudents} tone="violet" />
                      <Stat label="完成率" value={detail.summary.completionRate === null ? "—" : `${detail.summary.completionRate}%`} tone="gold" />
                      <Stat label="平均成績" value={detail.summary.averagePercent === null ? "—" : `${detail.summary.averagePercent}%`} />
                      <Stat label="最高成績" value={detail.summary.highestPercent === null ? "—" : `${detail.summary.highestPercent}%`} />
                      <Stat label="最低成績" value={detail.summary.lowestPercent === null ? "—" : `${detail.summary.lowestPercent}%`} />
                      <Stat label="平均用時" value={durationLabel(detail.summary.averageDurationSeconds)} />
                      <Stat label="中位數" value={detail.summary.medianPercent === null ? "—" : `${detail.summary.medianPercent}%`} />
                      <Stat label="標準差" value={detail.summary.stdDevPercent === null ? "資料不足" : detail.summary.stdDevPercent} />
                      <Stat label="及格率（60%+）" value={detail.summary.passRate === null ? "—" : `${detail.summary.passRate}%`} tone="cyan" />
                      <Stat label="高分率（80%+）" value={detail.summary.highScoreRate === null ? "—" : `${detail.summary.highScoreRate}%`} tone="gold" />
                      <Stat label="中途未完成" value={detail.summary.abandoned} />
                      <Stat label="最快完成" value={durationLabel(detail.summary.fastestSeconds)} />
                      <Stat label="最慢完成" value={durationLabel(detail.summary.slowestSeconds)} />
                    </div>
                    <div className="mt-4 grid gap-4 lg:grid-cols-2">
                      <div>
                        <p className="text-xs font-bold text-slate-500">成績分布（完成作答的百分比區間）</p>
                        <BarChart series={detail.summary.distribution.map((d) => ({ label: d.label, value: d.count }))} suffix=" 次" />
                        <p className="text-xs text-muted">{detail.summary.distribution.map((d) => `${d.label} 分：${d.count} 次`).join("・")}</p>
                      </div>
                      <div>
                        <p className="text-xs font-bold text-slate-500">最難題目（答對率最低）</p>
                        {!detail.hasPerQuestionData && <p className="mt-2 text-xs text-muted">這份試卷的作答還沒有逐題資料（早期作答未記錄逐題結果），無法計算逐題答對率。</p>}
                        {hardest.length > 0 && (
                          <div className="mt-2 space-y-1">
                            {hardest.map((q) => (
                              <div key={q.number} className="flex items-center justify-between gap-2 text-xs">
                                <span className="min-w-0 truncate">第 {q.number} 題{q.topic ? `・${q.topic}` : ""}</span>
                                <span className="shrink-0 text-muted">答對率 {q.correctRate}%（{q.correct}/{q.answered}）</span>
                              </div>
                            ))}
                          </div>
                        )}
                      </div>
                    </div>
                    <div className="mt-4 grid gap-4 lg:grid-cols-3">
                      <div>
                        <p className="text-xs font-bold text-slate-500">成績分布圓餅圖</p>
                        <DonutChart data={detail.summary.distribution.filter((d) => d.count > 0).map((d) => ({ label: `${d.label} 分`, value: d.count }))} />
                      </div>
                      <div>
                        <p className="text-xs font-bold text-slate-500">作答時間分布</p>
                        <BarChart series={detail.summary.timeDistribution.map((d) => ({ label: d.label, value: d.count }))} suffix=" 次" />
                        <p className="text-xs text-muted">{detail.summary.timeDistribution.map((d) => `${d.label}：${d.count} 次`).join("・")}</p>
                      </div>
                      <div>
                        <p className="text-xs font-bold text-slate-500">題型別答對率／年級別平均</p>
                        <div className="mt-2 space-y-1 text-xs">
                          {detail.typeBreakdown.map((row) => <p key={row.type}>{row.type || "未分類"}：答對率 {row.correctRate ?? "—"}%（{row.correct}/{row.answered}）</p>)}
                          {detail.gradeBreakdown.map((row) => <p key={row.label}>{row.label}：完成 {row.attempts} 次・平均 {row.averagePercent ?? "—"}%</p>)}
                          {!detail.typeBreakdown.length && !detail.gradeBreakdown.length && <p className="text-muted">尚無資料</p>}
                        </div>
                      </div>
                    </div>
                    {detail.perQuestion.length > 0 && (
                      <div className="mt-4">
                        <p className="text-xs font-bold text-slate-500">逐題答對率</p>
                        <div className="mt-2 flex flex-wrap gap-1.5">
                          {detail.perQuestion.map((q) => (
                            <span key={q.number} title={`第 ${q.number} 題：答對 ${q.correct}/${q.answered}`}
                              className={`rounded-lg px-2 py-1 text-[11px] font-semibold ${q.correctRate === null ? "bg-[#f1f5f9] text-muted" : q.correctRate >= 70 ? "bg-[#D9F2EE] text-[#0B3D36]" : q.correctRate >= 40 ? "bg-[#FEF3C7] text-[#92400e]" : "bg-[#FDECEC] text-[#991B1B]"}`}>
                              {q.number}・{q.correctRate === null ? "—" : `${q.correctRate}%`}
                            </span>
                          ))}
                        </div>
                      </div>
                    )}
                  </>
                )}
                    {detail.perQuestion.length > 0 && (
                      <div className="mt-4 overflow-x-auto">
                        <p className="text-xs font-bold text-slate-500">逐題分析表（鑑別度 D = 前 27% 高分組答對率 − 後 27% 低分組答對率；完成未滿 10 筆顯示資料不足。選項 * 為正確答案）</p>
                        <table className="mt-2 w-full min-w-[560px] text-left text-xs">
                          <thead><tr className="border-b border-[var(--line)] text-muted"><th className="py-1.5 pr-2">題號</th><th className="py-1.5 pr-2">答對率</th><th className="py-1.5 pr-2">答對/作答</th><th className="py-1.5 pr-2">鑑別度</th><th className="py-1.5">選項分布</th></tr></thead>
                          <tbody>
                            {detail.perQuestion.map((q) => (
                              <tr key={q.number} className="border-b border-[var(--line)]/60">
                                <td className="py-1.5 pr-2 font-semibold">{q.number}{q.topic ? `・${q.topic}` : ""}</td>
                                <td className="py-1.5 pr-2">{q.correctRate === null ? "—" : `${q.correctRate}%`}</td>
                                <td className="py-1.5 pr-2">{q.correct}/{q.answered}</td>
                                <td className="py-1.5 pr-2">{q.discrimination === null ? "資料不足" : q.discrimination}</td>
                                <td className="py-1.5">{q.optionDistribution.length ? q.optionDistribution.map((o) => `${o.letter}${o.isCorrect ? "*" : ""}:${o.count}`).join("　") : "無選項資料"}</td>
                              </tr>
                            ))}
                          </tbody>
                        </table>
                      </div>
                    )}
              </Card>

              <Card title="學生彙總" subtitle="點學生看他在全部試卷的作答趨勢。">
                {!detail.students.length && <EmptyState icon="⌁" title="尚無作答記錄" />}
                <div className="space-y-2">
                  {detail.students.map((st) => (
                    <button key={st.userId} type="button" onClick={() => setStudentId(st.userId)}
                      className="flex w-full flex-wrap items-center gap-x-3 gap-y-1 rounded-xl border border-[var(--line)] bg-white px-3 py-2.5 text-left text-sm transition hover:border-[#0E9F8A]/60">
                      <span className="font-bold">{st.studentName}</span>
                      <span className="text-xs text-muted">{st.novaId}{st.grade ? `・高${["一", "二", "三"][st.grade - 1] ?? st.grade}` : ""}</span>
                      <span className="ml-auto text-xs">作答 {st.attempts}・完成 {st.completions}・平均 {st.averagePercent ?? "—"}%・最佳 {st.bestPercent ?? "—"}%・平均用時 {durationLabel(st.averageDurationSeconds)}</span>
                    </button>
                  ))}
                </div>
              </Card>

              <Card title="作答記錄" subtitle="點一筆看逐題明細。只有管理員看得到學生姓名與記錄。">
                {!detail.attempts.length && <EmptyState icon="⌁" title="尚無作答記錄" />}
                <div className="space-y-2">
                  {detail.attempts.map((a) => (
                    <button key={a.attemptId} type="button" disabled={a.status !== "completed"} onClick={() => setAttemptId(a.attemptId)}
                      className="flex w-full flex-wrap items-center gap-x-3 gap-y-1 rounded-xl border border-[var(--line)] bg-white px-3 py-2.5 text-left text-sm transition enabled:hover:border-[#0E9F8A]/60 disabled:opacity-60">
                      <span className="font-bold">{a.studentName}</span>
                      <span className="text-xs text-muted">{a.novaId}</span>
                      <Badge tone={a.status === "completed" ? "green" : "gold"}>{a.status === "completed" ? "已完成" : "作答中"}</Badge>
                      <span className="text-xs text-muted">{a.completedAt ? formatTaipeiDateTime(a.completedAt) : a.startedAt ? formatTaipeiDateTime(a.startedAt) : "—"}</span>
                      <span className="ml-auto text-xs font-semibold">
                        {a.score !== null && a.total !== null ? `${a.score}/${a.total} 分${a.percent !== null ? `（${a.percent}%）` : ""}` : "—"}
                        {a.durationSeconds ? `・${durationLabel(a.durationSeconds)}` : ""}
                      </span>
                    </button>
                  ))}
                </div>
              </Card>
            </>
          )}
        </>
      )}

      <Modal open={Boolean(studentId)} onClose={() => setStudentId(null)} title="學生作答總覽" wide>
        {studentApi.loading && <Skeleton lines={5} />}
        {studentApi.error && <ErrorState message={studentApi.error} onRetry={studentApi.reload} />}
        {studentApi.data && (
          <div className="space-y-3">
            <p className="text-sm"><b>{studentApi.data.student.displayName}</b>（{studentApi.data.student.novaId}）・作答 {studentApi.data.summary.attempts} 次・完成 {studentApi.data.summary.completions} 次・平均 {studentApi.data.summary.averagePercent ?? "—"}%・平均用時 {durationLabel(studentApi.data.summary.averageDurationSeconds)}</p>
            {studentApi.data.summary.trend.length > 1 && (
              <div>
                <p className="text-xs font-bold text-slate-500">成績趨勢（依完成時間）</p>
                <LineChart series={studentApi.data.summary.trend.map((point) => ({ label: formatTaipeiDateTime(point.at), value: point.percent ?? 0 }))} suffix="%" />
                <p className="text-xs text-muted">{studentApi.data.summary.trend.map((point) => `${point.paperTitle} ${point.percent ?? "—"}%`).join(" → ")}</p>
              </div>
            )}
            <div className="space-y-1.5">
              {studentApi.data.attempts.map((a) => (
                <p key={a.attemptId} className="rounded-lg border border-[var(--line)] px-3 py-2 text-xs">
                  {a.paperTitle}・{a.status === "completed" ? "已完成" : "作答中"}・{formatTaipeiDateTime(a.at)}・{a.score ?? "—"}/{a.total ?? "—"} 分{a.percent !== null ? `（${a.percent}%）` : ""}{a.durationSeconds ? `・${durationLabel(a.durationSeconds)}` : ""}
                </p>
              ))}
              {!studentApi.data.attempts.length && <p className="text-xs text-muted">尚無作答記錄</p>}
            </div>
          </div>
        )}
      </Modal>

      <Modal open={Boolean(attemptId)} onClose={() => setAttemptId(null)} title="作答明細" wide>
        {attemptApi.loading && <Skeleton lines={6} />}
        {attemptApi.error && <ErrorState message={attemptApi.error} onRetry={attemptApi.reload} />}
        {attemptApi.data && (
          <div className="space-y-3">
            <p className="text-sm">
              <b>{attemptApi.data.studentName}</b>（{attemptApi.data.novaId}）
              {attemptApi.data.score !== null && attemptApi.data.total !== null ? `・${attemptApi.data.score}/${attemptApi.data.total} 分` : ""}
              {attemptApi.data.completedAt ? `・${formatTaipeiDateTime(attemptApi.data.completedAt)}` : ""}
            </p>
            {attemptApi.data.questions?.map((q) => (
              <div key={q.number} className={`rounded-xl border p-3 text-sm ${q.correct ? "border-[#0E9F8A]/40 bg-[#F4FAF9]" : "border-rose-200 bg-[#FFF7F7]"}`}>
                <p className="font-semibold">第 {q.number} 題 {q.correct ? "✓ 答對" : "✗ 答錯"}</p>
                <p className="mt-1 whitespace-pre-wrap text-xs leading-5">{q.stem}</p>
                <p className="mt-1 text-xs">學生答案：{q.studentAnswer || "（未作答）"}・正確答案：{q.correctAnswer}</p>
                {q.explanation && <p className="mt-1 text-xs text-muted">{q.explanation}</p>}
              </div>
            ))}
            {attemptApi.data.report && !attemptApi.data.report.attempt.hasPerQuestion && (
              <p className="text-xs text-muted">這筆早期作答沒有逐題資料，只能看到總分。</p>
            )}
            {attemptApi.data.report?.questions.map((q) => (
              <div key={q.number} className={`rounded-xl border p-3 text-sm ${q.correct === null ? "border-[var(--line)] bg-white" : q.correct ? "border-[#0E9F8A]/40 bg-[#F4FAF9]" : "border-rose-200 bg-[#FFF7F7]"}`}>
                <p className="font-semibold">第 {q.number} 題 {q.correct === null ? "（不自動計分）" : q.correct ? "✓ 答對" : "✗ 答錯"}</p>
                <p className="mt-1 whitespace-pre-wrap text-xs leading-5">{q.stem}</p>
                <p className="mt-1 text-xs">學生答案：{answerText(q.studentAnswer)}・正確答案：{q.correctAnswer.join("、") || "—"}</p>
                {q.explanation && <p className="mt-1 text-xs text-muted">{q.hasDetailedExplanation ? q.explanation : "尚無詳細解析"}</p>}
              </div>
            ))}
            {attemptApi.data.report?.translations.map((tr) => (
              <div key={tr.number} className="rounded-xl border border-[var(--line)] bg-white p-3 text-sm">
                <p className="font-semibold">第 {tr.number} 題・翻譯{tr.score !== null ? `・${tr.score}/${tr.maxPoints} 分` : "・未評分"}</p>
                <p className="mt-1 whitespace-pre-wrap text-xs leading-5">學生翻譯：{tr.studentAnswer || "（未作答）"}</p>
                <p className="mt-1 whitespace-pre-wrap text-xs leading-5 text-muted">參考答案：{tr.referenceAnswer}</p>
                {tr.reason && <p className="mt-1 text-xs text-muted">{tr.reason}</p>}
              </div>
            ))}
            {attemptApi.data.report?.essays.map((es) => (
              <div key={es.number} className="rounded-xl border border-[var(--line)] bg-white p-3 text-sm">
                <p className="font-semibold">第 {es.number} 題・作文（滿分 {es.maxPoints}，不自動計分）</p>
                <p className="mt-1 whitespace-pre-wrap text-xs leading-5">{es.studentAnswer || "（未作答）"}</p>
                {es.rubric && <p className="mt-1 whitespace-pre-wrap text-xs leading-5 text-muted">評分標準：{es.rubric}</p>}
              </div>
            ))}
          </div>
        )}
      </Modal>
    </div>
  );
}
