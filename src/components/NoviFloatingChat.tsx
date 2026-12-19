"use client";

import { useCallback, useEffect, useRef, useState } from "react";
import { NoviAvatar } from "@/components/brand";
import { Button } from "@/components/ui";
import { ChatRichText } from "@/components/ChatRichText";
import { ArtifactImageGallery, getArtifactView } from "@/components/ArtifactResult";
import { apiGet, apiPatch, apiPost, apiPostStream, errorMessage } from "@/lib/api";
import { noviStatus, type NoviStatus } from "@/lib/novi-status";
import { uploadAiSolutionFiles } from "@/lib/ai-solution-upload";
import {
  collectPageText,
  readFloatingConversationId,
  readPageConsent,
  writeFloatingConversationId,
  writePageConsent,
  type NoviPageConsent,
} from "@/lib/novi-page-context";

/**
 * 右下角浮動 Novi 聊天室（Wei 2026-12-13 13:14：點右下角直接開始對話，
 * 不要跳到 NOVI 頁面）。沿用 /ai 聊天室同一條後端對話：新對話由伺服器先
 * 插自我介紹（再問「今天需要我幫你什麼？」），訊息、動作確認、額度都跟
 * /ai 一樣；對話也會出現在 /ai 的對話清單裡，可以到那裡繼續聊。
 *
 * 本頁內容：只有使用者按過「允許」才會在送出時把目前頁面的文字一起傳給
 * Novi（只用在那一次回覆，不存進對話紀錄）；沒同意之前絕對不讀。
 * Novi 只能用文字帶路、給站內連結，不能代替使用者點按鈕或送出表單。
 */

type PanelAction = { type: string; preview?: string; payload?: Record<string, unknown> } | null;
type PanelMessage = {
  id: string;
  role: string;
  content: string;
  importance?: string;
  attachments?: Array<{ name: string; previewUrl?: string }>;
  action: PanelAction;
  actionStatus: string;
  createdAt: string;
};
type PanelConversation = { id: string; title: string; allowContext: string[]; contextMaterialId: string | null };

const ACTION_LABEL: Record<string, string> = {
  create_task: "建立任務",
  create_note: "建立筆記",
  create_material: "加入教材",
  create_quiz: "建立測驗",
  create_vocabulary_folder: "建立單字資料夾",
  update_plan: "修改今日讀書計畫",
    save_memory: "加入全站 Novi 記憶",
};

/** 新對話才顯示的快速開場：第一個會連同本頁內容一起問（有授權時）。 */
const PANEL_QUICK_SUGGESTIONS: Array<{ label: string; text: string }> = [
  { label: "幫我看這個頁面", text: "請看一下我現在這個頁面，告訴我上面有什麼、我可以做什麼。" },
  { label: "規劃今天的讀書計畫", text: "幫我規劃今天的讀書計畫" },
];

export default function NoviFloatingChat() {
  const [open, setOpen] = useState(false);
  const [conv, setConv] = useState<PanelConversation | null>(null);
  const [messages, setMessages] = useState<PanelMessage[]>([]);
  const [loading, setLoading] = useState(false);
  const [sending, setSending] = useState(false);
  const [status, setStatus] = useState<NoviStatus | null>(null);
  const [input, setInput] = useState("");
  const [error, setError] = useState<string | null>(null);
  const [pageConsent, setPageConsent] = useState<NoviPageConsent>(null);
  const [pageOffForConvId, setPageOffForConvId] = useState<string | null>(null);
  const [actionBusy, setActionBusy] = useState<Record<string, boolean>>({});
  const [actionFailed, setActionFailed] = useState<Record<string, string>>({});
  const [attachments, setAttachments] = useState<Array<{ contextId: string; name: string; previewUrl?: string }>>([]);
  const [uploading, setUploading] = useState(false);
  const fileInputRef = useRef<HTMLInputElement>(null);
  const listRef = useRef<HTMLDivElement>(null);

  /** 點圖片分享或下載，跟 /ai 聊天室同一套行為，不加額外按鈕。 */
  async function shareArtifactImage(imageUrl: string, filename: string) {
    try {
      const response = await fetch(imageUrl);
      if (!response.ok) throw new Error("圖片載入失敗");
      const blob = await response.blob();
      const file = new File([blob], filename, { type: blob.type || "image/png" });
      if (navigator.canShare?.({ files: [file] })) {
        await navigator.share({ files: [file], title: "StudyNova 重點圖片" });
        return;
      }
      const url = URL.createObjectURL(blob);
      const link = document.createElement("a");
      link.href = url;
      link.download = filename;
      link.click();
      URL.revokeObjectURL(url);
    } catch {
      setError("圖片分享失敗，請重新整理後再試。");
    }
  }
  const inputRef = useRef<HTMLInputElement>(null);

  const pageAllowed = conv?.allowContext.includes("page") ?? false;

  useEffect(() => {
    setPageConsent(readPageConsent());
  }, []);

  const loadConversation = useCallback(async (id: string) => {
    const res = await apiGet<{ conversation: PanelConversation; messages: PanelMessage[] }>(`/ai/conversations/${id}`);
    setConv(res.conversation);
    setMessages(res.messages);
    return res.conversation;
  }, []);

  const createConversation = useCallback(async () => {
    const allowContext = readPageConsent() === "granted" ? ["page"] : [];
    const res = await apiPost<{ conversation: PanelConversation }>("/ai/conversations", { mode: "teacher", allowContext });
    writeFloatingConversationId(res.conversation.id);
    return loadConversation(res.conversation.id);
  }, [loadConversation]);

  const ensureConversation = useCallback(async () => {
    const existing = readFloatingConversationId();
    if (existing) {
      try {
        return await loadConversation(existing);
      } catch {
        // 對話被刪除或讀不到：開一個新的（網路錯誤時建立也會失敗，錯誤往上拋）。
      }
    }
    return createConversation();
  }, [createConversation, loadConversation]);

  const retryEnsure = useCallback(() => {
    setError(null);
    setLoading(true);
    void ensureConversation()
      .catch((err) => setError(errorMessage(err)))
      .finally(() => setLoading(false));
  }, [ensureConversation]);

  useEffect(() => {
    if (!open || conv || loading) return;
    retryEnsure();
  }, [open, conv, loading, retryEnsure]);

  // 已經總同意「讓 Novi 看本頁」時，新接續的對話也要開啟本頁授權；
  // 但使用者在這個對話裡親手關掉時不要再自動加回去。
  useEffect(() => {
    if (!conv || pageConsent !== "granted" || conv.allowContext.includes("page") || pageOffForConvId === conv.id) return;
    void apiPatch<{ conversation: PanelConversation }>(`/ai/conversations/${conv.id}`, { allowContext: [...conv.allowContext, "page"] })
      .then((res) => setConv(res.conversation))
      .catch(() => undefined);
  }, [conv, pageConsent, pageOffForConvId]);

  useEffect(() => {
    listRef.current?.scrollTo({ top: listRef.current.scrollHeight });
  }, [messages, sending, open]);

  useEffect(() => {
    if (!open) return;
    const onKey = (event: KeyboardEvent) => {
      if (event.key === "Escape") setOpen(false);
    };
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
  }, [open ]);

  useEffect(() => {
    if (open) inputRef.current?.focus();
  }, [open ]);

  async function rejectAction(messageId: string) {
    try {
      await apiPostStream(`/ai/messages/${messageId}/action`, { confirm: false }, setStatus);
      setMessages((current) => current.map((item) => item.id === messageId ? { ...item, actionStatus: "rejected" } : item));
    } catch (err) { setError(errorMessage(err)); } finally { setStatus(null); }
  }

  async function executeAction(messageId: string, actionOverride?: PanelAction, artifactChoice?: "split" | "original") {
    const action = actionOverride ?? messages.find((item) => item.id === messageId)?.action;
    if (!action || actionBusy[messageId]) return;
    setActionBusy((current) => ({ ...current, [messageId]: true }));
    setActionFailed((current) => {
      const next = { ...current };
      delete next[messageId];
      return next;
    });
    try {
      const applied = await apiPostStream<{ result?: { downloadable?: boolean; openUrl?: string | null; preview?: string } }>(`/ai/messages/${messageId}/action`, { confirm: true, ...(artifactChoice ? { artifactChoice } : {}),  }, setStatus);
      setMessages((current) =>
        current.map((item) =>
          item.id === messageId
            ? { ...item, actionStatus: "applied", action: applied.result && item.action ? { ...item.action, payload: { ...(item.action.payload ?? {}), ...applied.result } } : item.action }
            : item,
        ),
      );
    } catch (err) {
      setActionFailed((current) => ({ ...current, [messageId]: errorMessage(err) }));
    } finally {
      setActionBusy((current) => ({ ...current, [messageId]: false }));
      setStatus(null);
    }
  }

  async function send(contentOverride?: string) {
    const content = (contentOverride ?? input).trim();
    if ((!content && !attachments.length) || sending || !conv) return;
    const sentAttachments = attachments;
    setAttachments([]);
    setInput("");
    setSending(true);
    setStatus(noviStatus("sending"));
    setError(null);
    // 有授權才現抓本頁文字；沒授權、讀不到頁面時就只傳訊息本身。
    const pageContext = pageAllowed ? collectPageText() ?? undefined : undefined;
    setMessages((current) => [...current, { id: `tmp-${Date.now()}`, role: "user", content: content || (sentAttachments.length > 1 ? `請分析這 ${sentAttachments.length} 張圖片。` : "請分析這張圖片。"), attachments: sentAttachments.map((item) => ({ name: item.name, previewUrl: item.previewUrl })), action: null, actionStatus: "none", createdAt: new Date().toISOString() }]);
    try {
      const res = await apiPostStream<{ message: PanelMessage }>(`/ai/conversations/${conv.id}/messages`, { content: content || (sentAttachments.length > 1 ? `請分析這 ${sentAttachments.length} 張圖片。` : "請分析這張圖片。"), contextIds: sentAttachments.map((item) => item.contextId), ...(pageContext ? { pageContext } : {}) }, setStatus);
      setMessages((current) => [...current, res.message]);
      // Wei 2026-12-15：產物不自動生成，等學生點「同意生成」。
    } catch (err) {
      setAttachments(sentAttachments);
      setError(errorMessage(err));
    } finally {
      setSending(false);
      setStatus(null);
    }
  }

  async function uploadFiles(files: FileList | null) {
    if (!files?.length || uploading) return;
    if (attachments.length + files.length > 8) { setError("一次最多附上 8 個檔案，請先送出或移除一些。"); return; }
    setUploading(true); setError(null);
    try {
      const selected = Array.from(files);
      const uploaded = await uploadAiSolutionFiles(selected, { scope: { includeQuestion: true, includeHandwriting: true, includeNote: true } });
      const successful = uploaded.results.map((item, index) => ({ item, index })).filter(({ item }) => item.context);
      if (!successful.length) throw new Error(uploaded.results.find((item) => item.error)?.error ?? "圖片上傳失敗，請重試。");
      setAttachments((current) => [...current, ...successful.map(({ item, index }) => ({ contextId: item.context!.id, name: item.context!.originalName, previewUrl: URL.createObjectURL(selected[index]) }))]);
    } catch (err) { setError(errorMessage(err)); }
    finally { setUploading(false); if (fileInputRef.current) fileInputRef.current.value = ""; }
  }

  async function allowPage() {
    writePageConsent("granted");
    setPageConsent("granted");
    setPageOffForConvId(null);
    if (!conv) return;
    try {
      const res = await apiPatch<{ conversation: PanelConversation }>(`/ai/conversations/${conv.id}`, { allowContext: [...conv.allowContext.filter((key) => key !== "page"), "page"] });
      setConv(res.conversation);
    } catch (err) {
      setError(errorMessage(err));
    }
  }

  function declinePage() {
    writePageConsent("declined");
    setPageConsent("declined");
  }

  async function disablePageForConversation() {
    if (!conv) return;
    setPageOffForConvId(conv.id);
    try {
      const res = await apiPatch<{ conversation: PanelConversation }>(`/ai/conversations/${conv.id}`, { allowContext: conv.allowContext.filter((key) => key !== "page") });
      setConv(res.conversation);
    } catch (err) {
      setError(errorMessage(err));
    }
  }

  async function startNewConversation() {
    setLoading(true);
    setError(null);
    setPageOffForConvId(null);
    try {
      await createConversation();
    } catch (err) {
      setError(errorMessage(err));
    } finally {
      setLoading(false);
    }
  }

  return (
    <>
      {open && (
        <div className="novi-floating-panel" data-novi-panel role="dialog" aria-label="Novi 聊天">
          <div className="flex min-h-0 flex-1 flex-col overflow-hidden rounded-2xl border border-[#0E9F8A]/30 bg-white shadow-[0_16px_40px_rgba(30,41,59,0.18)]">
            <div className="flex shrink-0 items-center gap-2 border-b border-[var(--line)] px-3 py-2.5">
              <NoviAvatar size={36} state={sending ? "thinking" : "idle"} />
              <div className="min-w-0 flex-1">
                <p className="truncate text-sm font-bold text-[#0B7A6B]">Novi</p>
                <p className="truncate text-[11px] text-muted">{status ? `Novi ${status.label}…` : "你的 AI 學習夥伴"}</p>
              </div>
              {pageAllowed ? (
                <button type="button" onClick={() => void disablePageForConversation()} className="shrink-0 rounded-full border border-[#0E9F8A]/40 bg-[#EAF7F5] px-2 py-1 text-[11px] font-bold text-[#0B7A6B]" title="Novi 正在看這個頁面；點一下關掉">
                  正在看本頁 ✕
                </button>
              ) : pageConsent === "declined" ? (
                <button type="button" onClick={() => void allowPage()} className="shrink-0 rounded-full border border-[#e2e8f0] px-2 py-1 text-[11px] font-bold text-muted" title="讓 Novi 看這個頁面來回答問題">
                  讓 Novi 看本頁
                </button>
              ) : null}
              <button type="button" onClick={() => void startNewConversation()} disabled={loading} className="shrink-0 rounded-lg px-2 py-1 text-xs font-bold text-[#0B7A6B] hover:bg-[#EAF7F5] disabled:opacity-50" title="開始新對話">
                新對話
              </button>
              <button type="button" onClick={() => setOpen(false)} aria-label="關閉 Novi 聊天" className="min-h-9 min-w-9 shrink-0 rounded-lg px-2 py-1 text-lg leading-none text-muted hover:bg-[#f1f5f9]">
                ×
              </button>
            </div>

            {pageConsent === null && conv && (
              <div className="shrink-0 border-b border-[#e2e8f0] bg-[#EAF7F5] px-3 py-2.5">
                <p className="text-xs font-bold text-[#0B7A6B]">讓 Novi 看到這個頁面嗎？</p>
                <p className="mt-0.5 text-[11px] leading-5 text-muted">Novi 只會在這個對話裡讀這個頁面的文字來回答你，不會存起來，也不會傳給別人。隨時可以關掉。</p>
                <div className="mt-2 flex gap-2">
                  <Button size="sm" onClick={() => void allowPage()}>允許</Button>
                  <Button size="sm" variant="ghost" onClick={declinePage}>不用</Button>
                </div>
              </div>
            )}

            <div ref={listRef} className="novi-floating-list min-h-0 flex-1 space-y-3 overflow-y-auto px-3 py-3">
              {loading && <p className="text-xs text-muted">Novi 準備中…</p>}
              {error && !conv && (
                <div className="rounded-2xl border border-red-200 bg-red-50 px-3 py-2 text-xs leading-5 text-[#C92A2E]">
                  <p>{error}</p>
                  <Button size="sm" className="mt-2" onClick={retryEnsure}>重試</Button>
                </div>
              )}
              {messages.map((m) => (
                <div key={m.id} className={`flex items-end gap-2 ${m.role === "user" ? "justify-end" : "justify-start"}`}>
                  {m.role !== "user" && <NoviAvatar size={28} state="idle" />}
                  <div className={`min-w-0 max-w-[85%] rounded-2xl px-3 py-2 text-sm leading-relaxed [overflow-wrap:anywhere] ${m.role === "user" ? "rounded-br-md bg-[#0E9F8A] text-white" : "rounded-bl-md border border-[#e2e8f0] bg-[#F8FAFC]"}`}>
                    {!!m.attachments?.length && <div className="mb-2 grid grid-cols-2 gap-2">{m.attachments.map((item, index) => item.previewUrl ? <img key={`${item.name}-${index}`} src={item.previewUrl} alt={item.name} className="max-h-48 w-full rounded-xl object-contain" /> : <span key={`${item.name}-${index}`} className="text-xs opacity-80">📎 {item.name}</span>)}</div>}
                    <ChatRichText content={m.content} />
                    {m.action && (
                      <div className={m.action.type === "create_artifact" ? "mt-2 text-xs" : "mt-2 rounded-xl border border-[#7CC7E8]/60 bg-[#E3F3FB] p-2 text-xs"}>
                        {m.action.type !== "create_artifact" && <p className="font-bold text-[#0B7A6B]">{ACTION_LABEL[m.action.type] ?? m.action.type}</p>}
                        {m.action.preview && !(m.action.type === "create_artifact" && m.actionStatus === "applied") && <p className="mt-0.5 text-muted">{m.action.preview}</p>}
                        {actionBusy[m.id] ? (
                          <p className="mt-1 text-[#0B7A6B]">{status?.label ?? "正在執行"}…</p>
                        ) : actionFailed[m.id] ? (
                          <div className="mt-1">
                            <p className="text-[#C92A2E]">執行失敗：{actionFailed[m.id]}</p>
                            <Button size="sm" className="mt-1" onClick={() => void executeAction(m.id)}>重新執行</Button>
                          </div>
                        ) : m.actionStatus === "applied" ? (
                          <div className="mt-1 flex flex-wrap items-center gap-2">
                            {m.action.type !== "create_artifact" && <span className="rounded-full bg-[#0E9F8A] px-2 py-0.5 text-[11px] font-bold text-white">已完成</span>}
                            {(() => {
                              const view = getArtifactView(m.action.payload);
                              const images = view.isImage && view.downloadable ? view.images : [];
                              if (images.length) {
                                return (
                                  <div className="basis-full">
                                    <ArtifactImageGallery images={images} onShare={(url, name) => void shareArtifactImage(url, name)} />
                                  </div>
                                );
                              }
                              return view.downloadable && view.openUrl ? (
                                <a className="text-xs text-[#0b6fa4] underline" href={view.openUrl} target="_blank" rel="noreferrer">預覽 PDF</a>
                              ) : null;
                            })()}
                          </div>
                        ) : m.actionStatus === "rejected" ? (
                          <span className="mt-1 inline-block rounded-full bg-[#f1f5f9] px-2 py-0.5 text-[11px] font-bold text-muted">已拒絕</span>
                        ) : (
                          <><span className="mt-1.5 flex flex-wrap gap-2">{(() => { const crowding = (m.action.payload as { crowding?: { options?: Array<{ id: "split" | "original"; label: string }> } } | undefined)?.crowding; return crowding?.options?.length ? crowding.options.map((o) => <Button key={o.id} size="sm" variant={o.id === "split" ? undefined : "ghost"} onClick={() => void executeAction(m.id, undefined, o.id)}>{o.label}</Button>) : <Button size="sm" onClick={() => void executeAction(m.id)}>{m.action.type === "create_artifact" ? "同意生成" : "執行"}</Button>; })()}<Button size="sm" variant="ghost" onClick={() => void rejectAction(m.id)}>不要生成</Button></span></>
                        )}
                      </div>
                    )}
                  </div>
                </div>
              ))}
              {sending && (
                <div className="flex items-end gap-2" aria-live="polite">
                  <NoviAvatar size={28} state="thinking" />
                  <div className="flex items-center gap-2 rounded-2xl rounded-bl-md border border-[#e2e8f0] bg-white px-3 py-2">
                    <span className="flex items-center gap-1" aria-hidden="true"><span className="novi-typing-dot" /><span className="novi-typing-dot" style={{ animationDelay: ".15s" }} /><span className="novi-typing-dot" style={{ animationDelay: ".3s" }} /></span>
                    <span className="text-xs text-muted">Novi {status?.label ?? "正在傳送"}…</span>
                  </div>
                </div>
              )}
              {error && conv && <p className="text-xs text-[#C92A2E]">{error}</p>}
            </div>

            {conv && messages.length <= 1 && !loading && (
              <div className="flex shrink-0 flex-wrap gap-2 border-t border-[var(--line)] px-3 pt-2">
                {PANEL_QUICK_SUGGESTIONS.map((suggestion) => (
                  <button key={suggestion.label} type="button" disabled={sending} onClick={() => void send(suggestion.text)} className="focus-ring rounded-full border border-[#0E9F8A]/40 bg-white px-3 py-1.5 text-xs font-semibold text-[#0B7A6B] hover:bg-[#EAF7F5] disabled:opacity-50">
                    ✦ {suggestion.label}
                  </button>
                ))}
              </div>
            )}

            {attachments.length > 0 && <div className="flex shrink-0 gap-2 overflow-x-auto border-t border-[var(--line)] px-3 py-2">{attachments.map((item) => <span key={item.contextId} className="relative shrink-0">{item.previewUrl ? <img src={item.previewUrl} alt={item.name} className="h-14 w-14 rounded-xl object-cover" /> : <span className="flex h-14 w-14 items-center justify-center rounded-xl bg-[#f1f5f9]">📎</span>}<button type="button" aria-label={`移除 ${item.name}`} onClick={() => setAttachments((current) => current.filter((x) => x.contextId !== item.contextId))} className="absolute -right-1 -top-1 flex h-5 w-5 items-center justify-center rounded-full bg-[#1e293b] text-xs text-white">×</button></span>)}<span className="self-center text-[11px] text-muted">本次 {attachments.length} 個，送出後清除</span></div>}
            <div className="flex shrink-0 gap-2 border-t border-[var(--line)] px-3 py-2.5">
              <input ref={fileInputRef} type="file" accept="image/png,image/jpeg,image/webp,image/avif,image/heic,.pdf" multiple hidden onChange={(event) => void uploadFiles(event.target.files)} />
              <Button className="min-h-11 shrink-0" variant="outline" loading={uploading} onClick={() => fileInputRef.current?.click()} aria-label="加入圖片或檔案">＋</Button>
              <input
                ref={inputRef}
                value={input}
                onChange={(event) => setInput(event.target.value)}
                onKeyDown={(event) => {
                  if (event.key === "Enter" && !event.nativeEvent.isComposing) {
                    event.preventDefault();
                    void send();
                  }
                }}
                placeholder={conv ? "問 Novi…" : "Novi 準備中…"}
                disabled={sending || !conv}
                aria-label="輸入訊息給 Novi"
                className="h-11 min-w-0 flex-1 rounded-full border border-[#e2e8f0] bg-white px-3 text-sm outline-none focus:border-[#0E9F8A]"
              />
              <Button className="min-h-11 shrink-0" onClick={() => void send()} disabled={sending || !conv || (!input.trim() && !attachments.length)}>
                送出
              </Button>
            </div>
            <p className="shrink-0 px-3 pb-2 text-center text-[10px] leading-4 text-muted">AI 回覆請雙重確認。{pageAllowed ? "Novi 正在看這個頁面。" : ""}</p>
          </div>
        </div>
      )}
      <button
        type="button"
        onClick={() => setOpen((value) => !value)}
        aria-label={open ? "關閉 Novi 聊天" : "開啟 Novi 小助理"}
        aria-expanded={open}
        className="focus-ring novi-fab rounded-full"
      >
        {open ? (
          <span aria-hidden="true" className="novi-fab-close flex items-center justify-center rounded-full bg-white text-xl leading-none text-[#0B7A6B] shadow-lg">×</span>
        ) : (
          <NoviAvatar size={52} state="idle" />
        )}
      </button>
    </>
  );
}
