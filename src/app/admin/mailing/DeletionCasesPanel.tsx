"use client";

import { useState } from "react";
import { Badge, Button, EmptyState, ErrorState, Field, Input, Modal, Skeleton, useToast } from "@/components/ui";
import { apiPost, errorMessage, useApi } from "@/lib/api";
import { formatTaipeiDateTime } from "@/lib/date-time";

/* 待刪除清單：警告信寄出後開始 7 天倒數（既有政策），到期進清單等
   管理員決定。刪除前必須先寄「30 分鐘內刪除」道歉通知信，寄出成功
   刪除按鈕才開放；使用者回來登入會自動移出並在這裡留提示。
   系統永遠不自動刪除，每一步都由管理員手動按。 */

type DeletionPhase = "counting" | "ready" | "notice_sent" | "returned" | "cancelled" | "deleted";

type DeletionCase = {
  id: string;
  userId: string | null;
  displayName: string;
  email: string;
  novaId: string;
  status: string;
  phase: DeletionPhase;
  reason: string;
  warningSentAt: string;
  deadlineAt: string;
  countdownMs: number;
  lastLoginAt: string | null;
  loginAfterWarningAt: string | null;
  preDeleteNoticeSentAt: string | null;
  deletedAt: string | null;
};

type DeletionCasesResponse = { cases: DeletionCase[]; graceDays: number };

const PHASE_LABEL: Record<DeletionPhase, string> = {
  counting: "倒數中",
  ready: "已到期，待你決定",
  notice_sent: "已寄刪除前通知，等你刪除",
  returned: "已回來登入（已移出）",
  cancelled: "已取消",
  deleted: "已刪除",
};

const PHASE_TONE: Record<DeletionPhase, "gold" | "rose" | "cyan" | "green" | "muted"> = {
  counting: "gold",
  ready: "rose",
  notice_sent: "rose",
  returned: "green",
  cancelled: "muted",
  deleted: "muted",
};

function countdownLabel(item: DeletionCase): string {
  if (item.phase === "returned") return "倒數已取消";
  if (item.phase === "notice_sent") return "通知信已寄出，請在 30 分鐘內刪除";
  const ms = item.countdownMs;
  if (ms <= 0) {
    const days = Math.floor(-ms / 86_400_000);
    return days > 0 ? `已到期 ${days} 天` : "剛到期";
  }
  const days = Math.floor(ms / 86_400_000);
  const hours = Math.floor((ms % 86_400_000) / 3_600_000);
  return days > 0 ? `還剩 ${days} 天 ${hours} 小時` : `還剩 ${hours} 小時`;
}

export function DeletionCasesPanel({ smtpConfigured }: { smtpConfigured: boolean }) {
  const toast = useToast();
  const casesQuery = useApi<DeletionCasesResponse>("/admin/mailing/deletion-cases");
  const [busyId, setBusyId] = useState<string | null>(null);
  const [deleteTarget, setDeleteTarget] = useState<DeletionCase | null>(null);
  const [deleteReason, setDeleteReason] = useState("");

  const refresh = async () => {
    await casesQuery.reload();
  };

  const run = async (item: DeletionCase, action: "warning" | "pre-delete-notice" | "cancel", okMessage: string) => {
    setBusyId(item.id);
    try {
      const result = await apiPost<{ sent?: boolean; reason?: string }>(
        `/admin/mailing/deletion-cases/${item.id}/${action}`,
        action === "pre-delete-notice" ? { reason: item.reason } : {},
      );
      if (result.sent === false) {
        toast.push("error", result.reason ?? "寄送失敗");
      } else {
        toast.push("success", okMessage);
      }
      await refresh();
    } catch (error) {
      toast.push("error", errorMessage(error));
    } finally {
      setBusyId(null);
    }
  };

  const confirmDelete = async () => {
    if (!deleteTarget) return;
    setBusyId(deleteTarget.id);
    try {
      const result = await apiPost<{ deleted: boolean; displayName: string; emailSent: boolean; emailReason?: string }>(
        `/admin/mailing/deletion-cases/${deleteTarget.id}/delete`,
        { confirm: true, reason: deleteReason.trim() || deleteTarget.reason },
      );
      toast.push(
        result.emailSent ? "success" : "error",
        result.emailSent
          ? `已刪除 ${result.displayName} 的帳號，完成信已寄出（寄送紀錄看得到）`
          : `已刪除 ${result.displayName} 的帳號，但完成信沒寄成功：${result.emailReason ?? "請看寄送紀錄"}`,
      );
      setDeleteTarget(null);
      await refresh();
    } catch (error) {
      toast.push("error", errorMessage(error));
      await refresh();
    } finally {
      setBusyId(null);
    }
  };

  const cases = casesQuery.data?.cases ?? [];
  const openCount = cases.filter((c) => c.phase === "counting" || c.phase === "ready" || c.phase === "notice_sent").length;
  const returnedCount = cases.filter((c) => c.phase === "returned").length;

  return (
    <section id="deletion-cases" className="space-y-4 rounded-3xl border border-[#e2e8f0] bg-white p-4 shadow-[0_2px_0_#e2e8f0,0_8px_24px_rgba(30,41,59,0.06)] sm:p-6">
      <div className="flex flex-wrap items-start justify-between gap-3">
        <div>
          <p className="text-xs font-bold uppercase tracking-[.18em] text-[#0b6fa4]/75">Pending deletion</p>
          <h2 className="mt-1 text-xl font-bold">待刪除清單</h2>
          <p className="mt-1 max-w-2xl text-xs leading-5 text-slate-500">
            你寄出刪除警告信後開始 {casesQuery.data?.graceDays ?? 7} 天倒數；到期後出現在這裡，由你決定要不要刪。
            刪除前要先寄「30 分鐘內刪除」的道歉通知信，寄出成功刪除按鈕才會開放。使用者回來登入會自動移出清單並通知你。
            系統永遠不會自動刪除。
          </p>
        </div>
        <div className="flex flex-wrap gap-2">
          <Badge tone={openCount > 0 ? "rose" : "muted"}>進行中 {openCount} 人</Badge>
          {returnedCount > 0 && <Badge tone="green">最近回來登入 {returnedCount} 人</Badge>}
          <Button size="sm" variant="outline" onClick={() => void refresh()}>重新整理</Button>
        </div>
      </div>

      {casesQuery.loading && <Skeleton lines={4} />}
      {casesQuery.error && <ErrorState message={casesQuery.error} onRetry={casesQuery.reload} />}
      {casesQuery.data && !cases.length && (
        <EmptyState icon="◇" title="待刪除清單是空的" hint="寄出不活躍警告信後，使用者會出現在這裡倒數。" />
      )}

      <div className="space-y-3">
        {cases.map((item) => {
          const busy = busyId === item.id;
          const isOpen = item.phase === "counting" || item.phase === "ready" || item.phase === "notice_sent";
          return (
            <article key={item.id} className="rounded-2xl border border-[#e2e8f0] bg-[#FDFEFE] p-4">
              <div className="flex flex-wrap items-start justify-between gap-3">
                <div className="min-w-0">
                  <p className="flex flex-wrap items-center gap-2 font-bold text-[#1e293b]">
                    <span className="break-all">{item.displayName}</span>
                    <Badge tone={PHASE_TONE[item.phase]}>{PHASE_LABEL[item.phase]}</Badge>
                    {item.phase === "returned" && <Badge tone="green">警告後有登入</Badge>}
                  </p>
                  <p className="mt-1 break-all text-xs text-slate-500">{item.email}・{item.novaId}</p>
                </div>
                <p className={`text-sm font-black ${item.phase === "ready" || item.phase === "notice_sent" ? "text-rose-600" : "text-[#0b6fa4]"}`}>
                  {countdownLabel(item)}
                </p>
              </div>

              <dl className="mt-3 grid grid-cols-2 gap-x-4 gap-y-2 text-xs leading-5 sm:grid-cols-4">
                <div><dt className="text-slate-400">警告信寄出</dt><dd className="font-bold text-[#1e293b]">{formatTaipeiDateTime(item.warningSentAt)}</dd></div>
                <div><dt className="text-slate-400">倒數截止</dt><dd className="font-bold text-[#1e293b]">{formatTaipeiDateTime(item.deadlineAt)}</dd></div>
                <div><dt className="text-slate-400">最後登入</dt><dd className="font-bold text-[#1e293b]">{item.lastLoginAt ? formatTaipeiDateTime(item.lastLoginAt) : "從未登入"}</dd></div>
                <div>
                  <dt className="text-slate-400">刪除前通知信</dt>
                  <dd className="font-bold text-[#1e293b]">{item.preDeleteNoticeSentAt ? formatTaipeiDateTime(item.preDeleteNoticeSentAt) : "尚未寄出"}</dd>
                </div>
              </dl>
              {item.phase === "returned" && (
                <p className="mt-2 rounded-xl bg-emerald-50 px-3 py-2 text-xs leading-5 text-emerald-700">
                  這位使用者在警告信之後重新登入了
                  {item.loginAfterWarningAt ? `（${formatTaipeiDateTime(item.loginAfterWarningAt)}）` : ""}，
                  已自動移出待刪除清單，倒數取消，不會刪除。
                </p>
              )}
              <p className="mt-2 text-xs text-slate-500">原因：{item.reason}</p>

              {isOpen && (
                <div className="mt-3 flex flex-wrap gap-2">
                  <Button size="sm" variant="outline" disabled={!smtpConfigured || busy} onClick={() => void run(item, "warning", `警告信已寄給 ${item.displayName}，倒數重設為 ${casesQuery.data?.graceDays ?? 7} 天`)}>
                    再寄警告信（重設倒數）
                  </Button>
                  <Button
                    size="sm"
                    variant="outline"
                    disabled={!smtpConfigured || busy || item.phase === "counting"}
                    title={item.phase === "counting" ? "倒數還沒到期，不能寄刪除前通知信" : undefined}
                    onClick={() => void run(item, "pre-delete-notice", `刪除前通知信已寄給 ${item.displayName}，請在 30 分鐘內刪除`)}
                  >
                    寄刪除前通知信（30 分鐘）
                  </Button>
                  <Button
                    size="sm"
                    variant="danger"
                    disabled={busy || item.phase !== "notice_sent"}
                    title={item.phase !== "notice_sent" ? "要先寄刪除前通知信，寄出成功才能刪除" : undefined}
                    onClick={() => { setDeleteTarget(item); setDeleteReason(item.reason); }}
                  >
                    刪除帳號
                  </Button>
                  <Button size="sm" variant="ghost" disabled={busy} onClick={() => void run(item, "cancel", `已把 ${item.displayName} 移出待刪除清單`)}>
                    取消／移出清單
                  </Button>
                </div>
              )}
              {isOpen && item.phase !== "notice_sent" && (
                <p className="mt-2 text-xs text-slate-400">刪除按鈕要等刪除前通知信寄出成功才會開放，順序由系統擋住。</p>
              )}
            </article>
          );
        })}
      </div>

      {deleteTarget && (
        <Modal open={Boolean(deleteTarget)} onClose={() => setDeleteTarget(null)} title={`刪除 ${deleteTarget.displayName} 的帳號？`}>
          <div className="space-y-3 text-sm leading-7">
            <p>
              刪除前通知信已在 {deleteTarget.preDeleteNoticeSentAt ? formatTaipeiDateTime(deleteTarget.preDeleteNoticeSentAt) : "—"} 寄出，
              信裡說帳號會在 30 分鐘內刪除。按下確認後會永久刪除帳號與全部資料，無法復原，
              並自動寄出完成信（已刪除帳號名稱＋重新註冊連結）。這些信都看得到寄送紀錄。
            </p>
            <Field label="刪除原因" required>
              <Input value={deleteReason} onChange={(event) => setDeleteReason(event.target.value)} />
            </Field>
            <div className="flex flex-wrap justify-end gap-2">
              <Button variant="ghost" onClick={() => setDeleteTarget(null)}>取消</Button>
              <Button variant="danger" disabled={busyId === deleteTarget.id || !deleteReason.trim()} onClick={() => void confirmDelete()}>
                確認刪除
              </Button>
            </div>
          </div>
        </Modal>
      )}
    </section>
  );
}

