"use client";

import { useCallback, useEffect, useRef, useState } from "react";
import { APP_VERSION } from "@/lib/app-version";
import { isNoviStatus, parseSseChunk, type NoviStatus } from "@/lib/novi-status";

export type ApiError = { code: string; message: string; hint?: string; requestId?: string; docs?: string; details?: unknown };

export class ApiRequestError extends Error {
  code: string;
  hint: string;
  requestId: string;
  docs: string;
  status: number;
  details?: unknown;
  constructor(err: ApiError, status: number) {
    super(err.message);
    this.name = "ApiRequestError";
    this.code = err.code || "SN-SYS-9901";
    this.hint = err.hint ?? "";
    this.requestId = err.requestId ?? "";
    this.docs = err.docs ?? `/faq?code=${encodeURIComponent(err.code || "SN-SYS-9901")}`;
    this.status = status;
    this.details = err.details;
  }
  /** 顯示給使用者的完整訊息（含專屬錯誤代碼） */
  get display() {
    return [
      `${this.message}（${this.code}）`,
      this.hint,
      this.requestId ? `追蹤編號：${this.requestId}` : "",
    ].filter(Boolean).join("；");
  }
}

// Entry data is reused for 60s: the shell refetches on focus/sync, but a
// silent reload must not hit the network again when the data is still
// fresh. Explicit reloads bypass the cache (see useApi.reload) so a user
// who taps "再試一次" always gets a live answer.
const GET_CACHE_TTL_MS = 60_000;
// Slow-changing catalogues stay client-cached 5 minutes: every refetch is a
// function invocation + origin transfer, and these lists do not change
// minute-to-minute. Balances/notifications keep the 60s default.
const LONG_CACHE_PREFIXES = ["/announcements", "/exam-hubs", "/exam-vocabulary", "/vocabulary", "/feature-gates", "/releases", "/support/faq", "/customization", "/giftbox/live", "/leaderboard"];
function ttlFor(path: string) { return LONG_CACHE_PREFIXES.some((p) => path.startsWith(p)) ? 300_000 : GET_CACHE_TTL_MS; }
const GET_CACHE = new Map<string, { expiresAt: number; value: unknown }>();
const GET_INFLIGHT = new Map<string, Promise<unknown>>();
const LAST_SHELL_REFRESH = new Map<string, number>();

function refreshOutdatedClient(status: number) {
  if (typeof window === "undefined" || status !== 426) return;
  const key = "studynova:auto-updated-version";
  if (sessionStorage.getItem(key)) return;
  sessionStorage.setItem(key, "pending");
  void navigator.serviceWorker?.getRegistration().then((registration) => registration?.update()).catch(() => undefined);
  window.setTimeout(() => window.location.reload(), 80);
}

function clientSessionKey() {
  if (typeof window === "undefined") return "";
  try {
    const key = "studynova:analytics-session";
    const existing = sessionStorage.getItem(key);
    if (existing) return existing;
    const created = globalThis.crypto?.randomUUID?.() ?? `${Date.now()}-${Math.random().toString(36).slice(2)}`;
    sessionStorage.setItem(key, created);
    return created;
  } catch {
    return "";
  }
}

export function clientVersionHeaders(): Record<string, string> {
  const headers: Record<string, string> = { "x-studynova-version": APP_VERSION };
  const session = clientSessionKey();
  if (session) headers["x-studynova-session"] = session;
  return headers;
}

async function parse<T>(res: Response): Promise<T> {
  refreshOutdatedClient(res.status);
  const contentType = res.headers.get("content-type") ?? "";
  if (!contentType.includes("application/json")) {
    if (!res.ok) {
      throw new ApiRequestError(
        {
          code: res.headers.get("x-studynova-error") || `SN-HTTP-${res.status}`,
          message: `伺服器回應 ${res.status}`,
          hint: "請稍後再試；若持續發生請附上錯誤代碼回報問題。",
          requestId: res.headers.get("x-request-id") ?? "",
        },
        res.status,
      );
    }
    return (await res.text()) as unknown as T;
  }
  const json = (await res.json()) as { ok: boolean; data?: T; error?: ApiError };
  if (!res.ok || !json.ok) {
    throw new ApiRequestError(json.error ?? { code: "SN-SYS-9901", message: "未知錯誤" }, res.status);
  }
  return json.data as T;
}

export async function apiGet<T>(path: string, options: { fresh?: boolean } = {}): Promise<T> {
  const fresh = options.fresh === true;
  const cached = fresh ? undefined : GET_CACHE.get(path);
  if (cached && cached.expiresAt > Date.now()) return cached.value as T;
  if (!fresh && cached) GET_CACHE.delete(path);
  const inflight = fresh ? undefined : GET_INFLIGHT.get(path);
  if (inflight) return inflight as Promise<T>;
  const request = (async () => {
    const res = await fetch(`/api/v1${path}`, { credentials: "same-origin", headers: clientVersionHeaders() });
    const value = await parse<T>(res);
    if (!fresh) GET_CACHE.set(path, { expiresAt: Date.now() + ttlFor(path), value });
    return value;
  })();
  if (!fresh) GET_INFLIGHT.set(path, request);
  try {
    return await request;
  } finally {
    if (!fresh && GET_INFLIGHT.get(path) === request) GET_INFLIGHT.delete(path);
  }
}

export async function apiSend<T>(path: string, method: "POST" | "PATCH" | "PUT" | "DELETE", body?: unknown, options: { keepCache?: boolean } = {}): Promise<T> {
  // Analytics/presence beacons must not wipe the GET cache: they fire on
  // page views and forced every shell panel to refetch from origin.
  if (!options.keepCache) GET_CACHE.clear();
  const headers = new Headers(clientVersionHeaders());
  if (!(body instanceof FormData)) headers.set("content-type", "application/json");
  const res = await fetch(`/api/v1${path}`, {
    method,
    credentials: "same-origin",
    headers,
    body: body instanceof FormData ? body : body === undefined ? undefined : JSON.stringify(body),
  });
  return parse<T>(res);
}

/**
 * POST 並即時收伺服器狀態事件（Novi 思考／查看專區／生圖…）。
 * 狀態只來自伺服器真的做到那一步送出的事件；完成回傳與 apiPost
 * 相同的 data，失敗丟一樣的 ApiRequestError。舊伺服器若回 JSON
 * 也能用（沒有狀態事件而已）。
 */
export async function apiPostStream<T>(path: string, body: unknown, onStatus: (status: NoviStatus) => void): Promise<T> {
  GET_CACHE.clear();
  const headers = new Headers(clientVersionHeaders());
  headers.set("content-type", "application/json");
  headers.set("accept", "text/event-stream");
  const res = await fetch(`/api/v1${path}`, {
    method: "POST",
    credentials: "same-origin",
    headers,
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  refreshOutdatedClient(res.status);
  const contentType = res.headers.get("content-type") ?? "";
  if (!contentType.includes("text/event-stream") || !res.body) return parse<T>(res);
  const reader = res.body.getReader();
  const decoder = new TextDecoder();
  let buffer = "";
  const outcome: { done: { value: T } | null; failure: ApiError | null } = { done: null, failure: null };
  const handle = (events: Array<{ event: string; data: unknown }>) => {
    for (const { event, data } of events) {
      if (event === "status" && isNoviStatus(data)) onStatus(data);
      else if (event === "done") outcome.done = { value: data as T };
      else if (event === "error") outcome.failure = data as ApiError;
    }
  };
  for (;;) {
    const { value, done: eof } = await reader.read();
    if (eof) break;
    buffer += decoder.decode(value, { stream: true });
    const parsed = parseSseChunk(buffer);
    buffer = parsed.rest;
    handle(parsed.events);
  }
  buffer += decoder.decode();
  if (buffer.trim()) handle(parseSseChunk(`${buffer}\n\n`).events);
  if (outcome.failure) throw new ApiRequestError(outcome.failure, res.status);
  if (!outcome.done) throw new ApiRequestError({ code: "SN-SYS-9901", message: "連線中斷，Novi 沒有回完", hint: "請重新送出一次。", docs: "/faq?code=SN-SYS-9901" }, res.status);
  return outcome.done.value;
}

export const apiPost = <T,>(path: string, body?: unknown) => apiSend<T>(path, "POST", body);
export const apiPatch = <T,>(path: string, body?: unknown) => apiSend<T>(path, "PATCH", body);
export const apiPut = <T,>(path: string, body?: unknown) => apiSend<T>(path, "PUT", body);
export const apiDelete = <T,>(path: string, body?: unknown) => apiSend<T>(path, "DELETE", body);

export function trackAnalytics(eventName: string, data: { route?: string; durationMs?: number | null; metadata?: Record<string, string | number | boolean | null> } = {}) {
  if (typeof window === "undefined") return;
  try {
    const sessionKey = clientSessionKey();
    if (!sessionKey) return;
    void apiSend("/analytics/events", "POST", { events: [{ eventName, sessionKey, route: data.route ?? window.location.pathname, durationMs: data.durationMs ?? null, metadata: data.metadata ?? {} }] }, { keepCache: true }).catch(() => undefined);
  } catch {
    /* analytics must never affect the learning experience */
  }
}

export type QueryState<T> = {
  data: T | null;
  loading: boolean;
  error: string | null;
  errorCode: string | null;
  reload: () => Promise<void>;
  setData: (updater: (prev: T | null) => T | null) => void;
};

export function useApi<T>(path: string | null, deps: unknown[] = []): QueryState<T> {
  const [data, setData] = useState<T | null>(null);
  const [loading, setLoading] = useState(Boolean(path));
  const [error, setError] = useState<string | null>(null);
  const [errorCode, setErrorCode] = useState<string | null>(null);
  const mounted = useRef(true);
  const updateData = useCallback((updater: (prev: T | null) => T | null) => setData((prev) => updater(prev)), []);

  useEffect(() => {
    mounted.current = true;
    return () => {
      mounted.current = false;
    };
  }, []);

  const load = useCallback(async (silent = false, fresh = false) => {
    if (!path) {
      setLoading(false);
      return;
    }
    if (!silent) setLoading(true);
    setError(null);
    setErrorCode(null);
    try {
      const result = await apiGet<T>(path, { fresh });
      if (mounted.current) setData(result);
    } catch (err) {
      if (mounted.current) {
        const info = errorInfo(err);
        setError([info.message, info.code ? `錯誤代碼：${info.code}` : "", info.hint, info.requestId ? `追蹤編號：${info.requestId}` : ""].filter(Boolean).join("；"));
        setErrorCode(info.code);
      }
    } finally {
      if (mounted.current && !silent) setLoading(false);
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps, react-hooks/use-memo
  }, [path, ...deps]);

  useEffect(() => {
    void load();
  }, [load]);

  useEffect(() => {
    if (typeof window === "undefined" || !path) return;
    const refreshFromShell = () => {
      if (document.visibilityState !== "visible") return;
      const activeTag = document.activeElement?.tagName;
      if (activeTag === "INPUT" || activeTag === "TEXTAREA" || activeTag === "SELECT") return;
      const now = Date.now();
      // Quiet the shell: focus/sync/online refetches are throttled to one
      // per minute, and a silent reload never forces the network while the
      // 60s GET cache is still fresh — apiGet serves the cached value.
      if (now - (LAST_SHELL_REFRESH.get(path) ?? 0) < 60_000) return;
      LAST_SHELL_REFRESH.set(path, now);
      void load(true);
    };
    const refreshOnVisibility = () => { if (document.visibilityState === "visible") refreshFromShell(); };
    const refreshOnStorage = (event: StorageEvent) => { if (!event.key || event.key.startsWith("studynova:")) refreshFromShell(); };
    window.addEventListener("studynova:sync", refreshFromShell);
    window.addEventListener("focus", refreshFromShell);
    window.addEventListener("online", refreshFromShell);
    document.addEventListener("visibilitychange", refreshOnVisibility);
    window.addEventListener("storage", refreshOnStorage);
    return () => {
      window.removeEventListener("studynova:sync", refreshFromShell);
      window.removeEventListener("focus", refreshFromShell);
      window.removeEventListener("online", refreshFromShell);
      document.removeEventListener("visibilitychange", refreshOnVisibility);
      window.removeEventListener("storage", refreshOnStorage);
    };
  }, [load, path]);

  // An explicit reload always bypasses the GET cache: the user asked for
  // fresh data (retry button, pull-to-refresh), so it must not serve a
  // cached answer. Stable identity so effects that depend on it (e.g. a
  // polling interval) are not reset on every render.
  const reload = useCallback(() => load(false, true), [load]);

  return {
    data,
    loading,
    error,
    errorCode,
    reload,
    setData: updateData,
  };
}

export function useAsyncAction<TArgs extends unknown[], TResult>(fn: (...args: TArgs) => Promise<TResult>) {
  const [pending, setPending] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const run = useCallback(
    async (...args: TArgs): Promise<TResult | null> => {
      setPending(true);
      setError(null);
      try {
        return await fn(...args);
      } catch (err) {
        setError(errorMessage(err));
        return null;
      } finally {
        setPending(false);
      }
    },
    [fn],
  );
  return { run, pending, error, setError };
}

export function errorMessage(err: unknown): string {
  if (err instanceof ApiRequestError) return err.display;
  if (err instanceof Error) {
    // 原始驗證/程式錯誤（zod JSON、invalid_value 等）不直接丟給學生看。
    if (/invalid_value|invalid_type|\[\s*\{|ZodError|expected one of/i.test(err.message)) return "系統發生錯誤，請稍後再試（SN-SYS-9901）";
    return err.message;
  }
  return "發生未知錯誤（SN-SYS-9901）";
}

export function errorInfo(err: unknown): { message: string; code: string; hint: string; requestId: string } {
  if (err instanceof ApiRequestError) return { message: err.message, code: err.code, hint: err.hint, requestId: err.requestId };
  return {
    message: err instanceof Error ? err.message : "發生未知錯誤",
    code: "SN-SYS-9901",
    hint: "請重新整理頁面後再試一次。",
    requestId: "",
  };
}

/** 產生「回報問題」連結，自動帶入錯誤代碼與追蹤編號 */
export function reportLink(err: unknown, topic?: string): string {
  const info = errorInfo(err);
  const p = new URLSearchParams({ code: info.code });
  if (info.requestId) p.set("requestId", info.requestId);
  if (topic) p.set("topic", topic);
  return `/support?${p.toString()}`;
}

export async function shareContent(payload: { title: string; text: string; url: string }) {
  const nav = navigator as Navigator & { share?: (data: ShareData) => Promise<void> };
  if (nav.share) {
    try {
      await nav.share(payload);
      return "shared";
    } catch {
      return "cancelled";
    }
  }
  await navigator.clipboard.writeText(`${payload.title}\n${payload.text}\n${payload.url}`);
  return "copied";
}
