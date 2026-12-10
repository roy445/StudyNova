"use client";

import { Card, ErrorState, Skeleton } from "@/components/ui";
import { useApi } from "@/lib/api";

type QuotaRow = {
  feature: string;
  label: string;
  enabled: boolean;
  proOnly: boolean;
  limit: number;
  used: number;
  remaining: number;
  unlimited: boolean;
  novaCost: number;
};

type QuotasResponse = { quotas: QuotaRow[]; isPro: boolean };

/**
 * Remaining-quota panel for a zone. Reads the real GET /quotas response
 * (the same endpoint the account menu uses) — no quota numbers are
 * invented. Shows the zone's listening quota plus the honest note that
 * vocab FSRS review and VOA daily listening carry no quota charge
 * ("免費・不限") — the existing system has never charged for them.
 */
export default function ZoneQuota({ zone, zoneName }: { zone: "ielts" | "toeic"; zoneName: string }) {
  const quotas = useApi<QuotasResponse>("/quotas");
  const feature = zone === "ielts" ? "ielts_listening" : "toeic_listening";
  const row = quotas.data?.quotas.find((q) => q.feature === feature) ?? null;

  return (
    <Card title="剩餘額度" subtitle="來自系統額度查詢，不含猜測數字。">
      {quotas.loading && <Skeleton lines={3} />}
      {quotas.error && <ErrorState message={quotas.error} onRetry={quotas.reload} />}
      {!quotas.loading && !quotas.error && (
        <div className="space-y-3 text-sm">
          {row ? (
            <div>
              <div className="flex flex-wrap items-center justify-between gap-2">
                <span className="font-semibold">
                  {row.label}
                  {row.proOnly ? " · Pro" : ""}
                </span>
                <span className="shrink-0 tabular-nums font-bold">
                  {row.unlimited ? "不限量" : row.remaining <= 0 ? `已用完（${row.used}/${row.limit}）` : `剩 ${row.remaining} 次（已用 ${row.used}/${row.limit}）`}
                </span>
              </div>
              {!row.unlimited && row.limit > 0 && (
                <div className="mt-2 h-2 overflow-hidden rounded-full bg-[var(--mint-surface-2)]">
                  <div
                    className={`h-full rounded-full ${row.remaining <= 0 ? "bg-[var(--mint-red)]" : row.used / row.limit >= 0.7 ? "bg-[var(--mint-amber)]" : "bg-[var(--mint-teal)]"}`}
                    style={{ width: `${Math.min(100, Math.round((row.used / row.limit) * 100))}%` }}
                  />
                </div>
              )}
              {!row.enabled && <p className="mt-1 text-xs text-muted">此功能目前未開放。</p>}
              {row.remaining <= 0 && !row.unlimited && (
                <p className="mt-1 text-xs text-muted">今日額度已用完，明天台北時間 00:00 會重新計算；升級 Pro 可提高上限。</p>
              )}
            </div>
          ) : (
            <p className="leading-6 text-muted">找不到{zoneName}聽力的額度資料（功能可能尚未開放），請稍後再試。</p>
          )}
          <div className="space-y-1 border-t border-[var(--mint-line)] pt-3 text-xs leading-5 text-muted">
            <p>
              單字複習（FSRS）：<span className="font-semibold text-[var(--mint-ink-2)]">免費・不限</span> — 單字複習本來就不扣額度。
            </p>
            <p>
              VOA 每日聽力：<span className="font-semibold text-[var(--mint-ink-2)]">免費・不限</span> — 每日一篇，不扣額度。
            </p>
            <p>每次聽力交卷會扣 1 次{zoneName}聽力額度（由系統的 quota 機制執行）。</p>
          </div>
        </div>
      )}
    </Card>
  );
}
