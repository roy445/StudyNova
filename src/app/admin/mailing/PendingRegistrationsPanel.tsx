"use client";

import { useMemo, useState } from "react";
import { Badge, Button, Card, EmptyState, ErrorState, Field, Input, Modal, Select, Skeleton, Textarea, useToast } from "@/components/ui";
import { apiDelete, apiPost, errorMessage, useApi } from "@/lib/api";
import { formatTaipeiDateTime } from "@/lib/date-time";

type PendingStatus = "waiting" | "expired" | "locked";
type PendingItem = {
  id: string;
  email: string;
  displayName: string;
  testerSignup: boolean;
  referralCode: string | null;
  status: PendingStatus;
  codeExpiresAt: string;
  attempts: number;
  sendCount: number;
  lastSentAt: string | null;
  lastSendStatus: string | null;
  reminderCount: number;
  lastRemindedAt: string | null;
  createdAt: string;
  pendingExpiresAt: string;
};
type PendingResponse = {
  migrationRequired: boolean;
  defaultSubject: string;
  defaultBody: string;
  items: PendingItem[];
  counts: { total: number; waiting: number; expired: number; locked: number };
};
type ReminderResult = {
  sent: number;
  failed: number;
  skipped: number;
  results: Array<{ id: string; email: string; sent: boolean; skipped?: string; reason?: string }>;
};

const STATUS_LABEL: Record<PendingStatus, string> = {
  waiting: "等待輸入驗證碼",
  expired: "驗證碼已過期",
  locked: "錯誤次數太多",
};
const STATUS_TONE: Record<PendingStatus, "cyan" | "gold" | "rose"> = {
  waiting: "cyan",
  expired: "gold",
  locked: "rose",
};

function dateLabel(value: string | null) {
  return value ? formatTaipeiDateTime(value) : "—";
}

export function PendingRegistrationsPanel({ smtpConfigured }: { smtpConfigured: boolean }) {
  const toast = useToast();
  const [status, setStatus] = useState<"all" | PendingStatus>("all");
  const [searchInput, setSearchInput] = useState("");
  const [search, setSearch] = useState("");
  const path = useMemo(
    () => `/admin/mailing/pending-registrations?status=${status}&q=${encodeURIComponent(search)}`,
    [status, search],
  );
  const query = useApi<PendingResponse>(path, [path]);
  const [selectedIds, setSelectedIds] = useState<string[]>([]);
  const [subject, setSubject] = useState<string | null>(null);
  const [body, setBody] = useState<string | null>(null);
  const [overrideCooldown, setOverrideCooldown] = useState(false);
  const [confirmRemind, setConfirmRemind] = useState(false);
  const [sending, setSending] = useState(false);
  const [result, setResult] = useState<ReminderResult | null>(null);
  const [deleteTarget, setDeleteTarget] = useState<PendingItem | null>(null);
  const [deleting, setDeleting] = useState(false);

  const items = query.data?.items ?? [];
  const effectiveSubject = subject ?? query.data?.defaultSubject ?? "";
  const effectiveBody = body ?? query.data?.defaultBody ?? "";
  const toggle = (id: string) =>
    setSelectedIds((prev) => (prev.includes(id) ? prev.filter((item) => item !== id) : [...prev, id].slice(0, 50)));

  async function sendReminders() {
    setSending(true);
    setResult(null);
    try {
      const response = await apiPost<ReminderResult>("/admin/mailing/pending-registrations/remind", {
        ids: selectedIds,
        subject: effectiveSubject,
        body: effectiveBody,
        overrideCooldown,
        confirm: true,
      });
      setResult(response);
      setConfirmRemind(false);
      toast.push(response.failed ? "error" : "success", `提醒信寄送完成：成功 ${response.sent} 封，失敗 ${response.failed} 封，略過 ${response.skipped} 封`);
      await query.reload();
    } catch (error) {
      toast.push("error", errorMessage(error));
    } finally {
      setSending(false);
    }
  }

  async function deletePending() {
    if (!deleteTarget) return;
    setDeleting(true);
    try {
      await apiDelete(`/admin/mailing/pending-registrations/${deleteTarget.id}`);
      setSelectedIds((prev) => prev.filter((id) => id !== deleteTarget.id));
      setDeleteTarget(null);
      toast.push("success", "已刪除這筆未完成註冊");
      await query.reload();
    } catch (error) {
      toast.push("error", errorMessage(error));
    } finally {
      setDeleting(false);
    }
  }

  return (
    <Card className="min-w-0 p-4 sm:p-5">
      <div className="flex flex-wrap items-start justify-between gap-3">
        <div className="min-w-0">
          <h2 className="text-lg font-black">未完成註冊（Email 驗證中）</h2>
          <p className="mt-1 text-sm leading-6 text-slate-500">
            這些人註冊到一半，帳號尚未正式建立。系統不會自動寄提醒信或自動刪除；由你手動選擇後寄出。
            後台不會顯示驗證碼。
          </p>
        </div>
        <Button variant="outline" onClick={() => void query.reload()}>重新整理</Button>
      </div>

      {query.loading && <Skeleton lines={3} />}
      {query.error && <ErrorState message={query.error} onRetry={query.reload} />}
      {query.data?.migrationRequired && (
        <p className="mt-4 rounded-xl border border-amber-300 bg-amber-50 px-4 py-3 text-sm leading-6 text-amber-800">
          尚未執行 0204 Email 驗證 SQL，所以目前還沒有未完成註冊資料表。請先在 Neon 執行 drizzle/0204_email_verification.sql。
        </p>
      )}

      {query.data && !query.data.migrationRequired && (
        <>
          <div className="mt-4 flex flex-wrap gap-2 text-sm">
            <Badge tone="muted">全部 {query.data.counts.total}</Badge>
            <Badge tone="cyan">等待驗證 {query.data.counts.waiting}</Badge>
            <Badge tone="gold">驗證碼過期 {query.data.counts.expired}</Badge>
            <Badge tone="rose">錯誤鎖定 {query.data.counts.locked}</Badge>
          </div>

          <div className="mt-4 grid min-w-0 gap-3 md:grid-cols-[minmax(0,1fr)_220px_auto]">
            <Field label="搜尋 Email 或顯示名稱">
              <Input value={searchInput} onChange={(event) => setSearchInput(event.target.value)} placeholder="例如：gmail 或小星" />
            </Field>
            <Field label="狀態">
              <Select value={status} onChange={(event) => setStatus(event.target.value as "all" | PendingStatus)}>
                <option value="all">全部狀態</option>
                <option value="waiting">等待輸入驗證碼</option>
                <option value="expired">驗證碼已過期</option>
                <option value="locked">錯誤次數太多</option>
              </Select>
            </Field>
            <div className="flex items-end">
              <Button variant="outline" full onClick={() => setSearch(searchInput.trim())}>搜尋</Button>
            </div>
          </div>

          {items.length === 0 ? (
            <EmptyState title="目前沒有未完成註冊" hint="有人填完註冊資料但尚未輸入 Email 驗證碼時，會出現在這裡。" />
          ) : (
            <div className="mt-4 grid min-w-0 gap-3">
              <div className="flex flex-wrap items-center gap-2">
                <Button size="sm" variant="ghost" onClick={() => setSelectedIds(items.slice(0, 50).map((item) => item.id))}>
                  選取目前清單（最多 50 筆）
                </Button>
                <Button size="sm" variant="ghost" onClick={() => setSelectedIds([])}>清除選取</Button>
                <span className="text-sm text-slate-500">已選 {selectedIds.length} 筆</span>
              </div>
              {items.map((item) => (
                <article key={item.id} className="min-w-0 rounded-2xl border border-slate-200 bg-white p-4">
                  <div className="flex min-w-0 flex-wrap items-start gap-3">
                    <label className="flex min-w-0 flex-1 items-start gap-3">
                      <input
                        type="checkbox"
                        checked={selectedIds.includes(item.id)}
                        onChange={() => toggle(item.id)}
                        className="mt-1 h-4 w-4 shrink-0 accent-[#0E9F8A]"
                        aria-label={`選取 ${item.email}`}
                      />
                      <span className="min-w-0">
                        <span className="block break-all font-black text-slate-900">{item.email}</span>
                        <span className="mt-1 block break-words text-sm text-slate-500">
                          {item.displayName}
                          {item.testerSignup ? "・測試員註冊" : ""}
                          {item.referralCode ? `・邀請碼 ${item.referralCode}` : ""}
                        </span>
                      </span>
                    </label>
                    <Badge tone={STATUS_TONE[item.status]}>{STATUS_LABEL[item.status]}</Badge>
                  </div>
                  <dl className="mt-3 grid grid-cols-1 gap-2 text-sm leading-6 text-slate-600 sm:grid-cols-2 lg:grid-cols-3">
                    <div><dt className="font-bold text-slate-800">開始註冊</dt><dd>{dateLabel(item.createdAt)}</dd></div>
                    <div><dt className="font-bold text-slate-800">驗證碼到期</dt><dd>{dateLabel(item.codeExpiresAt)}</dd></div>
                    <div><dt className="font-bold text-slate-800">錯誤次數</dt><dd>{item.attempts} / 5</dd></div>
                    <div><dt className="font-bold text-slate-800">驗證信寄送</dt><dd>{item.sendCount} 次・最後 {dateLabel(item.lastSentAt)}{item.lastSendStatus ? `・${item.lastSendStatus}` : ""}</dd></div>
                    <div><dt className="font-bold text-slate-800">手動提醒</dt><dd>{item.reminderCount} 次・最後 {dateLabel(item.lastRemindedAt)}</dd></div>
                    <div><dt className="font-bold text-slate-800">資料保留至</dt><dd>{dateLabel(item.pendingExpiresAt)}</dd></div>
                  </dl>
                  <div className="mt-3 flex flex-wrap gap-2">
                    <Button size="sm" variant="outline" disabled={!smtpConfigured} onClick={() => { setSelectedIds([item.id]); setConfirmRemind(true); }}>
                      寄提醒信給這個人
                    </Button>
                    <Button size="sm" variant="ghost" onClick={() => setDeleteTarget(item)}>刪除這筆</Button>
                  </div>
                </article>
              ))}
            </div>
          )}

          <div className="mt-6 rounded-2xl border border-[#0E9F8A]/25 bg-[#F4FAF9] p-4">
            <h3 className="font-black">手動寄送未完成註冊提醒</h3>
            <p className="mt-1 text-sm leading-6 text-slate-500">
              提醒信不會包含驗證碼。可用變數：{"{{name}}"}、{"{{registerLink}}"}、{"{{supportLink}}"}、{"{{contactEmail}}"}。
              24 小時內寄過的人預設會略過，避免重複打擾。
            </p>
            <div className="mt-3 grid gap-3">
              <Field label="信件主旨">
                <Input value={effectiveSubject} onChange={(event) => setSubject(event.target.value)} maxLength={160} />
              </Field>
              <Field label="信件內容">
                <Textarea value={effectiveBody} onChange={(event) => setBody(event.target.value)} rows={12} maxLength={8000} />
              </Field>
              <label className="flex items-start gap-2 text-sm leading-6">
                <input type="checkbox" checked={overrideCooldown} onChange={(event) => setOverrideCooldown(event.target.checked)} className="mt-1 accent-[#0E9F8A]" />
                <span>強制寄送：即使 24 小時內已提醒過，也照樣寄出</span>
              </label>
              <Button
                disabled={!smtpConfigured || selectedIds.length === 0 || !effectiveSubject.trim() || !effectiveBody.trim()}
                onClick={() => setConfirmRemind(true)}
              >
                寄提醒信給已選的 {selectedIds.length} 人
              </Button>
              {!smtpConfigured && <p className="text-sm font-bold text-rose-600">SMTP 未設定，無法寄提醒信。</p>}
              {result && (
                <div className="rounded-xl border border-slate-200 bg-white p-3 text-sm leading-6">
                  <p className="font-black">寄送結果：成功 {result.sent} 封，失敗 {result.failed} 封，略過 {result.skipped} 封</p>
                  <ul className="mt-2 grid gap-1">
                    {result.results.map((item) => (
                      <li key={item.id} className="break-all">
                        {item.sent ? "✅" : item.skipped ? "⏭️" : "❌"} {item.email || item.id}
                        {item.reason ? ` — ${item.reason}` : ""}
                      </li>
                    ))}
                  </ul>
                </div>
              )}
            </div>
          </div>
        </>
      )}

      <Modal open={confirmRemind} title="確認寄送提醒信" onClose={() => setConfirmRemind(false)}>
        <p className="text-sm leading-7 text-slate-600">
          確定要寄未完成註冊提醒信給已選的 {selectedIds.length} 人嗎？信中不會包含驗證碼。
          {!overrideCooldown && " 24 小時內已提醒過的人會自動略過。"}
        </p>
        <div className="mt-4 grid grid-cols-1 gap-2 sm:grid-cols-2">
          <Button variant="ghost" onClick={() => setConfirmRemind(false)}>取消</Button>
          <Button loading={sending} onClick={() => void sendReminders()}>確定寄送</Button>
        </div>
      </Modal>

      <Modal open={Boolean(deleteTarget)} title="刪除未完成註冊" onClose={() => setDeleteTarget(null)}>
        <p className="break-all text-sm leading-7 text-slate-600">
          確定要刪除 {deleteTarget?.email} 的未完成註冊資料嗎？刪除後，對方需要重新填寫註冊資料；已建立的正式帳號不受影響。
        </p>
        <div className="mt-4 grid grid-cols-1 gap-2 sm:grid-cols-2">
          <Button variant="ghost" onClick={() => setDeleteTarget(null)}>取消</Button>
          <Button variant="danger" loading={deleting} onClick={() => void deletePending()}>確定刪除</Button>
        </div>
      </Modal>
    </Card>
  );
}
