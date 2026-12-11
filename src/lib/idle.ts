/**
 * Run work after first paint / when the browser is idle.
 * Non-essential shell work (theme fetch, gift polling, presence, install
 * prompts) must never compete with the first render, so it goes through
 * here instead of firing on mount. Falls back to a plain timeout where
 * requestIdleCallback is unavailable.
 */
export function onIdle(callback: () => void, fallbackMs = 2000): () => void {
  if (typeof window === "undefined") return () => undefined;
  const ric = (window as Window & { requestIdleCallback?: (cb: () => void, opts?: { timeout: number }) => number }).requestIdleCallback;
  if (typeof ric === "function") {
    const id = ric(callback, { timeout: fallbackMs });
    const cancel = (window as Window & { cancelIdleCallback?: (id: number) => void }).cancelIdleCallback;
    return () => {
      if (typeof cancel === "function") cancel(id);
    };
  }
  const timer = window.setTimeout(callback, fallbackMs);
  return () => window.clearTimeout(timer);
}
