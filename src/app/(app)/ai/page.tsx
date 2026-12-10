"use client";

import { useEffect, useRef, useState } from "react";
import { useSearchParams } from "next/navigation";
import { NoviAvatar, type NoviState } from "@/components/brand";
import { Badge, Button, Card, EmptyState, ErrorState, Field, Input, Modal, Select, Skeleton, useToast } from "@/components/ui";
import { ApiRequestError, apiDelete, apiGet, apiPatch, apiPost, errorMessage, useApi } from "@/lib/api";
import { ChatRichText } from "@/components/ChatRichText";
import { MAX_AI_SOLUTION_FILES, uploadAiSolutionFiles } from "@/lib/ai-solution-upload";
import { NoviSticker } from "@/components/NoviStickers";

type Conversation = { id: string; title: string; mode: string; archived: boolean; allowContext: string[]; contextMaterialId: string | null; updatedAt: string; contextIds?: string[]; attachments?: Array<{ id: string; originalName: string; status: string; uploadBatch: number }> };
type Message = { id: string; conversationId?: string; role: string; content: string; attachment?: { name: string; previewUrl: string }; importance?: "normal" | "important" | "critical" | string; action: { type: string; preview?: string; payload?: Record<string, unknown> } | null; actionStatus: string; createdAt: string };
type FileContext = { id: string; originalName: string; status: string; detected: Array<{ kind: string; text: string; confidence: number }>; error: string; uploadBatch: number };
type MemoryItem = { id: string; key: string; value: string; scope?: string; confidence?: number; consentStatus?: string; updatedAt?: string };

const MODES = [
  { key: "teacher", label: "學習教練模式", description: "陪你規劃學習、拆解觀念與建立可執行的下一步。" },
  { key: "solve", label: "解題模式", description: "一步一步分析題目，不直接跳到答案。" },
  { key: "hint", label: "提示模式", description: "只給剛剛好的提示，保留你自己思考的空間。" },
  { key: "exam", label: "考試模式", description: "用考試節奏練習，先作答再看解析。" },
  { key: "note", label: "筆記模式", description: "把重點整理成清楚、可複習的筆記。" },
  { key: "wrong", label: "錯題模式", description: "找出錯題背後的觀念漏洞，安排補強。" },
  { key: "review", label: "複習模式", description: "依照記憶曲線幫你回顧最容易忘記的內容。" },
  { key: "quick", label: "快速模式", description: "用最短的回答，快速處理一個明確問題。" },
];

/** 聊天室空白時的快速建議：點一下就直接送出，走同一條 send 流程，不新增端點。 */
const QUICK_SUGGESTIONS = [
  "幫我規劃今天的讀書計畫",
  "分析我最近的弱點",
  "幫我翻譯這段英文",
  "出 5 題單字測驗考我",
];

const CONTEXT_OPTIONS = [
  { key: "settings", label: "學習設定" },
  { key: "grades", label: "成績" },
  { key: "wrong", label: "錯題" },
  { key: "plan", label: "讀書計畫" },
  { key: "tasks", label: "待辦" },
  { key: "materials", label: "指定教材" },
];

const STICKER_LABEL: Record<string, string> = {
  hello: "打招呼",
  thinking: "思考中",
  great: "稱讚",
  cheer: "加油打氣",
  confused: "困惑",
  night: "深夜",
};

/** 自動執行時的進度狀態文字（對應真實的伺服器請求階段，不是假的計時器）。 */
const ACTION_STAGE_LABEL: Record<string, string> = {
  create_task: "正在建立任務",
  create_note: "正在建立筆記",
  create_material: "正在加入教材",
  create_quiz: "正在建立測驗",
  create_vocabulary_folder: "正在建立單字資料夾",
  update_plan: "正在修改計畫",
  create_artifact: "正在生成檔案",
  save_memory: "正在儲存記憶",
};

const ACTION_LABEL: Record<string, string> = {
  create_task: "建立任務",
  create_note: "建立筆記",
  create_material: "加入教材",
  create_quiz: "建立測驗",
  update_plan: "修改今日讀書計畫",
  create_artifact: "生成手寫重點／心智圖／PDF",
  save_memory: "加入全站 Novi 記憶",
};

function TypewriterChatText({ content, animate }: { content: string; animate: boolean }) {
  const [visible, setVisible] = useState(animate ? "" : content);
  useEffect(() => {
    if (!animate) {
      return;
    }
    const characters = Array.from(content);
    let index = 0;
    const timer = window.setInterval(() => {
      index += 1;
      setVisible(characters.slice(0, index).join(""));
      if (index >= characters.length) window.clearInterval(timer);
    }, 18);
    return () => window.clearInterval(timer);
  }, [animate, content]);
  return <ChatRichText content={visible || (animate ? "▌" : content)} />;
}

export default function AiPage() {
  const toast = useToast();
  const searchParams = useSearchParams();
  const workspaceMaterialId = searchParams.get("materialId");
  const convs = useApi<{ conversations: Conversation[]; aiEnabled: boolean }>("/ai/conversations");
  const reloadConversations = convs.reload;
  const materials = useApi<{ materials: Array<{ id: string; title: string }> }>("/materials");
  const memory = useApi<{ memory: MemoryItem[]; memoryEnabled?: boolean }>("/ai/memory");
  const quotas = useApi<{ quotas: Array<{ feature: string; novaCost: number; used?: number; limit?: number; remaining?: number; unlimited?: boolean }> }>("/quotas");
  const contexts = useApi<{ contexts: FileContext[] }>("/ai/solution/contexts");
  const imageUploadQuota = quotas.data?.quotas.find((item) => item.feature === "ai_solution_upload");
  const [activeId, setActiveId] = useState<string | null>(null);
  const [messages, setMessages] = useState<Message[]>([]);
  const [latestAssistantId, setLatestAssistantId] = useState<string | null>(null);
  const [conv, setConv] = useState<Conversation | null>(null);
  const [input, setInput] = useState("");
  const [sending, setSending] = useState(false);
  const [chatStage, setChatStage] = useState("讀取訊息");
  const [loadingMsg, setLoadingMsg] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [noviState, setNoviState] = useState<NoviState>("idle");
  const [showMemory, setShowMemory] = useState(false);
  const [mathNoticeDismissed, setMathNoticeDismissed] = useState(false);
  const [renaming, setRenaming] = useState<Conversation | null>(null);
  const [renameText, setRenameText] = useState("");
  const [uploading, setUploading] = useState(false);
  const [analysisProgress, setAnalysisProgress] = useState<{ value: number; label: string } | null>(null);
  const [attachment, setAttachment] = useState<{ contextId: string; name: string; previewUrl: string } | null>(null);
  const [attachments, setAttachments] = useState<Array<{ contextId: string; name: string; previewUrl?: string; status?: string; detectedSubject?: string }>>([]);
  const [actionStage, setActionStage] = useState<{ messageId: string; label: string } | null>(null);
  const [failedActions, setFailedActions] = useState<Record<string, string>>({});
  const workspaceOpened = useRef(false);
  const [solutionResult, setSolutionResult] = useState<{ reply?: string; hint?: string; steps?: string[]; answer?: string; needsCrop?: boolean; mode?: string } | null>(null);
  const [scope, setScope] = useState({ includeQuestion: true, includeHandwriting: true, includeNote: true, highlightPriority: false });
  const fileInput = useRef<HTMLInputElement>(null);
  const bottom = useRef<HTMLDivElement>(null);
  const activeMode = MODES.find((mode) => mode.key === (conv?.mode ?? "teacher")) ?? MODES[0];
  const lateNight = (() => { const hour = new Date().getHours(); return hour >= 22 || hour < 6; })();
  const conversationLoadRef = useRef(0);
  useEffect(() => {
    const timer = window.setTimeout(() => {
      if (!activeId) {
        setMathNoticeDismissed(false);
        return;
      }
      try {
        setMathNoticeDismissed(window.localStorage.getItem(`novi-math-notice-dismissed:${activeId}`) === "1");
      } catch {
        setMathNoticeDismissed(false);
      }
    }, 0);
    return () => window.clearTimeout(timer);
  }, [activeId]);

  useEffect(() => {
    const requestId = ++conversationLoadRef.current;
    if (!activeId) return;
    const loadingTimer = window.setTimeout(() => setLoadingMsg(true), 0);
    apiGet<{ conversation: Conversation; messages: Message[] }>(`/ai/conversations/${activeId}`)
      .then((res) => {
        if (requestId !== conversationLoadRef.current) return;
        setLoadingMsg(false);
        setConv(res.conversation);
        setMessages(res.messages);
        setLatestAssistantId(null);
        setAttachments((res.conversation.attachments ?? []).map((item) => ({ contextId: item.id, name: item.originalName, status: item.status })));
      })
      .catch((err) => {
        if (requestId === conversationLoadRef.current) setError(errorMessage(err));
      })
      .finally(() => {
        window.clearTimeout(loadingTimer);
        if (requestId === conversationLoadRef.current) setLoadingMsg(false);
      });
    return () => window.clearTimeout(loadingTimer);
  }, [activeId]);

  useEffect(() => {
    bottom.current?.scrollIntoView({ behavior: "smooth" });
  }, [messages]);

  async function createConversation() {
    try {
      const res = await apiPost<{ conversation: Conversation }>("/ai/conversations", { mode: "teacher", allowContext: ["settings", "grades", "wrong", "plan"] });
      await convs.reload();
      setActiveId(res.conversation.id);
    } catch (err) {
      toast.push("error", errorMessage(err));
    }
  }

  useEffect(() => {
    if (!workspaceMaterialId || workspaceOpened.current || convs.loading) return;
    workspaceOpened.current = true;
    apiPost<{ conversation: Conversation }>("/ai/conversations", { title: "教材工作區・Novi 問答", mode: "teacher", allowContext: ["materials"], contextMaterialId: workspaceMaterialId })
      .then(async (result) => { await reloadConversations(); setActiveId(result.conversation.id); })
      .catch((err) => toast.push("error", errorMessage(err)));
  }, [workspaceMaterialId, convs.loading, reloadConversations, toast]);

  async function send(contentOverride?: string) {
    if (!activeId || (!(contentOverride ?? input).trim() && !attachments.length)) return;
    const content = (contentOverride ?? input).trim();
    setInput("");
    const sentAttachment = attachment;
    const sentAttachments = attachments;
    setAttachment(null);
    setSending(true);
    setChatStage(sentAttachments.length ? "正在分析附件" : "正在傳送");
    setNoviState("thinking");
    setError(null);
    setMessages((m) => [...m, { id: `tmp-${Date.now()}`, role: "user", content: content || "請分析這張圖片。", attachment: sentAttachment ?? undefined, action: null, actionStatus: "none", createdAt: new Date().toISOString() }]);
    try {
      setChatStage(sentAttachments.length ? "正在分析附件" : "正在回覆");
      const res = await apiPost<{ message: Message }>(`/ai/conversations/${activeId}/messages`, { content: content || "請分析這張圖片。", contextIds: sentAttachments.map((item) => item.contextId), contextId: sentAttachment?.contextId });
      setMessages((m) => [...m, res.message]);
      setLatestAssistantId(res.message.id);
      setNoviState("happy");
      await convs.reload();
      // 要求明確時直接做，不跳確認框：收到帶 action 的回覆就立即執行，
      // 執行期間顯示真實進度，完成後直接顯示結果卡片。
      if (res.message.action) await executeAction(res.message.id, res.message.action);
    } catch (err) {
      setNoviState("error");
      setError(errorMessage(err));
    } finally {
      setSending(false);
    }
  }

  async function uploadAndAnalyze(files: FileList | null) {
    if (!files?.length || uploading) return;
    if (files.length > MAX_AI_SOLUTION_FILES) {
      toast.push("info", `一次最多上傳 ${MAX_AI_SOLUTION_FILES} 個檔案，請分批選取。`);
      return;
    }
    setUploading(true);
    setAnalysisProgress({ value: 8, label: "準備檔案…" });
    setError(null);
    try {
      const selected = Array.from(files);
      // 科目不再由學生選擇：伺服器由 AI 從圖片內容自動判斷。
      const uploaded = await uploadAiSolutionFiles(selected, { scope, onProgress: setAnalysisProgress });
      const failed = uploaded.results.filter((item) => !item.context);
      if (failed.length) setError(failed.map((item) => `${item.error ?? "圖片分析失敗"}（${item.errorCode ?? "SN-SYS-9901"}）`).join("；"));
      const successful = uploaded.results.map((item, index) => ({ item, index })).filter(({ item }) => item.context);
      const first = successful[0]?.item;
      if (!first?.context) throw new Error(failed.length ? "圖片分析失敗，請依畫面上的錯誤代碼回報。" : "找不到上傳的圖片。");
      const nextAttachments = successful.map(({ item, index }) => ({ contextId: item.context!.id, name: item.context!.originalName, previewUrl: URL.createObjectURL(selected[index] ?? selected[0]), detectedSubject: item.detectedSubject }));
      setAttachments((current) => [...current.filter((old) => !nextAttachments.some((next) => next.contextId === old.contextId)), ...nextAttachments]);
      setAttachment(nextAttachments[0]);
      toast.push("success", uploaded.results.length > 1
        ? `已處理 ${uploaded.results.length - failed.length} 個檔案；目前對話附件會先使用第一份。`
        : uploaded.duplicateCount ? "已加入對話並重用既有圖片分析" : "圖片已加入對話");
      await contexts.reload();
      await quotas.reload();
    } catch (err) {
      setError(errorMessage(err));
    } finally {
      setUploading(false);
      setAnalysisProgress(null);
      if (fileInput.current) fileInput.current.value = "";
    }
  }

  async function removeAttachment(contextId: string) {
    if (!activeId) return;
    try {
      await apiDelete(`/ai/conversations/${activeId}/attachments/${contextId}`);
      const removed = attachments.find((item) => item.contextId === contextId);
      if (removed?.previewUrl) URL.revokeObjectURL(removed.previewUrl);
      setAttachments((current) => current.filter((item) => item.contextId !== contextId));
      setAttachment((current) => (current?.contextId === contextId ? null : current));
      toast.push("success", "檔案已從聊天室永久刪除");
    } catch (err) {
      toast.push("error", errorMessage(err));
    }
  }

async function executeAction(messageId: string, actionOverride?: Message["action"]) {
    const action = actionOverride ?? messages.find((item) => item.id === messageId)?.action;
    if (!action) return;
    const stageLabel = ACTION_STAGE_LABEL[action.type] ?? "正在執行";
    setActionStage({ messageId, label: stageLabel });
    setFailedActions((current) => {
      const next = { ...current };
      delete next[messageId];
      return next;
    });
    try {
      const applied = await apiPost<{ result?: { downloadable?: boolean; openUrl?: string | null; studyCenterUrl?: string; preview?: string; stickers?: string[]; watermarked?: boolean } }>(`/ai/messages/${messageId}/action`, { confirm: true });
      setMessages((m) => m.map((x) => (x.id === messageId ? { ...x, actionStatus: "applied", action: applied.result && x.action ? { ...x.action, payload: { ...(x.action.payload ?? {}), ...applied.result } } : x.action } : x)));
      if (action?.type === "create_material" || action?.type === "create_note") await materials.reload();
    } catch (err) {
      const message = err instanceof ApiRequestError ? err.display : errorMessage(err);
      setFailedActions((current) => ({ ...current, [messageId]: message }));
      if (err instanceof ApiRequestError) {
        const details = err.details && typeof err.details === "object" ? err.details as { stage?: string; table?: string; payloadKeys?: string[]; cause?: string } : {};
        const diagnostic = [err.display, err.requestId ? `requestId=${err.requestId}` : "", details.stage ? `stage=${details.stage}` : "", details.table ? `table=${details.table}` : "", details.payloadKeys?.length ? `payload=${details.payloadKeys.join(",")}` : "", details.cause ? `cause=${details.cause}` : ""].filter(Boolean).join("｜");
        setError(diagnostic);
      } else {
        setError(message);
      }
    } finally {
      setActionStage(null);
    }
  }

  return (
    <div className="grid w-full min-w-0 max-w-full gap-4 overflow-x-clip lg:grid-cols-[minmax(0,280px)_minmax(0,1fr)]">
      <Card
        title="對話"
        action={
          <Button size="sm" onClick={createConversation}>
            ＋ 新對話
          </Button>
        }
        className="w-full min-w-0 max-w-full overflow-x-clip lg:sticky lg:top-20 lg:h-fit"
      >
        {convs.loading && <Skeleton lines={3} />}
        {convs.error && <ErrorState message={convs.error} onRetry={convs.reload} />}
        {!convs.data?.aiEnabled && <p className="mb-2 rounded-xl border border-amber-400/30 bg-amber-400/10 px-3 py-2 text-xs text-[#92400e]">AI 尚未設定 API Key，請聯絡管理員。</p>}
        <div className="max-h-[46vh] space-y-1.5 overflow-y-auto scroll-thin lg:max-h-[60vh]">
          {convs.data?.conversations.filter((c) => !c.archived).map((c) => (
            <div key={c.id} className={`glass-soft flex items-center gap-1 px-2 py-2 text-sm ${activeId === c.id ? "border-2 border-[#0E9F8A]/60 bg-[#EAF7F5]" : ""}`}>
              <button onClick={() => setActiveId(c.id)} className="min-w-0 flex-1 truncate text-left">
                {c.title}
              </button>
              <button onClick={() => { setRenaming(c); setRenameText(c.title); }} className="px-1 text-xs text-muted hover:text-[var(--text)]" title="重新命名">
                ✎
              </button>
              <button
                onClick={async () => {
                  await apiPatch(`/ai/conversations/${c.id}`, { archived: true });
                  await convs.reload();
                }}
                className="px-1 text-xs text-muted hover:text-[var(--text)]"
                title="封存"
              >
                🗄
              </button>
              <button
                onClick={async () => {
                  if (!confirm("刪除這個對話？")) return;
                  await apiDelete(`/ai/conversations/${c.id}`);
                  if (activeId === c.id) setActiveId(null);
                  await convs.reload();
                }}
                className="px-1 text-xs text-muted hover:text-[#C92A2E]"
                title="刪除"
              >
                ✕
              </button>
            </div>
          ))}
          {!convs.loading && !convs.data?.conversations.length && <EmptyState icon="◌" title="還沒有對話" hint="建立一個對話開始問 Novi。" />}
        </div>
        <div className="mt-3 rounded-2xl border border-[#0E9F8A]/25 bg-[#EAF7F5] p-2.5">
          <div className="flex items-center gap-2"><NoviAvatar size={28} state="idle" /><div><p className="text-xs font-semibold">Novi 最新版</p><p className="text-[10px] text-muted">全站使用新版小機器人外觀 Novi</p></div></div>
        </div>
        <Button size="sm" variant="ghost" className="mt-2" full onClick={() => setShowMemory(true)}>
          ✦ Novi 記憶（{memory.data?.memory.length ?? 0}）
        </Button>
      </Card>

      <Card className="flex w-full min-w-0 max-w-full min-h-[70dvh] flex-col overflow-x-clip">
        {!activeId ? (
          <div className="flex flex-1 flex-col items-center justify-center gap-3 py-10 text-center">
            <NoviSticker kind={lateNight ? "night" : "hello"} size={96} />
            <p className="text-xl font-bold text-[#0B7A6B]">{lateNight ? "夜深了，先好好休息。" : "嗨，我是 Novi！"}</p>
            <p className="text-sm font-medium">選擇左側對話，或建立新對話</p>
            <p className="max-w-sm text-xs text-muted">Novi 支援八種模式，並且只有在你授權後才會讀取成績、錯題、計畫等資料。要求明確時，我會直接幫你完成；不清楚的地方，我會先問清楚再做。</p>
            <Button onClick={createConversation}>開始新對話</Button>
          </div>
        ) : (
          <>
            <div className="mb-3 flex flex-wrap items-center gap-2 border-b border-[var(--line)] pb-3">
              <NoviAvatar size={44} state={sending ? "thinking" : noviState} />
              <Select
                value={conv?.mode ?? "teacher"}
                onChange={async (e) => {
                  await apiPatch(`/ai/conversations/${activeId}`, { mode: e.target.value });
                  setConv((c) => (c ? { ...c, mode: e.target.value } : c));
                }}
                className="!w-auto !py-1.5 text-xs"
              >
                {MODES.map((m) => (
                  <option key={m.key} value={m.key}>
                    {m.label}
                  </option>
                ))}
              </Select>
              <Badge tone="cyan">目前：{activeMode.label}</Badge>
              <Select
                value={conv?.contextMaterialId ?? ""}
                onChange={async (e) => {
                  const v = e.target.value || null;
                  await apiPatch(`/ai/conversations/${activeId}`, { contextMaterialId: v });
                  setConv((c) => (c ? { ...c, contextMaterialId: v } : c));
                }}
                className="!w-auto !py-1.5 text-xs"
              >
                <option value="">不使用教材</option>
                {materials.data?.materials.map((m) => (
                  <option key={m.id} value={m.id}>
                    {m.title}
                  </option>
                ))}
              </Select>
              <div className="flex flex-wrap gap-1">
                {CONTEXT_OPTIONS.map((o) => {
                  const on = conv?.allowContext.includes(o.key);
                  return (
                    <button
                      key={o.key}
                      onClick={async () => {
                        const next = on ? (conv?.allowContext ?? []).filter((x) => x !== o.key) : [...(conv?.allowContext ?? []), o.key];
                        await apiPatch(`/ai/conversations/${activeId}`, { allowContext: next });
                        setConv((c) => (c ? { ...c, allowContext: next } : c));
                      }}
                      className={`rounded-full border px-2.5 py-1 text-[11px] font-semibold ${on ? "border-[#0E9F8A] bg-[#EAF7F5] text-[#0B7A6B]" : "border-[var(--line)] text-muted"}`}
                      title="授權 Novi 讀取這類資料"
                    >
                      {on ? "✓ " : ""}
                      {o.label}
                    </button>
                  );
                })}
              </div>
            </div>
            <div className="mb-3 rounded-2xl border border-[#7CC7E8]/50 bg-[#E3F3FB] px-3 py-2 text-xs leading-5 text-muted"><span className="font-semibold text-[#0B7A6B]">{activeMode.label}的用途：</span> {activeMode.description}</div>

            <div className="min-w-0 flex-1 space-y-3 overflow-y-auto scroll-thin pr-1">
              {!mathNoticeDismissed && activeId && <aside className="sticky top-0 z-10 rounded-2xl border border-amber-300/35 bg-[#FEF3C7] px-3.5 py-3 text-xs leading-5 text-[#92400e] shadow-[0_2px_0_#e2e8f0]" aria-label="數學解答準確度提醒">
                <div className="flex items-start justify-between gap-3"><p className="font-bold text-[#92400e]">📌 數學解答提醒</p><button type="button" className="shrink-0 rounded-lg border border-amber-200/30 px-2 py-1 text-[11px] font-semibold text-[#92400e] transition hover:bg-amber-200/10" onClick={() => { try { window.localStorage.setItem(`novi-math-notice-dismissed:${activeId}`, "1"); } catch { /* localStorage unavailable */ } setMathNoticeDismissed(true); }}>我了解了</button></div>
                <p className="mt-1">數學題的解答錯誤機率可能比其他科目高，原因是數學需要精確辨識符號、括號、次方、單位與題目條件；照片或手寫內容若模糊、題意不完整，或同一題有多種解法時，AI 也可能在推理步驟中出現計算或判斷偏差。</p>
                <p className="mt-1 text-[#92400e]/90">請把 Novi 的答案當作解題協助，務必逐步核對公式、代入與最後答案；重要作業或考試請再用課本、老師或計算機確認。數學解答若有不準確的地方，Novi 先跟你說聲抱歉 🙏 我們會持續改善。</p>
              </aside>}
              {loadingMsg && <Skeleton lines={4} />}
              {messages.length === 0 && !loadingMsg && (
                <>
                  <div className="flex items-end gap-2">
                    <NoviSticker kind="hello" size={56} />
                    <div className="min-w-0 max-w-[88%] rounded-3xl rounded-bl-md border border-[#0E9F8A]/20 bg-white px-4 py-3 text-sm leading-relaxed shadow-[0_2px_10px_rgba(14,159,138,0.08)]">
                      <p className="text-base font-bold text-[#0B7A6B]">嗨！把題目、文章或照片傳給我。</p>
                      <p className="mt-1 text-xs text-muted">想翻譯整篇文章就直接貼上來，我會整篇翻完，不會只翻一半。</p>
                    </div>
                  </div>
                  <div className="mt-2 flex flex-wrap gap-2 pl-14" aria-label="快速建議">
                    {QUICK_SUGGESTIONS.map((suggestion) => (
                      <button key={suggestion} type="button" disabled={sending} onClick={() => void send(suggestion)} className="focus-ring rounded-full border border-[#0E9F8A]/40 bg-white px-3 py-1.5 text-xs font-semibold text-[#0B7A6B] shadow-sm transition hover:bg-[#EAF7F5] disabled:opacity-50">
                        ✦ {suggestion}
                      </button>
                    ))}
                  </div>
                </>
              )}
              {messages.map((m) => (
                <div key={m.id} className={`flex items-end gap-2 ${m.role === "user" ? "justify-end" : "justify-start"}`}>
                  {m.role !== "user" && <NoviAvatar size={32} state={m.id === latestAssistantId ? noviState : "idle"} />}
                  <div className={`min-w-0 max-w-[88%] rounded-3xl border px-4 py-3 text-sm leading-relaxed [overflow-wrap:anywhere] ${m.role === "user" ? "rounded-br-md border-transparent bg-[#0E9F8A] text-white shadow-[0_2px_10px_rgba(14,159,138,0.25)]" : m.importance === "critical" ? "rounded-bl-md border-rose-300/60 bg-rose-400/15 text-[#C92A2E] shadow-[0_2px_0_#e2e8f0]" : m.importance === "important" ? "rounded-bl-md border-amber-300/50 bg-amber-400/12 text-[#92400e]" : "rounded-bl-md border-[#0E9F8A]/20 bg-white shadow-[0_2px_10px_rgba(14,159,138,0.08)]"}`}>
                    {m.attachment && <img src={m.attachment.previewUrl} alt={m.attachment.name} className="mb-2 max-h-64 max-w-full rounded-xl object-contain" />}
                    {m.role !== "user" && m.importance && m.importance !== "normal" && <p className={`mb-1 text-[10px] font-bold tracking-wide ${m.importance === "critical" ? "text-[#C92A2E]" : "text-[#92400e]"}`}>{m.importance === "critical" ? "⚠ 關鍵提醒" : "✦ 學習重點"}</p>}
                    <TypewriterChatText content={m.content} animate={m.role !== "user" && m.id === latestAssistantId} />
                    {m.action && (
                      <div className="mt-2 rounded-2xl border border-[#7CC7E8]/60 bg-[#E3F3FB] p-2.5 text-xs">
                        <p className="font-medium text-[#0B7A6B]">{ACTION_LABEL[m.action.type] ?? m.action.type} {m.action.type === "create_note" && <Badge tone="gold">Nova Pro 專屬</Badge>}</p>
                        {m.action.type === "create_note" && <p className="mt-0.5 text-[11px] text-[#0B7A6B]/80">AI 建立筆記需要有效的 Nova Pro 資格，系統會在執行時再次驗證。</p>}
                        {m.action.preview && <p className="mt-0.5 text-muted">{m.action.preview}</p>}
                        {actionStage?.messageId === m.id ? (
                          <p className="mt-1 flex items-center gap-1.5 text-[#0B7A6B]"><span className="h-2 w-2 animate-ping rounded-full bg-[#0E9F8A]" />{actionStage.label}…</p>
                        ) : failedActions[m.id] ? (
                          <div className="mt-1">
                            <p className="text-[#C92A2E]">執行失敗：{failedActions[m.id]}</p>
                            <Button size="sm" className="mt-1.5" onClick={() => void executeAction(m.id, m.action)}>重新執行</Button>
                          </div>
                        ) : m.actionStatus === "applied" ? (
                          <div className="flex flex-wrap items-center gap-2"><Badge tone="green">已完成</Badge>{m.action.type === "create_artifact" && <><p className="basis-full text-xs text-muted">{String(m.action.payload?.preview ?? "已完成產物整理")}</p>{m.action.payload?.downloadable ? <a className="text-xs text-[#0b6fa4] underline" href={String(m.action.payload?.openUrl ?? "#")} target="_blank" rel="noreferrer" download>開啟／下載</a> : <a className="text-xs text-[#0B7A6B] underline" href={String(m.action.payload?.studyCenterUrl ?? "/study?tab=visual-notes")}>前往學習中心預覽</a>}{Array.isArray(m.action.payload?.stickers) && m.action.payload.stickers.length > 0 && <p className="basis-full text-xs text-muted">已加入貼圖：{m.action.payload.stickers.map((kind) => STICKER_LABEL[String(kind)] ?? String(kind)).join("、")}</p>}{m.action.payload?.watermarked === true && <p className="basis-full text-xs text-muted">免費預覽版含有 StudyNova 浮水印。</p>}</>}</div>
                        ) : m.actionStatus === "rejected" ? (
                          <div className="flex flex-wrap items-center gap-2"><Badge tone="muted">已拒絕</Badge></div>
                        ) : (
                          <Button size="sm" className="mt-1.5" onClick={() => void executeAction(m.id, m.action)}>執行</Button>
                        )}
                      </div>
                    )}
                  </div>
                </div>
              ))}
              {(sending || actionStage) && (
                <div className="flex items-end gap-2" aria-live="polite">
                  <NoviAvatar size={32} state="thinking" />
                  <div className="flex items-center gap-2.5 rounded-3xl rounded-bl-md border border-[#0E9F8A]/20 bg-white px-4 py-3 shadow-[0_2px_10px_rgba(14,159,138,0.08)]">
                    <span className="flex items-center gap-1" aria-hidden="true"><span className="novi-typing-dot" /><span className="novi-typing-dot" style={{ animationDelay: ".15s" }} /><span className="novi-typing-dot" style={{ animationDelay: ".3s" }} /></span>
                    <span className="text-xs text-muted">Novi {actionStage?.label ?? chatStage}…</span>
                  </div>
                </div>
              )}
              {error && (
                <div className="flex items-start gap-2">
                  <NoviSticker kind="confused" size={44} />
                  <div className="min-w-0 flex-1"><ErrorState message={error} onRetry={() => setError(null)} /></div>
                </div>
              )}
              <div ref={bottom} />
            </div>

            <div className="mt-3 space-y-2 border-t border-[var(--line)] pt-3">
              <input ref={fileInput} type="file" accept="image/png,image/jpeg,image/webp,image/avif,image/heic,.pdf" multiple hidden onChange={(e) => void uploadAndAnalyze(e.target.files)} />
              {attachments.length > 0 && <details open className="rounded-2xl border border-[#0E9F8A]/40 bg-[#EAF7F5] p-2"><summary className="cursor-pointer text-xs font-semibold text-[#0B7A6B]">已加入 {attachments.length} 個檔案（可展開查看全部）</summary><div className="mt-2 grid gap-2 sm:grid-cols-2">{attachments.map((item) => <div key={item.contextId} className="flex items-center gap-2 rounded-lg border border-[#e2e8f0] bg-[#f1f5f9] p-2">{item.previewUrl ? <img src={item.previewUrl} alt={item.name} className="h-12 w-12 rounded-lg object-cover" /> : <span className="flex h-12 w-12 items-center justify-center rounded-lg bg-[#f1f5f9] text-lg">📎</span>}<span className="min-w-0 flex-1 truncate text-xs">{item.name}<span className="block text-[10px] text-muted">{item.status === "ready" ? "已記住於此對話" : "已加入，送出後會與對話關聯"}{item.detectedSubject ? ` · AI 判斷科目：${item.detectedSubject}` : ""}</span></span><button type="button" className="text-xs text-muted" onClick={() => void removeAttachment(item.contextId)}>移除</button></div>)}</div></details>}
              {analysisProgress && <div className="rounded-2xl border border-[#0E9F8A]/30 bg-[#EAF7F5] px-3 py-2"><div className="mb-1 flex items-center justify-between text-[11px]"><span className="text-[#0B7A6B]">{analysisProgress.label}</span><span className="text-muted">{analysisProgress.value}%</span></div><div className="h-2 overflow-hidden rounded-full bg-[#f1f5f9]"><div className="h-full rounded-full bg-[#0E9F8A] transition-all duration-500" style={{ width: `${analysisProgress.value}%` }} /></div><p className="mt-1 text-[10px] text-muted">圖片以私有雲端直傳，辨識期間請保持此頁開啟。</p></div>}
              {solutionResult && (
                <div className="rounded-2xl border border-[#0E9F8A]/30 bg-[#EAF7F5] px-3 py-2 text-xs leading-5">
                  <div className="mb-1 flex items-center justify-between"><span className="font-semibold text-[#0B7A6B]">共用 AI 分析 · {solutionResult.mode ?? "tutor"}{solutionResult.needsCrop ? " · 請裁切成單題" : ""}</span><button className="text-muted" onClick={() => setSolutionResult(null)}>關閉</button></div>
                  {solutionResult.reply && <p>{solutionResult.reply}</p>}
                  {solutionResult.hint && <p className="mt-1 text-[#E85A4A]">提示：{solutionResult.hint}</p>}
                  {!!solutionResult.steps?.length && <ol className="mt-1 list-decimal pl-5">{solutionResult.steps.map((step, index) => <li key={`${step}-${index}`}>{step}</li>)}</ol>}
                </div>
              )}
              <div className="flex min-w-0 items-center gap-2">
                <Button className="shrink-0" size="sm" variant="outline" loading={uploading} onClick={() => fileInput.current?.click()} title="加入圖片或檔案（每檔 18 MiB；科目由 AI 自動判斷）" aria-label="加入圖片或檔案">＋</Button>
                <Input
                  value={input}
                  onChange={(e) => setInput(e.target.value)}
                  onKeyDown={(e) => {
                    if (e.key === "Enter" && !e.shiftKey) {
                      e.preventDefault();
                      void send();
                    }
                  }}
                  placeholder="問 Novi 任何學習問題…"
                  disabled={sending}
                  className="min-w-0 flex-1 !rounded-full"
                />
                <Button className="shrink-0" loading={sending} onClick={send} disabled={!input.trim() && !attachments.length}>
                  送出
                </Button>
              </div>
              <p className="mt-1.5 text-center text-[10px] leading-4 text-muted">每檔 18 MiB{imageUploadQuota ? ` · 今日圖片：${imageUploadQuota.unlimited ? "不限量" : `${imageUploadQuota.used ?? 0}/${imageUploadQuota.limit ?? 0}，剩餘 ${imageUploadQuota.remaining ?? Math.max(0, (imageUploadQuota.limit ?? 0) - (imageUploadQuota.used ?? 0))}`}` : ""} · AI 回覆請雙重確認；請遵守 <a href="/terms" className="text-[#0E9F8A] underline">StudyNova 服務條款</a>。聊天室內容會經過安全審查。</p>
            </div>
          </>
        )}
      </Card>

      <Modal open={showMemory} onClose={() => setShowMemory(false)} title="Novi 長期記憶">
        <div className="mb-3 space-y-2 text-xs text-muted">
          <p>Novi 只會使用狀態為「啟用」且尚未過期的記憶。你可以查看來源、信心、暫停全部記憶，或匯出後自行保存。</p>
          <div className="flex flex-wrap gap-2">
            <Button
              size="sm"
              variant="ghost"
              onClick={async () => {
                await apiPost("/ai/memory/settings", { enabled: !memory.data?.memoryEnabled });
                await memory.reload();
              }}
            >
              {memory.data?.memoryEnabled ? "暫停全部記憶" : "恢復全部記憶"}
            </Button>
            <Button
              size="sm"
              variant="ghost"
              onClick={async () => {
                const result = await apiGet<{ exportedAt: string; memory: MemoryItem[] }>("/ai/memory/export");
                const blob = new Blob([JSON.stringify(result, null, 2)], { type: "application/json" });
                const url = URL.createObjectURL(blob);
                const anchor = document.createElement("a");
                anchor.href = url;
                anchor.download = "novi-memory-export.json";
                anchor.click();
                URL.revokeObjectURL(url);
              }}
            >
              匯出記憶
            </Button>
          </div>
        </div>
        <div className="space-y-1.5">
          {memory.data?.memory.map((m) => (
            <div key={m.id} className="glass-soft flex items-center justify-between gap-2 px-3 py-2 text-xs">
              <span className="min-w-0">
                <span className="font-medium">{m.key}</span>：<span className="text-muted">{m.value}</span>
                <span className="mt-1 block text-[10px] text-muted">{m.scope ?? "profile"} · 信心 {m.confidence ?? 50}% · {m.consentStatus === "paused" ? "已暫停" : "啟用中"}</span>
              </span>
              <button
                onClick={async () => {
                  await apiDelete(`/ai/memory/${m.id}`);
                  await memory.reload();
                }}
                className="shrink-0 text-[#C92A2E]"
              >
                刪除
              </button>
            </div>
          ))}
          {!memory.data?.memory.length && <EmptyState icon="🧠" title="還沒有記憶" hint="多和 Novi 聊聊，它會記住重要資訊。" />}
        </div>
      </Modal>

      <Modal open={Boolean(renaming)} onClose={() => setRenaming(null)} title="重新命名對話">
        <Field label="名稱">
          <Input value={renameText} onChange={(e) => setRenameText(e.target.value)} />
        </Field>
        <Button
          className="mt-3"
          full
          onClick={async () => {
            if (!renaming) return;
            await apiPatch(`/ai/conversations/${renaming.id}`, { title: renameText });
            setRenaming(null);
            await convs.reload();
          }}
        >
          儲存
        </Button>
      </Modal>
    </div>
  );
}
