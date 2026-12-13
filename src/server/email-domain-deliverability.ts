import { resolve4, resolve6, resolveMx } from "node:dns/promises";

/**
 * Mail-route check for registration domains.
 *
 * Wei's rule is "if it can be sent/received, let it pass", so this is not a
 * whitelist and rarity is never a reason to block. We only reject a domain
 * when DNS definitively says there is no mail route (no MX and no A/AAAA
 * implicit-MX fallback, or an RFC 7505 null MX). Temporary DNS failures
 * return "unknown" and registration proceeds to the real proof: SMTP send
 * plus entering the 6-digit code.
 */

export type MailRouteStatus = "deliverable" | "undeliverable" | "unknown";

export type MailRouteResult = {
  status: MailRouteStatus;
  method: "mx" | "implicit-mx" | "null-mx" | "none" | "dns-unknown";
};

export type DnsResolver = {
  resolveMx: (domain: string) => Promise<Array<{ exchange: string; priority: number }>>;
  resolve4: (domain: string) => Promise<string[]>;
  resolve6: (domain: string) => Promise<string[]>;
};

const defaultResolver: DnsResolver = { resolveMx, resolve4, resolve6 };
const cache = new Map<string, { expiresAt: number; result: MailRouteResult }>();
const CACHE_TTL_MS = 10 * 60_000;
const DNS_TIMEOUT_MS = 2_500;

function errorCode(error: unknown): string {
  return typeof error === "object" && error !== null && "code" in error
    ? String((error as { code?: unknown }).code ?? "")
    : "";
}

function isDefinitiveNoRecord(error: unknown): boolean {
  const code = errorCode(error);
  return code === "ENOTFOUND" || code === "ENODATA" || code === "NXDOMAIN";
}

async function withTimeout<T>(promise: Promise<T>, ms = DNS_TIMEOUT_MS): Promise<T> {
  let timer: ReturnType<typeof setTimeout> | undefined;
  try {
    return await Promise.race([
      promise,
      new Promise<T>((_resolve, reject) => {
        timer = setTimeout(() => {
          const error = new Error("DNS lookup timed out") as Error & { code: string };
          error.code = "ETIMEOUT";
          reject(error);
        }, ms);
      }),
    ]);
  } finally {
    if (timer) clearTimeout(timer);
  }
}

export async function checkMailRoute(
  domain: string,
  resolver: DnsResolver = defaultResolver,
  now = Date.now(),
): Promise<MailRouteResult> {
  const normalized = domain.trim().toLowerCase();
  const cached = cache.get(normalized);
  if (cached && cached.expiresAt > now) return cached.result;

  let result: MailRouteResult;
  try {
    const mx = await withTimeout(resolver.resolveMx(normalized));
    const usable = mx.filter((record) => record.exchange && record.exchange !== ".");
    if (usable.length > 0) {
      result = { status: "deliverable", method: "mx" };
    } else if (mx.some((record) => record.exchange === ".")) {
      result = { status: "undeliverable", method: "null-mx" };
    } else {
      result = await checkImplicitMx(normalized, resolver);
    }
  } catch (error) {
    if (isDefinitiveNoRecord(error)) {
      result = await checkImplicitMx(normalized, resolver);
    } else {
      // SERVFAIL/timeout/etc. must not falsely block a school/company domain.
      result = { status: "unknown", method: "dns-unknown" };
    }
  }

  cache.set(normalized, { expiresAt: now + CACHE_TTL_MS, result });
  return result;
}

async function checkImplicitMx(domain: string, resolver: DnsResolver): Promise<MailRouteResult> {
  const checks = await Promise.allSettled([
    withTimeout(resolver.resolve4(domain)),
    withTimeout(resolver.resolve6(domain)),
  ]);
  const hasAddress = checks.some(
    (check) => check.status === "fulfilled" && check.value.length > 0,
  );
  if (hasAddress) return { status: "deliverable", method: "implicit-mx" };

  const allDefinitive = checks.every(
    (check) =>
      check.status === "fulfilled" ||
      isDefinitiveNoRecord(check.reason),
  );
  return allDefinitive
    ? { status: "undeliverable", method: "none" }
    : { status: "unknown", method: "dns-unknown" };
}

export function clearMailRouteCacheForTests() {
  cache.clear();
}
