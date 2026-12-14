/** Realtime Nova balance updates: any flow that earns/spends Nova
 *  dispatches this event with the server-returned balance; the header
 *  chip listens and updates immediately (Wei 2026-12-14). */
export const NOVA_BALANCE_EVENT = "studynova:nova-balance";

export function announceNovaBalance(balance: number) {
  if (typeof window === "undefined" || !Number.isFinite(balance)) return;
  window.dispatchEvent(new CustomEvent(NOVA_BALANCE_EVENT, { detail: { balance } }));
}
