// Per-attempt learning report page (Wei 2026-12-13): after finishing a
// timed exam, the student sees this report — overall score, per-type
// accuracy charts, weakness analysis, highlights, and per-question 錯題
// 檢討 with 詳解 — and can export it as images (PNG cards), PDF, MD or
// TXT. Everything shown comes from the student's real attempt data.
"use client";

import { useParams, useSearchParams } from "next/navigation";
import { Suspense, useMemo, useState } from "react";
import { BarChart, DonutChart } from "@/components/charts";
import { Button, Card } from "@/components/ui";
import { useApi } from "@/lib/api";
import { formatTaipeiDateTime } from "@/lib/date-time";
import type { LearningReport } from "@/server/learning-report";

type AttemptRow = {
  sessionId: string;
  startedAt: string | null;
  completedAt: string | null;
  durationSeconds: number;
  score: number | null;
  total: number | null;
};

const TYPE_LABELS: Record<string, string> = {
  single: "單選題",
  multiple: "多選題",
  fill: "填空題",
  truefalse: "是非題",
  short: "簡答題",
  reading: "閱讀題",
  translation: "翻譯題",
  essay: "作文",
};

function formatAnswer(value: string | string[] | undefined): string {
  if (Array.isArray(value)) return value.filter(Boolean).join("、") || "未作答";
  return value && value.trim() ? value : "未作答";
}

function exportUrl(hubId: string, sessionId: string, format: string, card?: string): string {
  const params = new URLSearchParams({ format });
  if (card) params.set("card", card);
  return `/api/v1/exam-hubs/${hubId}/my-attempt/${sessionId}/report/export?${params.toString()}`;
}

// useSearchParams needs a Suspense boundary (repo convention, e.g.
// question-bank/page.tsx) so the page still prerenders at build time.
export default function LearningReportPage() {
  return (
    <Suspense fallback={<p className="py-10 text-center text-sm text-muted">載入學習報表中…</p>}>
      <LearningReportContent />
    </Suspense>
  );
}

function LearningReportContent() {
  const params = useParams<{ id: string }>();
  const searchParams = useSearchParams();
  const sessionId = searchParams.get("session") ?? "";
  const api = useApi<{ report: LearningReport }>(sessionId ? `/exam-hubs/${params.id}/my-attempt/${sessionId}/report` : null);
  const attemptsApi = useApi<{ attempts: AttemptRow[] }>(`/exam-hubs/${params.id}/my-attempts`);
  const [showAllWrong, setShowAllWrong] = useState(false);
  const report = api.data?.report ?? null;

  // Image-card keys (same set the server renders): overview, charts,
  // weakness, one card per 3 wrong questions, highlights.
  const cardKeys = useMemo(() => {
    if (!report) return [];
    const keys = ["overview", "charts", "weakness"];
    const wrongChunks = Math.max(1, Math.ceil(report.wrongQuestions.length / 3));
    for (let i = 1; i <= wrongChunks; i += 1) keys.push(`wrong-${i}`);
    keys.push("highlights");
    return keys;
  }, [report]);

  if (!sessionId) {
    return (
      <div className="space-y-4">
        <h1 className="text-2xl font-black">學習報表</h1>
        <Card title="沒有指定作答紀錄">
          <p className="text-sm leading-7 text-muted">請從限時段考的結果頁點「查看學習報表」進入，或從下方的作答紀錄選擇一次作答。</p>
          {attemptsApi.data && attemptsApi.data.attempts.length > 0 && (
            <ul className="mt-4 space-y-2">
              {attemptsApi.data.attempts.map((attempt) => (
                <li key={attempt.sessionId}>
                  <Button variant="outline" size="sm" onClick={() => { window.location.assign(`/exam-hubs/${params.id}/report?session=${attempt.sessionId}`); }}>
                    {attempt.completedAt ? formatTaipeiDateTime(attempt.completedAt) : "未完成"} · {attempt.score !== null && attempt.total !== null ? `${attempt.score}/${attempt.total} 分` : "未計分"}
                  </Button>
                </li>
              ))}
            </ul>
          )}
        </Card>
      </div>
    );
  }

  if (api.loading) return <p className="py-10 text-center text-sm text-muted">載入學習報表中…</p>;
  if (api.error || !report) {
    return (
      <div className="space-y-4">
        <h1 className="text-2xl font-black">學習報表</h1>
        <Card title="載入失敗">
          <p className="text-sm leading-7 text-muted">{api.error ?? "找不到這次作答的學習報表。"}</p>
        </Card>
      </div>
    );
  }

  const attempt = report.attempt;
  const totals = report.totals;
  const wrongVisible = showAllWrong ? report.wrongQuestions : report.wrongQuestions.slice(0, 10);

  return (
    <div className="space-y-4">
      <div>
        <h1 className="text-2xl font-black">學習報表</h1>
        <p className="mt-1 text-sm text-muted">
          {report.hub.name} · {report.student.displayName} · {report.student.gradeLabel}
          {attempt.completedAt ? ` · ${formatTaipeiDateTime(attempt.completedAt)}` : ""}
        </p>
      </div>

      <Card title="成績總覽">
        <div className="flex flex-wrap items-end gap-4">
          <p className="text-4xl font-black tabular-nums text-[#92400e]">
            {attempt.percentage !== null ? `${attempt.percentage}%` : "未計分"}
          </p>
          <p className="text-sm text-muted">
            {attempt.score !== null && attempt.total !== null ? `自動計分 ${attempt.score} / ${attempt.total} 分` : "未計分"}
            {attempt.combinedScore !== null && attempt.combinedTotal !== null ? `；含翻譯合計 ${attempt.combinedScore} / ${attempt.combinedTotal} 分` : ""}
          </p>
        </div>
        <div className="mt-4 grid grid-cols-2 gap-2 sm:grid-cols-4">
          <div className="rounded-2xl bg-[var(--mint-teal-soft)] px-3 py-2"><p className="text-xl font-black tabular-nums">{totals.correctCount}</p><p className="text-xs text-muted">答對題數</p></div>
          <div className="rounded-2xl bg-red-50 px-3 py-2"><p className="text-xl font-black tabular-nums">{totals.wrongCount}</p><p className="text-xs text-muted">答錯題數</p></div>
          <div className="rounded-2xl bg-slate-100 px-3 py-2"><p className="text-xl font-black tabular-nums">{totals.unansweredCount}</p><p className="text-xs text-muted">未作答</p></div>
          <div className="rounded-2xl bg-[var(--mint-teal-soft)] px-3 py-2"><p className="text-xl font-black tabular-nums">{Math.floor(attempt.durationSeconds / 60)}:{String(attempt.durationSeconds % 60).padStart(2, "0")}</p><p className="text-xs text-muted">用時（分:秒）</p></div>
        </div>
        {!attempt.hasPerQuestion && (
          <p className="mt-3 rounded-xl bg-amber-50 px-3 py-2 text-sm leading-7 text-[#92400e]">這次作答沒有記錄逐題結果，弱點分析與錯題列表以下不包含個人作答對照；下次作答後會自動產生。</p>
        )}
      </Card>

      <Card title="圖表分析" subtitle="圖表都用這次作答的真實數據畫成">
        <div className="space-y-6">
          <div>
            <p className="text-sm font-bold">各題型正確率</p>
            {report.charts.perTypeAccuracy.length > 0 ? (
              <>
                <BarChart series={report.charts.perTypeAccuracy.map((item) => ({ label: item.label, value: item.value }))} suffix="%" />
                <p className="mt-2 text-xs leading-6 text-muted">柱狀圖是各題型的正確率，越高代表該題型越拿手。題數不到 3 題的題型不列入弱點判斷。</p>
              </>
            ) : (
              <p className="py-6 text-center text-xs text-muted">資料不足，無法畫出各題型正確率圖表。</p>
            )}
          </div>
          <div>
            <p className="text-sm font-bold">作答結果分布</p>
            <DonutChart data={report.charts.outcomeSplit} />
            <p className="mt-2 text-xs leading-6 text-muted">圓餅圖是整份試卷的作答結果分布：答對 {totals.correctCount} 題、答錯 {totals.wrongCount} 題、未作答 {totals.unansweredCount} 題。</p>
          </div>
          <div>
            <p className="text-sm font-bold">各題型答對 / 題數</p>
            <ul className="mt-2 space-y-2">
              {report.breakdown.map((item) => (
                <li key={item.type} className="flex flex-wrap items-center gap-2 text-sm">
                  <span className="w-20 font-semibold">{item.label}</span>
                  <span className="h-3 flex-1 overflow-hidden rounded-full bg-slate-100">
                    <span className="block h-full rounded-full bg-[var(--mint-teal)]" style={{ width: `${item.accuracy ?? 0}%` }} />
                  </span>
                  <span className="tabular-nums text-muted">{item.correct}/{item.count} 題 · {item.accuracy === null ? "—" : `${item.accuracy}%`}</span>
                </li>
              ))}
            </ul>
          </div>
        </div>
      </Card>

      <Card title="弱點分析">
        {report.weakness.length > 0 ? (
          <div className="space-y-3">
            <p className="text-sm leading-7 text-muted">橫條越短，代表該部分的正確率越低、越需要加強（只列出作答 3 題以上、正確率不到六成的部分）。</p>
            {report.weakness.map((item) => (
              <div key={`${item.kind}-${item.label}`} className="flex flex-wrap items-center gap-2 text-sm">
                <span className="w-28 font-semibold">{item.label}</span>
                <span className="h-3 flex-1 overflow-hidden rounded-full bg-slate-100">
                  <span className="block h-full rounded-full bg-[#f2a541]" style={{ width: `${item.accuracy}%` }} />
                </span>
                <span className="tabular-nums font-bold">{item.accuracy}%</span>
                <span className="text-xs text-muted">{item.correct}/{item.count} 題</span>
              </div>
            ))}
          </div>
        ) : (
          <p className="text-sm leading-7 text-muted">{report.weaknessNote ?? "無法分析弱點。"}</p>
        )}
      </Card>

      <Card title="精華重點">
        {report.highlights.length > 0 ? (
          <ul className="list-disc space-y-2 pl-5 text-sm leading-7">
            {report.highlights.map((highlight, index) => (
              <li key={index} className="break-words">{highlight}</li>
            ))}
          </ul>
        ) : (
          <p className="text-sm leading-7 text-muted">這次作答的資料較少，暫時沒有重點可以整理；多做幾份試卷後，這裡會出現你的強項與弱點。</p>
        )}
      </Card>

      <Card title={`錯題檢討（${report.wrongQuestions.length} 題）`} subtitle="每題的作答、正確答案與詳解">
        {report.wrongQuestions.length === 0 ? (
          <p className="text-sm leading-7 text-muted">這次沒有答錯的題目，表現非常好。</p>
        ) : (
          <div className="space-y-4">
            {wrongVisible.map((item) => (
              <div key={item.questionId} className="rounded-2xl border border-[var(--mint-line)] p-4">
                <div className="flex flex-wrap items-center gap-2">
                  <p className="text-sm font-bold">第 {item.number} 題 · {TYPE_LABELS[item.type] ?? item.type}</p>
                  {item.isFreePoint && <span className="rounded-full bg-amber-50 px-2 py-0.5 text-xs font-bold text-[#92400e]">此題送分</span>}
                </div>
                <p className="mt-2 whitespace-pre-wrap break-words text-sm leading-7">{item.stem}</p>
                <div className="mt-3 space-y-1 text-sm leading-7">
                  <p><span className="text-xs font-bold text-muted">你的答案：</span><span className="font-semibold text-[#b91c1c]">{formatAnswer(item.studentAnswer)}</span></p>
                  <p><span className="text-xs font-bold text-muted">正確答案：</span><span className="font-semibold">{item.blankAnswers ? item.blankAnswers.map((answers) => answers.join(" 或 ")).join("；") : formatAnswer(item.correctAnswer)}</span></p>
                </div>
                <div className="mt-3">
                  <p className="text-xs font-bold text-muted">詳解</p>
                  {item.hasDetailedExplanation ? (
                    <p className="mt-1 whitespace-pre-wrap break-words text-sm leading-7">{item.explanation}</p>
                  ) : item.explanation.trim() ? (
                    <p className="mt-1 whitespace-pre-wrap break-words text-sm leading-7">{item.explanation}</p>
                  ) : (
                    <p className="mt-1 text-sm leading-7 text-muted">尚無詳細解析</p>
                  )}
                </div>
              </div>
            ))}
            {report.wrongQuestions.length > 10 && (
              <Button variant="outline" onClick={() => setShowAllWrong((value) => !value)}>
                {showAllWrong ? "收起" : `查看全部 ${report.wrongQuestions.length} 題`}
              </Button>
            )}
          </div>
        )}
      </Card>

      {report.translations.length > 0 && (
        <Card title="翻譯題">
          <div className="space-y-4">
            {report.translations.map((item) => (
              <div key={item.questionId} className="rounded-2xl border border-[var(--mint-line)] p-4">
                <p className="text-sm font-bold">第 {item.number} 題（{item.maxPoints} 分）</p>
                <p className="mt-2 text-sm leading-7"><span className="text-xs font-bold text-muted">你的翻譯：</span>{item.studentAnswer || "未作答"}</p>
                <p className="mt-1 text-sm leading-7"><span className="text-xs font-bold text-muted">官方答案：</span>{item.referenceAnswer || "（無）"}</p>
                {item.status === "judged" && item.score !== null ? (
                  <p className="mt-1 text-sm leading-7"><span className="text-xs font-bold text-muted">評分：</span>{item.score} / {item.maxPoints} 分{item.reason ? `；${item.reason}` : ""}</p>
                ) : (
                  <p className="mt-1 text-sm leading-7 text-muted">未評分，請自行對照官方答案。</p>
                )}
              </div>
            ))}
          </div>
        </Card>
      )}

      {report.essays.length > 0 && (
        <Card title="作文">
          <div className="space-y-4">
            {report.essays.map((item) => (
              <div key={item.questionId} className="rounded-2xl border border-[var(--mint-line)] p-4">
                <p className="text-sm font-bold">第 {item.number} 題（{item.maxPoints} 分）</p>
                <p className="mt-2 whitespace-pre-wrap break-words text-sm leading-7">{item.studentAnswer || "（未作答）"}</p>
                {item.rubric && <p className="mt-2 text-sm leading-7 text-muted">評分標準：{item.rubric}</p>}
              </div>
            ))}
          </div>
        </Card>
      )}

      <Card title="下載 / 分享報表" subtitle="圖片版是直式分享卡，每張都有 LOGO；內容多會自動拆成多張">
        <div className="flex flex-wrap gap-2">
          <Button size="sm" onClick={() => window.location.assign(exportUrl(params.id, sessionId, "png"))}>下載圖片（全部卡片 ZIP）</Button>
          <Button size="sm" variant="outline" onClick={() => window.location.assign(exportUrl(params.id, sessionId, "pdf"))}>下載 PDF</Button>
          <Button size="sm" variant="outline" onClick={() => window.location.assign(exportUrl(params.id, sessionId, "md"))}>下載 Markdown</Button>
          <Button size="sm" variant="outline" onClick={() => window.location.assign(exportUrl(params.id, sessionId, "txt"))}>下載 TXT</Button>
        </div>
        <p className="mt-3 text-xs font-bold text-muted">單張圖片</p>
        <div className="mt-2 flex flex-wrap gap-2">
          {cardKeys.map((key) => (
            <Button key={key} size="sm" variant="outline" onClick={() => window.location.assign(exportUrl(params.id, sessionId, "png", key))}>
              {key === "overview" ? "總覽" : key === "charts" ? "圖表分析" : key === "weakness" ? "弱點分析" : key === "highlights" ? "精華重點" : `錯題 ${key.replace("wrong-", "")}`}
            </Button>
          ))}
        </div>
      </Card>

      {attemptsApi.data && attemptsApi.data.attempts.length > 1 && (
        <Card title="這份試卷的其他作答紀錄">
          <ul className="space-y-2">
            {attemptsApi.data.attempts.filter((attemptRow) => attemptRow.sessionId !== sessionId).map((attemptRow) => (
              <li key={attemptRow.sessionId}>
                <Button variant="outline" size="sm" onClick={() => { window.location.assign(`/exam-hubs/${params.id}/report?session=${attemptRow.sessionId}`); }}>
                  {attemptRow.completedAt ? formatTaipeiDateTime(attemptRow.completedAt) : "未完成"} · {attemptRow.score !== null && attemptRow.total !== null ? `${attemptRow.score}/${attemptRow.total} 分` : "未計分"}
                </Button>
              </li>
            ))}
          </ul>
        </Card>
      )}
    </div>
  );
}
