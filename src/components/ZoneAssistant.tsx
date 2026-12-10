"use client";

import { useRef, useState } from "react";
import { NoviAvatar } from "@/components/brand";
import { Button } from "@/components/ui";
import { apiPost, errorMessage } from "@/lib/api";
import { ZONE_ASSISTANT_NAMES, type ZoneAssistantZone } from "@/lib/zone-assistant";

/**
 * IELTS / TOEIC 專區助理聊天室。
 * 顯示名稱來自 ZONE_ASSISTANT_NAMES：IELTS 助理是 Ivy，TOEIC 助理是 Victor。
 * 問候語「你好，我是 Ivy / Victor」由該名稱動態帶入；提示語與系統提示詞
 * 也維持各專區的教練設定不變。
 * 頭像：全站統一用小機器人 Novi（style A）——專區助理的臉也是 Novi，
 * 透過共用的 NoviAvatar 元件顯示 /brand/novi-stellar-avatar.png；
 * 不再使用另外兩張教練頭像（IELTS 青色學術教練、TOEIC 紫色商務教練）。
 */

export type ZoneAssistantContext = {
  setId?: string;
  questionIndex?: number;
  script?: string;
  question?: string;
};

export type ZoneAssistantProps = {
  zone: ZoneAssistantZone;
  /** 目前題目／聽力稿：有傳入時會出現「問這題」按鈕，助理講解會引用它作證據。 */
  context?: ZoneAssistantContext;
  onClose?: () => void;
  className?: string;
};

type ChatMessage = { role: "user" | "assistant"; content: string; citedEvidence?: string };

const ZONE_TONE: Record<ZoneAssistantZone, { hint: string }> = {
  ielts: {
    hint: "問雅思聽力、閱讀、寫作、口說：講解題目、分析錯誤、給備考策略。",
  },
  toeic: {
    hint: "問多益聽力、閱讀：講解題目、商務詞彙、估計分數（僅供參考）。",
  },
};

/**
 * 專區助理的頭像：全站統一用小機器人 Novi（style A），與 NoviAvatar 共用
 * 同一個圖檔；名稱仍顯示 Ivy／Victor，提示語與系統提示詞也不變。
 */
function CoachAvatar({ size = 40 }: { size?: number }) {
  return (
    <span className="shrink-0">
      <NoviAvatar size={size} />
    </span>
  );
}

export default function ZoneAssistant({ zone, context, onClose, className = "" }: ZoneAssistantProps) {
  const name = ZONE_ASSISTANT_NAMES[zone];
  const config = ZONE_TONE[zone];
  const [messages, setMessages] = useState<ChatMessage[]>([]);
  const [input, setInput] = useState("");
  const [sending, setSending] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const listRef = useRef<HTMLDivElement>(null);

  const hasContext = Boolean(context?.question || context?.script);

  async function send(text: string) {
    const message = text.trim();
    if (!message || sending) return;
    setSending(true);
    setError(null);
    setInput("");
    setMessages((prev) => [...prev, { role: "user", content: message }]);
    try {
      const result = await apiPost<{ reply: string; citedEvidence?: string }>("/zones/assistant/chat", {
        zone,
        message,
        context: hasContext ? context : undefined,
      });
      setMessages((prev) => [...prev, { role: "assistant", content: result.reply, citedEvidence: result.citedEvidence }]);
      requestAnimationFrame(() => listRef.current?.scrollTo({ top: listRef.current.scrollHeight }));
    } catch (err) {
      setError(errorMessage(err));
    } finally {
      setSending(false);
    }
  }

  return (
    <div className={`flex flex-col overflow-hidden rounded-2xl border border-[var(--mint-line)] bg-white ${className}`}>
      <div className="flex items-center gap-3 border-b border-[var(--mint-line)] px-4 py-3">
        <CoachAvatar />
        <div className="min-w-0 flex-1">
          <p className="truncate text-sm font-semibold">{name}</p>
          <p className="truncate text-xs text-[var(--mint-muted)]">{config.hint}</p>
        </div>
        {hasContext && (
          <Button
            onClick={() => void send("請講解這題")}
            disabled={sending}
            size="sm"
          >
            問這題
          </Button>
        )}
        {onClose && (
          <button type="button" onClick={onClose} aria-label="關閉助理" className="min-h-11 min-w-11 shrink-0 rounded-lg px-2 py-1 text-lg leading-none text-[var(--mint-muted)] hover:bg-[var(--mint-bg-soft)]">
            ×
          </button>
        )}
      </div>

      <div ref={listRef} className="zone-assistant-list max-h-[480px] min-h-[240px] flex-1 space-y-3 overflow-y-auto px-4 py-3">
        {messages.length === 0 && (
          <div className="flex items-start gap-3">
            <CoachAvatar size={32} />
            <div className="rounded-2xl rounded-tl-sm bg-[var(--mint-bg-soft)] px-3 py-2 text-sm whitespace-pre-wrap">
              你好，我是{name}。把題目或聽力稿貼給我，或按「問這題」直接問目前這題，我會引用題目原文講解；不確定的地方我會直接說不知道，不會亂猜。
            </div>
          </div>
        )}
        {messages.map((msg, index) => (
          <div key={index} className={`flex items-start gap-3 ${msg.role === "user" ? "flex-row-reverse" : ""}`}>
            {msg.role === "assistant" && <CoachAvatar size={32} />}
            <div className={`max-w-[85%] rounded-2xl px-3 py-2 text-sm whitespace-pre-wrap ${msg.role === "user" ? "rounded-tr-sm bg-[var(--mint-teal-dark)] text-white" : "rounded-tl-sm bg-[var(--mint-bg-soft)]"}`}>
              {msg.content}
              {msg.citedEvidence && (
                <div className="mt-2 border-t border-[var(--mint-line)] pt-2 text-xs opacity-80">
                  <p className="font-semibold">引用依據</p>
                  <p className="whitespace-pre-wrap">{msg.citedEvidence}</p>
                </div>
              )}
            </div>
          </div>
        ))}
        {sending && <p className="text-xs text-[var(--mint-muted)]">{name}思考中…</p>}
        {error && <p className="text-xs text-red-500">{error}</p>}
      </div>

      <div className="flex gap-2 border-t border-[var(--mint-line)] px-3 py-3">
        <input
          value={input}
          onChange={(event) => setInput(event.target.value)}
          onKeyDown={(event) => {
            if (event.key === "Enter" && !event.nativeEvent.isComposing) void send(input);
          }}
          placeholder={`問${name}…`}
          aria-label="輸入問題"
          className="h-11 min-w-0 flex-1 rounded-xl border border-[var(--mint-line)] bg-white px-3 text-sm outline-none focus:border-[var(--mint-teal)]"
        />
        <Button className="min-h-11" onClick={() => void send(input)} disabled={sending || !input.trim()}>
          送出
        </Button>
      </div>
    </div>
  );
}

/**
 * 浮動助理（像 Novi 一樣固定在右下角）：Ivy（IELTS）／Victor（TOEIC）。
 * 圓形按鈕 + 可開合的聊天面板，沿用上面同一個 ZoneAssistant 聊天室
 *（沒有 context，所以沒有「問這題」按鈕，是通用問答）。
 * 位置由 globals.css 的 .zone-assistant-fab／.zone-assistant-panel 控制：
 * 手機上按鈕坐在底下導覽列上方，不會擋到導覽；桌機在右下角。
 * 正式測驗區不渲染這個按鈕（測驗時不被打擾；測驗內已有帶題目 context
 * 的 ZoneAssistant）。
 */
export function ZoneAssistantFab({
  zone,
  open,
  onOpenChange,
}: {
  zone: ZoneAssistantZone;
  open: boolean;
  onOpenChange: (open: boolean) => void;
}) {
  const name = ZONE_ASSISTANT_NAMES[zone];
  return (
    <>
      {open && (
        <div className="zone-assistant-panel" role="dialog" aria-label={`${name}助理`}>
          <ZoneAssistant zone={zone} onClose={() => onOpenChange(false)} className="min-h-0 flex-1" />
        </div>
      )}
      <button
        type="button"
        onClick={() => onOpenChange(!open)}
        aria-label={open ? `關閉${name}助理` : `開啟${name}助理`}
        aria-expanded={open}
        className="zone-assistant-fab"
      >
        {open ? (
          <span aria-hidden="true" className="text-2xl leading-none">×</span>
        ) : (
          <NoviAvatar size={44} />
        )}
      </button>
    </>
  );
}
