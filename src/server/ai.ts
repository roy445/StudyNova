import { and, eq, gte, sql } from "drizzle-orm";
import sharp from "sharp";
import { db } from "@/db";
import { aiProviderHealth, aiUsageLogs, memberships, platformSettings, users } from "@/db/schema";
import { fail, monthStart, nextUtcMonthStart, todayStr } from "./core";
import { notify } from "./notify";
import { nvidiaModelForFeature } from "./nvidia-ai";

export type ProviderName = "nvidia" | "nvidia_2" | "gemini_1" | "gemini_2" | "gemini_3" | "gemini_4" | "gemini_5" | "gemini_6" | "gemini_7" | "gemini_8" | "gemini_9" | "gemini_10" | "openai" | "openrouter" | "ollama";

export type ProviderConfig = {
  name: ProviderName;
  priority: number;
  model: string;
  apiKey?: string;
};

/** Both NVIDIA keys share endpoint/model/timeout; they differ only by key so
 * health/cooldown is tracked per key (nvidia = NVIDIA_API_KEY,
 * nvidia_2 = NVIDIA_API_KEY_2) and a cooled/rate-limited first key falls
 * through to the second before other providers. */
export function isNvidiaProvider(name: ProviderName): boolean {
  return name === "nvidia" || name === "nvidia_2";
}

export function nvidiaApiKeyCount(): number {
  return [process.env.NVIDIA_API_KEY, process.env.NVIDIA_API_KEY_2].filter((v) => cleanEnv(v)).length;
}

export type AiPart =
  | { kind: "text"; text: string }
  | { kind: "image"; mimeType: string; base64: string }
  | { kind: "audio"; mimeType: string; base64: string };

export type AiRequest = {
  feature: string;
  system?: string;
  parts: AiPart[];
  json?: boolean;
  maxOutputTokens?: number;
  /**
   * Long-form reply (e.g. a full-article translation). For NVIDIA ai_chat
   * this lifts the output ceiling from the NVIDIA_CHAT_MAX_OUTPUT_TOKENS
   * default (2048) to 4096 so a whole article is not cut mid-translation.
   * Server-side only; never accept it from a public client.
   */
  longForm?: boolean;
  temperature?: number;
  userId?: string | null;
  timeoutMs?: number;
  parallelProviders?: boolean;
  /** Server-side admin controls; never accept these values directly from a public client. */
  providerOverride?: ProviderName;
  bypassProviderHealth?: boolean;
};

export type AiResult = {
  text: string;
  provider: ProviderName;
  model: string;
  inputTokens: number;
  outputTokens: number;
  latencyMs: number;
  fallbackFrom: string;
  /** Provider stopped at the output-token limit: the reply may end mid-sentence. */
  truncated: boolean;
};

export type FailureCategory =
| "rate_limited"
| "quota_exhausted"
| "server_error"
| "bad_gateway"
| "service_unavailable"
| "gateway_timeout"
| "timeout"
  | "network"
  | "configuration"
  | "invalid_request"
  | "unknown";

const RETRYABLE: FailureCategory[] = ["rate_limited", "quota_exhausted", "server_error", "bad_gateway", "service_unavailable", "gateway_timeout", "timeout", "network"];
/** Short circuit-breaker per failure kind. Two minutes for every transient
 * failure meant high demand put ALL providers into cooldown at once and
 * chat stayed down after they had recovered. */
export function transientCooldownMs(category: FailureCategory): number {
  if (category === "rate_limited") return 60_000;
  if (category === "timeout" || category === "gateway_timeout" || category === "network") return 30_000;
  return 45_000;
}
const DEFAULT_PROVIDER_TIMEOUT_MS = 15_000;
const EXAM_PROVIDER_TIMEOUT_MS = 12_000;
const NVIDIA_PROVIDER_TIMEOUT_MS = 30_000;
const NVIDIA_CHAT_TIMEOUT_MS = 8_000;

/**
 * A transient circuit-breaker cooldown is a scheduling hint, not proof that
 * the provider is still unavailable. When every configured provider is
 * blocked only by a transient failure, probe them once so a recovered
 * provider can serve the request. Quota cooldowns remain hard stops.
 */
export function shouldProbeTransientCooldowns(states: Array<{ enabled?: boolean | null; cooldownUntil?: Date | string | null; lastFailureCategory?: string | null }>, now = new Date()) {
  const active = states.filter((state) => state.enabled !== false);
  if (!active.length) return false;
  return active.every((state) => {
    if (!state.cooldownUntil || new Date(state.cooldownUntil) <= now) return false;
    return state.lastFailureCategory !== "quota_exhausted";
  });
}

/**
 * A stored cooldown only means "cooling" while it is still in the future.
 * The health row is only cleared on a later success (or a manual clear), so
 * an expired timestamp must read as available — otherwise the admin pages
 * show a provider as cooling forever after a 2-minute transient cooldown.
 * The request router already treats expired cooldowns as available; this is
 * the same comparison, shared so the health display agrees with routing.
 */
export function isProviderCooling(cooldownUntil: Date | string | null | undefined, now = new Date()): boolean {
  if (!cooldownUntil) return false;
  return new Date(cooldownUntil) > now;
}

function cleanEnv(value?: string) {
  return value?.trim().replace(/^([\"']).*\1$/, (quoted) => quoted.slice(1, -1)).trim() || undefined;
}

function cleanModel(value?: string) {
  return (cleanEnv(value) || "gemini-3.6-flash").replace(/^models\//, "");
}

function isImageTask(req: AiRequest) {
  return req.parts.some((part) => part.kind === "image");
}

const AI_IMAGE_MAX_PIXELS = 50_000_000;
const AI_IMAGE_MAX_EDGE = 4096;

/**
 * Normalize every image once before provider fallback. Browsers may upload
 * HEIC/AVIF/WebP or an incorrect MIME label; Gemini and OpenAI-compatible
 * providers are much more reliable when they receive a decoded JPEG payload.
 */
export async function normalizeAiRequest(req: AiRequest): Promise<AiRequest> {
  let changed = false;
  const parts = await Promise.all(req.parts.map(async (part) => {
    if (part.kind !== "image" || !part.mimeType.toLowerCase().startsWith("image/")) return part;
    try {
      const input = Buffer.from(part.base64, "base64");
      if (!input.length) throw new Error("empty image payload");
      const maxEdge = isImageTask(req) ? 2048 : AI_IMAGE_MAX_EDGE;
      const output = await sharp(input, { limitInputPixels: AI_IMAGE_MAX_PIXELS })
        .rotate()
        .resize({ width: maxEdge, height: maxEdge, fit: "inside", withoutEnlargement: true })
        .jpeg({ quality: isImageTask(req) ? 78 : 88, mozjpeg: true })
        .toBuffer();
      changed = true;
      return { kind: "image" as const, mimeType: "image/jpeg", base64: output.toString("base64") };
    } catch (error) {
      console.error("[ai] image normalization failed", {
        mimeType: part.mimeType,
        error: error instanceof Error ? error.message : "unknown",
      });
      throw fail("AI_PROVIDER_ERROR", {
        message: "圖片格式無法解析，請改用清晰的 JPG 或 PNG 圖片後再試一次。",
        details: { category: "invalid_image" },
      });
    }
  }));
  return changed ? { ...req, parts } : req;
}

export function providerConfigs(): ProviderConfig[] {
  const geminiModel = cleanModel(process.env.GEMINI_MODEL);
  const nvidiaModel = cleanModel(process.env.NVIDIA_MODEL || "nvidia/nemotron-3.5-lightning-30b-a3b");
  return [
    { name: "nvidia", priority: 1, model: nvidiaModel, apiKey: cleanEnv(process.env.NVIDIA_API_KEY) },
    { name: "nvidia_2", priority: 2, model: nvidiaModel, apiKey: cleanEnv(process.env.NVIDIA_API_KEY_2) },
    {
      name: "gemini_1",
      priority: 3,
      model: geminiModel,
      apiKey: cleanEnv(process.env.GEMINI_API_KEY_1 || process.env.GOOGLE_GEMINI_API_KEY || process.env.GEMINI_API_KEY),
    },
    { name: "gemini_2", priority: 4, model: geminiModel, apiKey: cleanEnv(process.env.GEMINI_API_KEY_2) },
    { name: "gemini_3", priority: 5, model: geminiModel, apiKey: cleanEnv(process.env.GEMINI_API_KEY_3) },
    { name: "gemini_4", priority: 6, model: geminiModel, apiKey: cleanEnv(process.env.GEMINI_API_KEY_4) },
    { name: "gemini_5", priority: 7, model: geminiModel, apiKey: cleanEnv(process.env.GEMINI_API_KEY_5) },
    { name: "gemini_6", priority: 8, model: geminiModel, apiKey: cleanEnv(process.env.GEMINI_API_KEY_6) },
    { name: "gemini_7", priority: 9, model: geminiModel, apiKey: cleanEnv(process.env.GEMINI_API_KEY_7) },
    { name: "gemini_8", priority: 10, model: geminiModel, apiKey: cleanEnv(process.env.GEMINI_API_KEY_8) },
    { name: "gemini_9", priority: 11, model: geminiModel, apiKey: cleanEnv(process.env.GEMINI_API_KEY_9) },
    { name: "gemini_10", priority: 12, model: geminiModel, apiKey: cleanEnv(process.env.GEMINI_API_KEY_10) },
    {
      name: "openrouter",
      priority: 13,
      model: process.env.OPENROUTER_MODEL || "meta-llama/llama-3.3-70b-instruct:free",
      apiKey: process.env.OPENROUTER_API_KEY,
    },
    {
      name: "ollama",
      priority: 14,
      model: process.env.OLLAMA_MODEL || "llama3.2",
      apiKey: process.env.OLLAMA_API_KEY || (process.env.OLLAMA_BASE_URL ? "local" : undefined),
    },
    {
      name: "openai",
      priority: 15,
      model: process.env.OPENAI_MODEL || "gpt-4.1-mini",
      apiKey: process.env.OPENAI_API_KEY,
    },
  ];
}

export function aiConfigured(): boolean {
  return providerConfigs().some((p) => Boolean(p.apiKey));
}

export async function getAiProviderControl(): Promise<{ forceProvider: ProviderName | null }> {
  try {
    const row = (await db.select({ value: platformSettings.value }).from(platformSettings).where(eq(platformSettings.key, "ai_provider_control")).limit(1))[0];
    const value = row?.value;
    return { forceProvider: value && typeof value === "object" && !Array.isArray(value) && (value as Record<string, unknown>).forceProvider === "nvidia" ? "nvidia" : null };
  } catch (error) {
    console.error("[ai] provider control unavailable; using normal routing", error instanceof Error ? error.message : "unknown");
    return { forceProvider: null };
  }
}

class ProviderError extends Error {
  category: FailureCategory;
  reason: string;
  constructor(category: FailureCategory, message: string, reason = "") {
    super(message);
    this.category = category;
    this.reason = reason;
  }
}

function safeProviderReason(body: string) {
  const redact = (value: string) => {
    let out = value;
    for (const secret of [process.env.NVIDIA_API_KEY, process.env.NVIDIA_API_KEY_2, process.env.OPENAI_API_KEY, process.env.OPENROUTER_API_KEY, process.env.OLLAMA_API_KEY].map(cleanEnv).filter(Boolean) as string[]) out = out.split(secret).join("[redacted]");
    return out;
  };
  try {
    const parsed = JSON.parse(body) as { error?: { message?: string; status?: string } };
    return redact(String(parsed.error?.message || parsed.error?.status || "").replace(/AIza[0-9A-Za-z_-]{20,}/g, "[redacted]")).slice(0, 180);
  } catch {
    return redact(body.replace(/AIza[0-9A-Za-z_-]{20,}/g, "[redacted]")).replace(/\s+/g, " ").trim().slice(0, 180);
  }
}

export function categorizeProviderResponse(status: number, body: string): FailureCategory {
  if (status === 429) return /quota|exceeded your current quota|billing/i.test(body) ? "quota_exhausted" : "rate_limited";
  if (status === 502) return "bad_gateway";
  if (status === 503) return "service_unavailable";
  if (status === 504) return "gateway_timeout";
  if (status >= 500) return "server_error";
  if (status === 401 || status === 403) return "configuration";
  if (status === 400 && /(api[ _-]?key|invalid.*key|key.*valid|model.*not found)/i.test(body)) return "configuration";
  if (status === 404 && /model|not found/i.test(body)) return "configuration";
  if (status === 400 || status === 404 || status === 422) return "invalid_request";
  return "unknown";
}

export function providerRetryDelayMs(attempt: number, random = Math.random) {
  const base = Math.min(4_000, 350 * 2 ** Math.max(0, attempt));
  return Math.round(base * (0.75 + random() * 0.5));
}

/**
 * Student-facing wording for AI failures. Internal provider names, env vars
 * and admin-console instructions must never reach students (public copy uses
 * generic AI wording); diagnostics stay in server logs / health rows.
 */
export function aiUnavailableMessage(category: FailureCategory | "cooldown" | "disabled"): string {
  switch (category) {
    case "timeout":
    case "gateway_timeout":
      return "Novi 這次想太久了，還沒回覆。請再送一次；如果一直這樣，稍等一下再試。";
    case "quota_exhausted":
      return "AI 暫時沒辦法回覆，請稍後再試一次。";
    case "rate_limited":
      return "現在使用 AI 的人比較多，請稍等一下再送一次。";
    case "invalid_request":
      return "這次送出的內容沒辦法處理。圖片請改用清晰的 JPG、PNG 或 WebP，再試一次。";
    case "configuration":
    case "disabled":
    case "cooldown":
      return "AI 暫時無法使用，請稍後再試一次。";
    default:
      return "AI 暫時無法回覆，請稍後再試一次。";
  }
}

/**
 * Cap one attempt so it cannot eat the whole aggregate deadline and starve
 * the fallback providers behind it. When another provider is still untried,
 * reserve a slice of the remaining time for it.
 */
export function providerAttemptTimeoutMs(baseTimeoutMs: number, remainingMs: number, hasFallback: boolean): number {
  const remaining = Math.max(0, remainingMs);
  const reserve = hasFallback ? Math.min(6_000, Math.floor(remaining / 3)) : 0;
  return Math.max(0, Math.min(baseTimeoutMs, remaining - reserve));
}

function providerTimeoutMs(request: AiRequest, provider?: ProviderName) {
  if (request.timeoutMs) return request.timeoutMs;
  if (provider && isNvidiaProvider(provider)) {
    const configured = Number(request.feature === "ai_chat" ? process.env.NVIDIA_CHAT_TIMEOUT_MS : process.env.NVIDIA_TIMEOUT_MS);
    const fallback = request.feature === "ai_chat" ? NVIDIA_CHAT_TIMEOUT_MS : NVIDIA_PROVIDER_TIMEOUT_MS;
    return Number.isFinite(configured) ? Math.min(120_000, Math.max(3_000, configured)) : fallback;
  }
  return request.feature === "exam_prep_draft_analysis" || request.feature === "exam_prep_draft_analysis_quality_repair"
    ? EXAM_PROVIDER_TIMEOUT_MS
    : DEFAULT_PROVIDER_TIMEOUT_MS;
}

const estimate = (s: string) => Math.max(1, Math.ceil(s.length / 4));

export const AI_TOKEN_LIMITS = {
  free: { daily: 8_000, monthly: 120_000 },
  pro: { daily: 16_000, monthly: 240_000 },
} as const;

export type AiTokenBudget = {
  plan: "free" | "pro";
  daily: { used: number; limit: number; remaining: number; percent: number };
  monthly: { used: number; limit: number; remaining: number; percent: number };
  dailyResetAt: string;
  monthlyResetAt: string;
};

function nextTaipeiDayStart() {
  const next = new Date(`${todayStr()}T00:00:00+08:00`);
  next.setUTCDate(next.getUTCDate() + 1);
  return next;
}

function nextTaipeiMonthStart() {
  const now = new Date();
  const taipei = new Date(now.getTime() + 8 * 60 * 60_000);
  return new Date(Date.UTC(taipei.getUTCFullYear(), taipei.getUTCMonth() + 1, 1) - 8 * 60 * 60_000);
}

export function aiTokenLimits(isPro: boolean) {
  return isPro ? AI_TOKEN_LIMITS.pro : AI_TOKEN_LIMITS.free;
}

export async function getAiTokenBudget(userId: string): Promise<AiTokenBudget> {
  const membership = (await db.select({ tier: memberships.tier, expiresAt: memberships.expiresAt }).from(memberships).where(eq(memberships.userId, userId)).limit(1))[0];
  const isPro = membership?.tier === "pro" && (!membership.expiresAt || new Date(membership.expiresAt) > new Date());
  const limits = aiTokenLimits(isPro);
  const dayStart = new Date(`${todayStr()}T00:00:00+08:00`);
  const month = monthStart();
  const [dailyRows, monthlyRows] = await Promise.all([
    db.select({ total: sql<number>`coalesce(sum(${aiUsageLogs.inputTokens} + ${aiUsageLogs.outputTokens}), 0)::int` }).from(aiUsageLogs).where(and(eq(aiUsageLogs.userId, userId), gte(aiUsageLogs.createdAt, dayStart))),
    db.select({ total: sql<number>`coalesce(sum(${aiUsageLogs.inputTokens} + ${aiUsageLogs.outputTokens}), 0)::int` }).from(aiUsageLogs).where(and(eq(aiUsageLogs.userId, userId), gte(aiUsageLogs.createdAt, month))),
  ]);
  const used = { daily: Number(dailyRows[0]?.total ?? 0), monthly: Number(monthlyRows[0]?.total ?? 0) };
  const progress = (value: number, limit: number) => ({ used: value, limit, remaining: Math.max(0, limit - value), percent: Math.min(100, Math.round((value / limit) * 100)) });
  return { plan: isPro ? "pro" : "free", daily: progress(used.daily, limits.daily), monthly: progress(used.monthly, limits.monthly), dailyResetAt: nextTaipeiDayStart().toISOString(), monthlyResetAt: nextTaipeiMonthStart().toISOString() };
}

async function enforceAiTokenBudget(userId: string | null | undefined, request: AiRequest) {
  if (!userId) return;
  const budget = await getAiTokenBudget(userId);
  const inputText = `${request.system ?? ""}${request.parts.map((part) => part.kind === "text" ? part.text : `[${part.kind}]`).join("")}`;
  const estimated = estimate(inputText) + request.parts.filter((part) => part.kind !== "text").length * 1_500 + (request.maxOutputTokens ?? 2048);
  if (budget.daily.remaining < estimated || budget.monthly.remaining < estimated) {
    throw fail("QUOTA_EXHAUSTED", { message: `AI Token 額度不足：今日剩餘 ${budget.daily.remaining.toLocaleString()}，本月剩餘 ${budget.monthly.remaining.toLocaleString()}。`, details: { feature: request.feature, estimatedTokens: estimated, dailyRemaining: budget.daily.remaining, monthlyRemaining: budget.monthly.remaining, dailyResetAt: budget.dailyResetAt, monthlyResetAt: budget.monthlyResetAt } });
  }
}

// A provider must not hold the whole learning flow for a full minute. The
// caller can fall through to the next configured provider after 18 seconds.
async function fetchJson(url: string, init: RequestInit, timeoutMs = DEFAULT_PROVIDER_TIMEOUT_MS) {
  // timeoutMs is the TOTAL budget for this provider, retry included — a
  // 5xx retry must not double the wait and burn the fallback deadline.
  const budgetDeadline = Date.now() + timeoutMs;
  for (let attempt = 0; attempt < 2; attempt += 1) {
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), Math.max(1, budgetDeadline - Date.now()));
    try {
      const res = await fetch(url, { ...init, signal: controller.signal });
      const text = await res.text();
      if (!res.ok) {
        const error = new ProviderError(categorizeProviderResponse(res.status, text), `provider responded ${res.status}`, safeProviderReason(text));
        const retryDelay = providerRetryDelayMs(attempt);
        if (attempt === 0 && ["server_error", "bad_gateway", "service_unavailable", "gateway_timeout", "network"].includes(error.category) && budgetDeadline - Date.now() > retryDelay + 1_000) {
          await new Promise((resolve) => setTimeout(resolve, retryDelay));
          continue;
        }
        throw error;
      }
      try {
        return JSON.parse(text) as Record<string, unknown>;
      } catch {
        throw new ProviderError("unknown", "provider returned malformed payload");
      }
    } catch (err) {
      const error = err instanceof ProviderError
        ? err
        : err instanceof Error && err.name === "AbortError"
          ? new ProviderError("timeout", "provider timeout")
          : new ProviderError("network", "provider network error");
      const retryDelay = providerRetryDelayMs(attempt);
      if (attempt === 0 && ["network", "server_error", "bad_gateway", "service_unavailable", "gateway_timeout"].includes(error.category) && budgetDeadline - Date.now() > retryDelay + 1_000) {
        await new Promise((resolve) => setTimeout(resolve, retryDelay));
        continue;
      }
      throw error;
    } finally {
      clearTimeout(timer);
    }
  }
  throw new ProviderError("unknown", "provider request failed");
}

/* --------------------------------------------------------- providers */

async function callGemini(cfg: ProviderConfig, req: AiRequest): Promise<Omit<AiResult, "fallbackFrom">> {
  const started = Date.now();
  const parts = req.parts.map((p) =>
    p.kind === "text" ? { text: p.text } : { inlineData: { mimeType: p.mimeType, data: p.base64 } },
  );
  const body: Record<string, unknown> = {
    contents: [{ role: "user", parts }],
    generationConfig: {
      temperature: req.temperature ?? 0.6,
      maxOutputTokens: req.maxOutputTokens ?? 2048,
      ...(req.json ? { responseMimeType: "application/json" } : {}),
    },
  };
  if (req.system) body.systemInstruction = { parts: [{ text: req.system }] };

  const json = (await fetchJson(
    `https://generativelanguage.googleapis.com/v1beta/models/${cfg.model}:generateContent`,
    { method: "POST", headers: { "content-type": "application/json", "x-goog-api-key": cfg.apiKey! }, body: JSON.stringify(body) },
    providerTimeoutMs(req, cfg.name),
  )) as {
    candidates?: Array<{ content?: { parts?: Array<{ text?: string }> }; finishReason?: string }>;
    usageMetadata?: { promptTokenCount?: number; candidatesTokenCount?: number };
  };

  const text = (json.candidates?.[0]?.content?.parts ?? []).map((p) => p.text ?? "").join("").trim();
  if (!text) {
    const finishReason = json.candidates?.[0]?.finishReason ?? "none";
    console.warn("[ai] Gemini response had no usable content", { finishReason, candidates: json.candidates?.length ?? 0 });
    throw new ProviderError("server_error", `empty completion (finishReason=${finishReason}, candidates=${json.candidates?.length ?? 0})`);
  }
  return {
    text,
    provider: cfg.name,
    model: cfg.model,
    inputTokens: json.usageMetadata?.promptTokenCount ?? estimate(JSON.stringify(parts)),
    outputTokens: json.usageMetadata?.candidatesTokenCount ?? estimate(text),
    latencyMs: Date.now() - started,
    truncated: json.candidates?.[0]?.finishReason === "MAX_TOKENS",
  };
}

export type OpenAiCompatibleChoice = {
  message?: { content?: string | null; reasoning_content?: string | null };
  finish_reason?: string | null;
};

export type OpenAiCompatibleResponse = {
  choices?: OpenAiCompatibleChoice[];
  error?: unknown;
  usage?: { prompt_tokens?: number; completion_tokens?: number };
};

/**
 * Read the answer out of an OpenAI-compatible chat completion.
 *
 * Reasoning models (e.g. NVIDIA Nemotron 3.5 Lightning, whose thinking is on
 * by default) return their thinking in `reasoning_content`, apart from
 * `content`. When the reasoning chain uses up the whole max_tokens budget
 * the model reports empty `content` with `finish_reason: "length"` — that is
 * a token-budget cutoff, not a dead provider, so the reasoning text is the
 * usable output. When neither field has text, the thrown error carries the
 * response shape (finish reason, choice count) so the next failure can be
 * told apart from a timeout or an auth error instead of all looking like
 * a bare "empty completion".
 */
export function extractOpenAiCompatibleText(json: OpenAiCompatibleResponse): { text: string; truncated: boolean } {
  const choice = json.choices?.[0];
  const content = (choice?.message?.content ?? "").trim();
  if (content) return { text: content, truncated: choice?.finish_reason === "length" };
  const reasoning = (choice?.message?.reasoning_content ?? "").trim();
  if (reasoning) {
    console.warn("[ai] OpenAI-compatible response had empty content; using reasoning_content", {
      finishReason: choice?.finish_reason ?? null,
      reasoningChars: reasoning.length,
    });
    return { text: reasoning, truncated: choice?.finish_reason === "length" };
  }
  const diagnostic = [
    `finish_reason=${choice?.finish_reason ?? "none"}`,
    `choices=${json.choices?.length ?? 0}`,
    `reasoning=0 chars`,
    `errorField=${json.error ? "yes" : "no"}`,
  ].join(", ");
  console.warn("[ai] OpenAI-compatible response had no usable content", {
    finishReason: choice?.finish_reason ?? null,
    choices: json.choices?.length ?? 0,
    hasErrorField: Boolean(json.error),
    usage: json.usage ?? null,
  });
  throw new ProviderError("server_error", `empty completion (${diagnostic})`);
}

async function callOpenAiCompatible(cfg: ProviderConfig, req: AiRequest, endpoint: string): Promise<Omit<AiResult, "fallbackFrom">> {
  const started = Date.now();
  const requestedMaxTokens = req.maxOutputTokens ?? 2048;
  const nvidiaChatLimit = Number(process.env.NVIDIA_CHAT_MAX_OUTPUT_TOKENS || 2048);
  const chatCeiling = req.longForm ? 4096 : Math.max(256, Math.min(4096, nvidiaChatLimit));
  const maxOutputTokens = isNvidiaProvider(cfg.name) && req.feature === "ai_chat" && Number.isFinite(nvidiaChatLimit)
    ? Math.min(requestedMaxTokens, chatCeiling)
    : requestedMaxTokens;
  const content = req.parts.map((p) => {
    if (p.kind === "text") return { type: "text", text: p.text };
    if (p.kind === "image") return { type: "image_url", image_url: { url: `data:${p.mimeType};base64,${p.base64}` } };
    return { type: "input_audio", input_audio: { data: p.base64, format: p.mimeType.includes("wav") ? "wav" : "mp3" } };
  });
  const messages: Array<Record<string, unknown>> = [];
  if (req.system) messages.push({ role: "system", content: req.system });
  messages.push({ role: "user", content });

  const headers: Record<string, string> = {
    "content-type": "application/json",
    authorization: `Bearer ${cfg.apiKey}`,
  };
  if (cfg.name === "openrouter") {
    headers["HTTP-Referer"] = process.env.APP_URL || "https://studynova.ai";
    headers["X-Title"] = "StudyNova AI";
  }
  if (cfg.name === "ollama" && cfg.apiKey === "local") delete headers.authorization;

  const json = (await fetchJson(endpoint, {
    method: "POST",
    headers,
    body: JSON.stringify({
      model: cfg.model,
      messages,
      temperature: req.temperature ?? 0.6,
      max_tokens: maxOutputTokens,
      ...(req.json ? { response_format: { type: "json_object" } } : {}),
    }),
  }, providerTimeoutMs(req, cfg.name))) as OpenAiCompatibleResponse;

  const { text, truncated } = extractOpenAiCompatibleText(json);
  return {
    text,
    provider: cfg.name,
    model: cfg.model,
    inputTokens: json.usage?.prompt_tokens ?? estimate(JSON.stringify(content)),
    outputTokens: json.usage?.completion_tokens ?? estimate(text),
    latencyMs: Date.now() - started,
    truncated,
  };
}

/* ------------------------------------------------------- health state */

async function healthRow(name: ProviderName, model: string) {
  const rows = await db.select().from(aiProviderHealth).where(eq(aiProviderHealth.provider, name)).limit(1);
  if (rows[0]) return rows[0];
  const priority = providerConfigs().find((p) => p.name === name)?.priority ?? 9;
  const inserted = await db
    .insert(aiProviderHealth)
    .values({ provider: name, model, priority })
    .onConflictDoNothing()
    .returning();
  return inserted[0] ?? (await db.select().from(aiProviderHealth).where(eq(aiProviderHealth.provider, name)).limit(1))[0];
}

async function notifyIfAllProvidersQuotaCooled(configs: ProviderConfig[], feature: string) {
  try {
    const now = new Date();
    const health = await db.select({ provider: aiProviderHealth.provider, enabled: aiProviderHealth.enabled, cooldownUntil: aiProviderHealth.cooldownUntil, lastFailureCategory: aiProviderHealth.lastFailureCategory }).from(aiProviderHealth);
    const active = configs.filter((cfg) => health.some((row) => row.provider === cfg.name && row.enabled !== false));
    const cooled = active.length > 0 && active.every((cfg) => {
      const row = health.find((item) => item.provider === cfg.name);
      return row?.lastFailureCategory === "quota_exhausted" && row.cooldownUntil && new Date(row.cooldownUntil) > now;
    });
    if (!cooled) return;
    const admins = await db.select({ userId: users.userId }).from(users).where(sql`${users.status} = 'active' and ${users.role} in ('admin', 'owner')`);
    const month = now.toISOString().slice(0, 7);
    await Promise.all(admins.map((admin) => notify({
      userId: admin.userId,
      kind: "ai_provider",
      title: "AI Provider 配額已全部暫停",
      body: `目前所有已設定的 AI Provider 都已確認配額用完，功能會保留排隊；系統不會因高流量或逾時預防性停用。來源功能：${feature}`,
      link: "/admin/ai-quiz",
      dedupeKey: `ai-all-quota-cooled:${month}:${admin.userId}`,
    })));
  } catch (error) {
    console.error("[ai] failed to create all-provider cooldown notification", { feature, error: error instanceof Error ? error.message : "unknown" });
  }
}

async function logUsage(entry: {
  userId?: string | null;
  provider: string;
  model: string;
  feature: string;
  success: boolean;
  inputTokens?: number;
  outputTokens?: number;
  latencyMs?: number;
  fallbackFrom?: string;
  failureCategory?: string;
}) {
  await db.insert(aiUsageLogs).values({
    userId: entry.userId ?? null,
    provider: entry.provider,
    model: entry.model,
    feature: entry.feature,
    success: entry.success,
    inputTokens: entry.inputTokens ?? 0,
    outputTokens: entry.outputTokens ?? 0,
    latencyMs: entry.latencyMs ?? 0,
    fallbackFrom: entry.fallbackFrom ?? "",
    failureCategory: entry.failureCategory ?? "",
  });
}

/* --------------------------------------------------------- public API */

export async function runAi(req: AiRequest): Promise<AiResult> {
  // 速度：三組設定讀取互相獨立，平行跑（以前是一個一個 await）。
  // isImageTask 只看 parts 的 kind，normalize 不會改變 kind，所以直接用原始 req 算。
  const [normalizedReq, control, nvidiaModel] = await Promise.all([
    normalizeAiRequest(req),
    getAiProviderControl(),
    nvidiaApiKeyCount() > 0 ? nvidiaModelForFeature(req.feature, isImageTask(req)) : Promise.resolve(null),
  ]);
  const forcedProvider = req.providerOverride ?? control.forceProvider;
  // OCR must not inherit GEMINI_FAST_MODEL: production logs showed that the
  // general 3.6 model was quota-limited and intermittently overloaded. Use a
  // dedicated OCR override when provided, otherwise use the lightweight
  // multimodal default. This keeps OCR independent from text/chat tuning.
  const imageModel = cleanModel(process.env.GEMINI_OCR_MODEL || "gemini-3.5-flash-lite");
  const configs = providerConfigs()
    // The production account has already proved this model works for OCR,
    // while gemini-3.6-flash still times out for solution and memory flows.
    // Use the same known-good model for every Gemini feature so a text request
    // generated from an uploaded image does not silently fall back to 3.6.
    .map((config) => config.name.startsWith("gemini_") ? { ...config, model: imageModel } : config)
    .filter((c) => Boolean(c.apiKey) && !(isNvidiaProvider(c.name) && !nvidiaModel) && (!req.providerOverride || c.name === req.providerOverride || (req.providerOverride === "nvidia" && isNvidiaProvider(c.name))))
    .sort((a, b) => {
      const forced = (name: ProviderName) => name === forcedProvider || (forcedProvider === "nvidia" && isNvidiaProvider(name));
      if (forcedProvider && forced(a.name) && !forced(b.name)) return -1;
      if (forcedProvider && forced(b.name) && !forced(a.name)) return 1;
      return a.priority - b.priority;
    });

  if (!configs.length) {
    throw fail("AI_NOT_CONFIGURED", { message: "AI 暫時無法使用，請稍後再試一次。" });
  }

  if (req.parallelProviders) {
    const eligible = (await Promise.all(configs.map(async (cfg) => ({ cfg, health: await healthRow(cfg.name, cfg.model) })))).filter(({ health }) => {
      if (!req.bypassProviderHealth && health?.enabled === false) return false;
      return req.bypassProviderHealth || !health?.cooldownUntil || new Date(health.cooldownUntil) <= new Date();
    });
    if (!eligible.length) {
      await notifyIfAllProvidersQuotaCooled(configs, req.feature);
      throw fail("AI_ALL_UNAVAILABLE", { message: "AI 暫時無法回覆，工作會保留排隊，請稍後再試一次。" });
    }

    const attempts = await Promise.all(
      eligible.map(async ({ cfg }) => {
        try {
          const requestCfg = isNvidiaProvider(cfg.name) && nvidiaModel ? { ...cfg, model: nvidiaModel } : cfg;
          const out = requestCfg.name.startsWith("gemini_")
            ? await callGemini(requestCfg, req)
            : await callOpenAiCompatible(requestCfg, req, isNvidiaProvider(requestCfg.name) ? "https://integrate.api.nvidia.com/v1/chat/completions" : requestCfg.name === "openai" ? "https://api.openai.com/v1/chat/completions" : requestCfg.name === "ollama" ? `${process.env.OLLAMA_BASE_URL || "http://127.0.0.1:11434"}/v1/chat/completions` : "https://openrouter.ai/api/v1/chat/completions");
          return { cfg, out, error: null as ProviderError | null };
        } catch (error) {
          return { cfg, out: null, error: error instanceof ProviderError ? error : new ProviderError("unknown", "provider request failed") };
        }
      }),
    );
    const winner = attempts.find((attempt) => attempt.out)?.out;
    const winnerProvider = attempts.find((attempt) => attempt.out)?.cfg;
    for (const attempt of attempts) {
      if (attempt.out) {
        await db.update(aiProviderHealth).set({ lastSuccessAt: new Date(), cooldownUntil: null, model: attempt.cfg.model, updatedAt: new Date() }).where(eq(aiProviderHealth.provider, attempt.cfg.name));
        continue;
      }
      const category = attempt.error?.category ?? "unknown";
      await db.update(aiProviderHealth).set({ lastFailureAt: new Date(), lastFailureCategory: category, updatedAt: new Date(), ...(category === "quota_exhausted" ? { cooldownUntil: nextUtcMonthStart() } : {}) }).where(eq(aiProviderHealth.provider, attempt.cfg.name));
      await logUsage({ userId: req.userId, provider: attempt.cfg.name, model: attempt.cfg.model, feature: req.feature, success: false, failureCategory: category });
    }
    if (winner && winnerProvider) {
      const fallbackFrom = winnerProvider.priority > eligible[0].cfg.priority ? eligible.filter(({ cfg }) => cfg.priority < winnerProvider.priority).map(({ cfg }) => cfg.name).join(",") : "";
      await logUsage({ ...winner, userId: req.userId, feature: req.feature, success: true, fallbackFrom });
      return { ...winner, fallbackFrom };
    }
    throw fail("AI_ALL_UNAVAILABLE", { message: aiUnavailableMessage(attempts.find((a) => a.error)?.error?.category ?? "unknown") });
  }

  let fallbackFrom = "";
  let lastCategory: FailureCategory | "cooldown" | "disabled" = "unknown";
  let lastReason = "";
  let skippedProviders = "";
  // Large admin file generation needs more time than an interactive answer,
  // but must not spend that time retrying the same Gemini model with several
  // keys. The old 45s deadline caused gemini_2/3/4 to time out in sequence
  // before OpenAI/OpenRouter could be attempted.
  const deadline = Date.now() + (
    req.feature === "content_moderation"
      ? 8_000
      : req.feature === "daily_knowledge_generation"
        ? 18_000
        : req.feature === "admin_question_generation_file"
          ? 120_000
          : 45_000
  );
  const timedOutGeminiModels = new Set<string>();
  // Provider health is keyed by provider name, not by API-key fingerprint. If
  // an admin replaces all Gemini keys, an old quota cooldown must not prevent
  // OCR from probing the newly configured keys. Only bypass cooldowns when
  // every configured provider is currently blocked; disabled providers remain
  // disabled and are never probed.
  let forceProbeCooldown = false;
  if (!req.bypassProviderHealth) {
    const healthStates = await Promise.all(configs.map(async (cfg) => {
      try {
        return await healthRow(cfg.name, cfg.model);
      } catch {
        return undefined;
      }
    }));
    forceProbeCooldown = shouldProbeTransientCooldowns(healthStates.filter((health): health is NonNullable<typeof health> => Boolean(health)));
    if (forceProbeCooldown) {
      console.warn("[ai] forcing a provider probe because all configured providers have transient cooldown state", { feature: req.feature });
    }
  }

  for (let cfgIndex = 0; cfgIndex < configs.length; cfgIndex += 1) {
    const cfg = configs[cfgIndex];
    if (Date.now() >= deadline) {
      lastCategory = "timeout";
      lastReason = "AI provider aggregate deadline exceeded";
      break;
    }
    if (cfg.name.startsWith("gemini_") && timedOutGeminiModels.has(cfg.model)) {
      fallbackFrom = fallbackFrom || cfg.name;
      continue;
    }
    // 健康狀態／使用量是觀測資料；即使 production migration 尚未同步，也不能阻斷圖片分析本身。
    let health: Awaited<ReturnType<typeof healthRow>> | undefined;
    try {
      health = await healthRow(cfg.name, cfg.model);
    } catch (error) {
      console.error("[ai] provider health table unavailable; continuing without health state", { provider: cfg.name, error: error instanceof Error ? error.message : "unknown" });
    }
    if (!req.bypassProviderHealth && health && health.enabled === false) {
      skippedProviders = skippedProviders ? `${skippedProviders},${cfg.name}:disabled` : `${cfg.name}:disabled`;
      lastCategory = "disabled";
      lastReason = `provider ${cfg.name} is disabled`;
      console.warn("[ai] provider skipped because it is disabled", { provider: cfg.name, model: cfg.model, feature: req.feature });
      continue;
    }
    if (!req.bypassProviderHealth && !forceProbeCooldown && health?.cooldownUntil && new Date(health.cooldownUntil) > new Date()) {
      fallbackFrom = fallbackFrom || cfg.name;
      skippedProviders = skippedProviders ? `${skippedProviders},${cfg.name}:cooldown` : `${cfg.name}:cooldown`;
      lastCategory = "cooldown";
      lastReason = `provider ${cfg.name} is cooling down until ${new Date(health.cooldownUntil).toISOString()}`;
      console.warn("[ai] provider skipped because it is cooling down", { provider: cfg.name, model: cfg.model, feature: req.feature, cooldownUntil: health.cooldownUntil });
      continue;
    }
    try {
      const requestConfig = isNvidiaProvider(cfg.name) && nvidiaModel
        ? { ...cfg, model: nvidiaModel }
        : cfg.name.startsWith("gemini_") && isImageTask(normalizedReq)
          ? { ...cfg, model: imageModel }
          : cfg;
      const attemptReq: AiRequest = {
        ...normalizedReq,
        timeoutMs: providerAttemptTimeoutMs(
          providerTimeoutMs(normalizedReq, requestConfig.name),
          deadline - Date.now(),
          cfgIndex < configs.length - 1,
        ),
      };
      const out =
          requestConfig.name.startsWith("gemini_")
          ? await callGemini(requestConfig, attemptReq)
          : await callOpenAiCompatible(
              requestConfig,
              attemptReq,
              isNvidiaProvider(requestConfig.name)
                ? "https://integrate.api.nvidia.com/v1/chat/completions"
                : requestConfig.name === "openai"
                  ? "https://api.openai.com/v1/chat/completions"
                  : requestConfig.name === "ollama"
                    ? `${process.env.OLLAMA_BASE_URL || "http://127.0.0.1:11434"}/v1/chat/completions`
                    : "https://openrouter.ai/api/v1/chat/completions",
            );
      try {
        await db
          .update(aiProviderHealth)
          .set({ lastSuccessAt: new Date(), cooldownUntil: null, model: cfg.model, updatedAt: new Date() })
          .where(eq(aiProviderHealth.provider, cfg.name));
        await logUsage({ ...out, userId: req.userId, feature: req.feature, success: true, fallbackFrom });
      } catch (error) {
        console.error("[ai] provider telemetry write failed after successful completion", { provider: cfg.name, error: error instanceof Error ? error.message : "unknown" });
      }
      if (fallbackFrom) {
        console.warn("[ai] provider fallback succeeded", {
          feature: req.feature,
          fallbackFrom,
          provider: cfg.name,
          model: cfg.model,
          latencyMs: out.latencyMs,
        });
      }
      return { ...out, fallbackFrom };
    } catch (err) {
      const category: FailureCategory = err instanceof ProviderError ? err.category : "unknown";
      lastReason = err instanceof ProviderError ? err.reason || err.message : err instanceof Error ? err.message : "unknown";
      lastCategory = category;
      const logProviderFailure = RETRYABLE.includes(category) ? console.warn : console.error;
      logProviderFailure("[ai] provider attempt failed", { provider: cfg.name, model: cfg.model, feature: req.feature, category, reason: lastReason });
      // All Gemini keys for a feature point at the same model endpoint. A
      // timeout is therefore an endpoint/model latency problem, not a key
      // problem; trying gemini_3/4/5 would only burn the remaining deadline.
      if (category === "timeout" && cfg.name.startsWith("gemini_")) timedOutGeminiModels.add(cfg.model);
      try {
        await db
          .update(aiProviderHealth)
          .set({
            lastFailureAt: new Date(),
            lastFailureCategory: category,
            updatedAt: new Date(),
            // Quota exhaustion is cooled until the next UTC month. Transient
            // failures get a short circuit-breaker cooldown: they remain
            // retryable later, but concurrent queue jobs should use fallback
            // instead of repeatedly waiting on a known-slow provider.
            ...(category === "quota_exhausted"
              ? { cooldownUntil: nextUtcMonthStart() }
              : RETRYABLE.includes(category)
                ? { cooldownUntil: new Date(Date.now() + transientCooldownMs(category)) }
                : {}),
          })
          .where(eq(aiProviderHealth.provider, cfg.name));
        await logUsage({
          userId: req.userId,
          provider: cfg.name,
          model: cfg.model,
          feature: req.feature,
          success: false,
          failureCategory: category,
          fallbackFrom,
        });
      } catch (telemetryError) {
        console.error("[ai] provider telemetry write failed after provider error", { provider: cfg.name, category, error: telemetryError instanceof Error ? telemetryError.message : "unknown" });
      }
      if (!RETRYABLE.includes(category)) {
        // A configuration/unknown failure is specific to this provider;
        // the next configured provider may still work, so fall through
        // instead of failing the whole request. invalid_request is about
        // the student's content and would fail everywhere, so stop there.
        if (category !== "invalid_request" && cfgIndex < configs.length - 1) {
          fallbackFrom = fallbackFrom || cfg.name;
          continue;
        }
        throw fail("AI_PROVIDER_ERROR", { message: aiUnavailableMessage(category), details: { category } });
      }
      if (Date.now() >= deadline) {
        lastCategory = "timeout";
        lastReason = "AI provider aggregate deadline exceeded";
        break;
      }
      fallbackFrom = cfg.name;
    }
  }
  await notifyIfAllProvidersQuotaCooled(configs, req.feature);
  const message = aiUnavailableMessage(lastCategory);
  console.error("[ai] all providers unavailable", {
    feature: req.feature,
    category: lastCategory,
    reason: lastReason,
    skippedProviders,
  });
  throw fail("AI_ALL_UNAVAILABLE", { message, details: { category: lastCategory } });
}

export function extractJson<T>(raw: string | null | undefined, fallback: T): T {
  const cleaned = String(raw ?? "")
    .replace(/^\s*```(?:json|javascript|js)?\s*/i, "")
    .replace(/\s*```\s*$/i, "")
    .trim();
  const attempt = (s: string): T | null => {
    try {
      return JSON.parse(s) as T;
    } catch {
      return null;
    }
  };
  const direct = attempt(cleaned);
  if (direct !== null) return direct;

  // Find complete JSON values rather than slicing from the first `{` to the
  // last `}`. The latter breaks when the model includes multiple examples,
  // trailing prose, or braces inside a JSON string.
  for (let start = 0; start < cleaned.length; start += 1) {
    if (cleaned[start] !== "{" && cleaned[start] !== "[") continue;
    const stack: string[] = [];
    let inString = false;
    let escaped = false;
    for (let i = start; i < cleaned.length; i += 1) {
      const char = cleaned[i];
      if (inString) {
        if (escaped) escaped = false;
        else if (char === "\\") escaped = true;
        else if (char === '"') inString = false;
        continue;
      }
      if (char === '"') {
        inString = true;
        continue;
      }
      if (char === "{" || char === "[") stack.push(char);
      else if (char === "}" || char === "]") {
        const opener = stack[stack.length - 1];
        if ((char === "}" && opener !== "{") || (char === "]" && opener !== "[")) break;
        stack.pop();
        if (stack.length === 0) {
          const parsed = attempt(cleaned.slice(start, i + 1));
          if (parsed !== null) return parsed;
          break;
        }
      }
    }
  }
  return fallback;
}

export async function runAiJson<T>(req: AiRequest, fallback: T): Promise<{ data: T; meta: AiResult }> {
  const meta = await runAi({ ...req, json: true });
  return { data: extractJson<T>(meta.text, fallback), meta };
}

/* ------------------------------------------------------------ metrics */

export async function providerMetrics() {
  const since = monthStart();
  const usage = await db
    .select({
      provider: aiUsageLogs.provider,
      requests: sql<number>`count(*)::int`,
      success: sql<number>`sum(case when ${aiUsageLogs.success} then 1 else 0 end)::int`,
      failure: sql<number>`sum(case when ${aiUsageLogs.success} then 0 else 1 end)::int`,
      inputTokens: sql<number>`coalesce(sum(${aiUsageLogs.inputTokens}),0)::int`,
      outputTokens: sql<number>`coalesce(sum(${aiUsageLogs.outputTokens}),0)::int`,
      avgLatency: sql<number>`coalesce(avg(${aiUsageLogs.latencyMs}),0)::int`,
      fallbacks: sql<number>`sum(case when ${aiUsageLogs.fallbackFrom} <> '' then 1 else 0 end)::int`,
      timeouts: sql<number>`sum(case when ${aiUsageLogs.failureCategory} in ('timeout', 'gateway_timeout') then 1 else 0 end)::int`,
      rateLimits: sql<number>`sum(case when ${aiUsageLogs.failureCategory} in ('rate_limited', 'quota_exhausted') then 1 else 0 end)::int`,
      serverErrors: sql<number>`sum(case when ${aiUsageLogs.failureCategory} in ('server_error', 'bad_gateway', 'service_unavailable') then 1 else 0 end)::int`,
    })
    .from(aiUsageLogs)
    .where(gte(aiUsageLogs.createdAt, since))
    .groupBy(aiUsageLogs.provider);

  const health = await db.select().from(aiProviderHealth);
  const cfgs = providerConfigs();
  return cfgs.map((cfg) => {
    const u = usage.find((x) => x.provider === cfg.name);
    const h = health.find((x) => x.provider === cfg.name);
    const inputTokens = u?.inputTokens ?? 0;
    const outputTokens = u?.outputTokens ?? 0;
    const inRate = h?.inputRatePerMillion ?? 0.1;
    const outRate = h?.outputRatePerMillion ?? 0.4;
    return {
      provider: cfg.name,
      priority: cfg.priority,
      model: h?.model ?? cfg.model,
      configured: Boolean(cfg.apiKey),
      enabled: h?.enabled ?? true,
      requests: u?.requests ?? 0,
      success: u?.success ?? 0,
      failure: u?.failure ?? 0,
      inputTokens,
      outputTokens,
      avgLatencyMs: u?.avgLatency ?? 0,
      fallbacks: u?.fallbacks ?? 0,
      timeouts: u?.timeouts ?? 0,
      rateLimits: u?.rateLimits ?? 0,
      serverErrors: u?.serverErrors ?? 0,
      lastSuccessAt: h?.lastSuccessAt ?? null,
      lastFailureAt: h?.lastFailureAt ?? null,
      lastFailureCategory: h?.lastFailureCategory ?? "",
      // Expired cooldowns are reported as cleared: the stored row is only
      // reset on a later success, so without this the health page shows a
      // provider as cooling long after its 2-minute transient cooldown ended.
      cooldownUntil: isProviderCooling(h?.cooldownUntil) ? h?.cooldownUntil ?? null : null,
      estimatedCostUsd: Number(((inputTokens / 1_000_000) * inRate + (outputTokens / 1_000_000) * outRate).toFixed(4)),
      inputRatePerMillion: inRate,
      outputRatePerMillion: outRate,
    };
  });
}

export async function recentAiFailures(limit = 20) {
  return db
    .select()
    .from(aiUsageLogs)
    .where(and(eq(aiUsageLogs.success, false)))
    .orderBy(sql`${aiUsageLogs.createdAt} desc`)
    .limit(limit);
}
