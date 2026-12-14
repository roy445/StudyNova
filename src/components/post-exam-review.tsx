"use client";
// Shared post-exam 逐題檢討 (Wei 2026-12-14): used by the timed-exam
// result page and the learning-report page so 解析/評語 look and read the
// same on both. 解析 source is always labelled （官方詳解 / AI生成 /
// 尚無詳細解析）; 評語 is per-student. Generation is an explicit tap with
// the quota cost stated up front — nothing is charged by viewing.

import { useState } from "react";
import { Badge, Button, Card } from "@/components/ui";
import type { ExplanationSource } from "@/lib/explanation-source";

export type PostExamReviewItem = {
  questionId: string;
  number: number;
  type: string;
  topic?: string;
  stem: string;
  answered: boolean;
  correct: boolean | null;
  earnedPoints: number;
  points: number;
  studentAnswer: string | string[];
  correctAnswer: string[];
  blankAnswers?: string[][];
  isFreePoint?: boolean;
  explanation: string;
  explanationSource: ExplanationSource;
  comment: string | null;
  /** Set when AI 解析 cannot be generated reliably (e.g. image-only). */
  analysisUnavailable?: string | null;
};

export type PostExamQuota = {
  limit: number;
  remaining: number;
  unlimited: boolean;
} | null;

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

function formatReviewAnswer(value: string | string[] | undefined): string {
  if (Array.isArray(value)) return value.filter(Boolean).join("、") || "未作答";
  return value && value.trim() ? value : "未作答";
}

export function postExamPendingCount(items: PostExamReviewItem[]): number {
  return items.filter(
    (item) =>
      !item.analysisUnavailable &&
      (!item.comment || item.explanationSource === "none"),
  ).length;
}

function quotaNote(quota: PostExamQuota, pending: number): string {
  const batch = Math.min(pending, 16);
  const base = `每批最多 16 題（錯題與未作答優先），使用 1 次 AI 解題額度、不扣 Nova；已產生的解析與評語會保存，再看不重複扣額度。`;
  if (!quota) return `${base}這次會產生 ${batch} 題。`;
  if (quota.unlimited) return `${base}你目前的 AI 解題額度不限次數。這次會產生 ${batch} 題。`;
  return `${base}今日 AI 解題額度剩 ${quota.remaining} / ${quota.limit} 次。這次會產生 ${batch} 題。`;
}

export function PostExamReviewSection({
  items,
  title = "逐題檢討",
  subtitle = "每題的作答、正確答案、解析與評語",
  quota,
  generating,
  notice,
  onGenerate,
  wrongOnlyNote,
}: {
  items: PostExamReviewItem[];
  title?: string;
  subtitle?: string;
  quota: PostExamQuota;
  generating: boolean;
  notice: string | null;
  onGenerate: () => void;
  wrongOnlyNote?: string;
}) {
  const [showAll, setShowAll] = useState(false);
  if (!items.length) return null;
  const wrongFirst = [...items].sort(
    (a, b) => Number(a.correct === true) - Number(b.correct === true) || a.number - b.number,
  );
  const visible = showAll ? wrongFirst : wrongFirst.slice(0, 10);
  const pending = postExamPendingCount(items);
  const quotaExhausted = Boolean(quota && !quota.unlimited && quota.remaining <= 0);

  return (
    <Card title={title} subtitle={subtitle}>
      <div className="space-y-4">
        {pending > 0 ? (
          <div className="rounded-2xl border border-[var(--mint-line)] bg-[var(--mint-teal-soft)] p-4">
            <p className="text-sm font-bold">還有 {pending} 題沒有解析或評語</p>
            <p className="mt-1 text-xs leading-6 text-muted">
              沒有官方詳解的題目會由 AI 產生解析，並標示「AI生成」；評語是針對你這次作答寫的。{quotaNote(quota, pending)}
            </p>
            <Button
              className="mt-3"
              loading={generating}
              disabled={generating || quotaExhausted}
              onClick={onGenerate}
            >
              {generating
                ? "AI 解析與評語產生中…"
                : quotaExhausted
                  ? "今日 AI 解題額度已用完"
                  : "產生 AI 解析與評語"}
            </Button>
            {quotaExhausted && (
              <p className="mt-2 text-xs leading-6 text-muted">額度明天重置；已產生的解析與評語仍可查看。</p>
            )}
          </div>
        ) : (
          <p className="text-xs leading-6 text-muted">
            解析與評語都已產生並保存。標示「AI生成」的解析不是官方詳解，請對照正確答案閱讀。
          </p>
        )}
        {notice && (
          <p role="status" className="rounded-xl bg-amber-50 px-3 py-2 text-sm leading-7 text-[#92400e]">
            {notice}
          </p>
        )}
        {wrongOnlyNote && <p className="text-xs leading-6 text-muted">{wrongOnlyNote}</p>}

        {visible.map((item) => (
          <div key={item.questionId} className="rounded-2xl border border-[var(--mint-line)] p-4">
            <div className="flex flex-wrap items-center gap-2">
              <p className="text-sm font-bold">第 {item.number} 題 · {TYPE_LABELS[item.type] ?? item.type}</p>
              <span className={`rounded-full px-2 py-0.5 text-xs font-bold ${item.correct === true ? "bg-[var(--mint-teal-soft)] text-[#0b6e5d]" : item.answered ? "bg-red-50 text-[#b91c1c]" : "bg-slate-100 text-muted"}`}>
                {item.correct === true ? `答對（${item.earnedPoints}/${item.points} 分）` : item.answered ? `答錯（${item.earnedPoints}/${item.points} 分）` : `未作答（0/${item.points} 分）`}
              </span>
              {item.isFreePoint && <span className="rounded-full bg-amber-50 px-2 py-0.5 text-xs font-bold text-[#92400e]">此題送分</span>}
            </div>
            <p className="mt-2 whitespace-pre-wrap break-words text-sm leading-7">{item.stem}</p>
            <div className="mt-3 space-y-1 text-sm leading-7">
              <p><span className="text-xs font-bold text-muted">你的答案：</span><span className={item.correct === true ? "" : "font-semibold text-[#b91c1c]"}>{formatReviewAnswer(item.studentAnswer)}</span></p>
              <p><span className="text-xs font-bold text-muted">正確答案：</span><span className="font-semibold">{item.blankAnswers ? item.blankAnswers.map((answers) => answers.join(" 或 ")).join("；") : formatReviewAnswer(item.correctAnswer)}</span></p>
            </div>
            <div className="mt-3">
              <p className="flex flex-wrap items-center gap-2">
                <span className="text-xs font-bold text-muted">解析</span>
                {item.explanationSource === "official" && <Badge tone="teal">官方詳解</Badge>}
                {item.explanationSource === "ai" && <Badge tone="gold">AI生成</Badge>}
              </p>
              {item.explanationSource !== "none" ? (
                <p className="mt-1 whitespace-pre-wrap break-words text-sm leading-7">{item.explanation}</p>
              ) : item.analysisUnavailable ? (
                <p className="mt-1 text-sm leading-7 text-muted">{item.analysisUnavailable}</p>
              ) : (
                <p className="mt-1 text-sm leading-7 text-muted">
                  尚無詳細解析{item.explanation.trim() ? `（${item.explanation.trim()}）` : ""}，按上方按鈕可產生 AI 解析。
                </p>
              )}
            </div>
            <div className="mt-3">
              <p className="flex flex-wrap items-center gap-2">
                <span className="text-xs font-bold text-muted">評語</span>
                {item.comment && <Badge tone="gold">AI生成</Badge>}
              </p>
              {item.comment ? (
                <p className="mt-1 whitespace-pre-wrap break-words text-sm leading-7">{item.comment}</p>
              ) : (
                <p className="mt-1 text-sm leading-7 text-muted">
                  {item.analysisUnavailable ? "這題無法產生評語。" : "尚未產生，按上方按鈕後會針對你這題的作答寫評語。"}
                </p>
              )}
            </div>
          </div>
        ))}
        {wrongFirst.length > 10 && (
          <Button variant="outline" onClick={() => setShowAll((value) => !value)}>
            {showAll ? "收起" : `查看全部 ${wrongFirst.length} 題`}
          </Button>
        )}
      </div>
    </Card>
  );
}
