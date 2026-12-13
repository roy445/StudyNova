/**
 * Smart email-address assessment shared by the register UI and server.
 *
 * Wei's rule: a real but uncommon domain must not be blocked merely for
 * being uncommon. If it can receive the 6-digit code and the user enters
 * that code, registration passes. This module therefore only:
 * - validates address syntax,
 * - suggests a correction for likely provider-domain typos
 *   (for example gmaip.com -> gmail.com) without silently rewriting it,
 * - blocks known disposable/temporary-mail domains.
 *
 * There is deliberately no provider whitelist. Legitimate regional Yahoo
 * domains and school/company/custom domains are allowed here; the server
 * additionally checks for a mail route and the code proves control.
 */

export type EmailAssessment = {
  ok: boolean;
  normalizedEmail: string;
  canonicalEmail: string;
  localPart: string;
  domain: string;
  disposable: boolean;
  suggestionDomain: string | null;
  suggestedEmail: string | null;
  reason: "invalid_syntax" | "disposable_domain" | null;
};

const LEGITIMATE_PROVIDER_DOMAINS = new Set([
  "gmail.com",
  "googlemail.com",
  "yahoo.com",
  "yahoo.com.tw",
  "yahoo.co.jp",
  "yahoo.co.uk",
  "yahoo.ca",
  "yahoo.com.au",
  "yahoo.com.hk",
  "yahoo.com.sg",
  "yahoo.co.in",
  "yahoo.de",
  "yahoo.fr",
  "yahoo.it",
  "yahoo.es",
  "ymail.com",
  "rocketmail.com",
  "hotmail.com",
  "hotmail.com.tw",
  "hotmail.co.uk",
  "hotmail.ca",
  "hotmail.com.au",
  "outlook.com",
  "outlook.com.tw",
  "outlook.co.uk",
  "outlook.ca",
  "outlook.com.au",
  "live.com",
  "live.com.tw",
  "live.co.uk",
  "live.ca",
  "live.com.au",
  "msn.com",
  "icloud.com",
  "me.com",
  "mac.com",
  "proton.me",
  "protonmail.com",
  "aol.com",
  "gmx.com",
  "gmx.de",
  "mail.com",
  "zoho.com",
  "qq.com",
  "163.com",
  "126.com",
  "sina.com",
  "sina.com.tw",
  "naver.com",
  "daum.net",
  "hanmail.net",
  "hinet.net",
  "seed.net.tw",
  "pchome.com.tw",
  "msa.hinet.net",
]);

const TYPO_TARGET_DOMAINS = [
  "gmail.com",
  "googlemail.com",
  "yahoo.com",
  "yahoo.com.tw",
  "yahoo.co.jp",
  "yahoo.co.uk",
  "yahoo.ca",
  "yahoo.com.au",
  "ymail.com",
  "rocketmail.com",
  "hotmail.com",
  "hotmail.com.tw",
  "outlook.com",
  "outlook.com.tw",
  "live.com",
  "msn.com",
  "icloud.com",
  "me.com",
  "mac.com",
  "proton.me",
  "protonmail.com",
  "aol.com",
  "gmx.com",
  "mail.com",
  "zoho.com",
  "qq.com",
  "163.com",
  "126.com",
  "naver.com",
  "daum.net",
  "hanmail.net",
] as const;

/**
 * Starter blocklist of known disposable/temporary-mail domains.
 * No public list is exhaustive; this stops the common throwaway services,
 * while the verification code remains the proof that a normal mailbox is
 * actually controlled by the registrant.
 */
export const DISPOSABLE_EMAIL_DOMAINS = new Set([
  "10minutemail.com",
  "10minutemail.net",
  "anonbox.net",
  "burnermail.io",
  "dispostable.com",
  "dropmail.me",
  "emailondeck.com",
  "fakeinbox.com",
  "fakemail.net",
  "getairmail.com",
  "getnada.com",
  "grr.la",
  "guerrillamail.biz",
  "guerrillamail.com",
  "guerrillamail.de",
  "guerrillamail.info",
  "guerrillamail.net",
  "guerrillamail.org",
  "guerrillamailblock.com",
  "inboxkitten.com",
  "mail-temp.com",
  "mail.tm",
  "mail7.io",
  "mailcatch.com",
  "maildrop.cc",
  "mailinator.com",
  "mailinator.net",
  "mailinator2.com",
  "mailnesia.com",
  "mailnull.com",
  "mintemail.com",
  "mohmal.com",
  "mytemp.email",
  "nada.email",
  "sharklasers.com",
  "spam4.me",
  "temp-mail.io",
  "temp-mail.org",
  "tempail.com",
  "tempinbox.com",
  "tempmail.com",
  "tempmail.net",
  "tempmailo.com",
  "tempr.email",
  "throwawaymail.com",
  "trashmail.com",
  "trashmail.de",
  "trashmail.net",
  "yopmail.com",
  "yopmail.fr",
  "yopmail.net",
]);

function isDisposableDomain(domain: string): boolean {
  if (DISPOSABLE_EMAIL_DOMAINS.has(domain)) return true;
  for (const blocked of DISPOSABLE_EMAIL_DOMAINS) {
    if (domain.endsWith(`.${blocked}`)) return true;
  }
  return false;
}

/** Damerau-Levenshtein distance, so gmial.com is one transposition from gmail.com. */
function editDistance(a: string, b: string): number {
  const rows = a.length + 1;
  const cols = b.length + 1;
  const dist = Array.from({ length: rows }, () => new Array<number>(cols).fill(0));
  for (let i = 0; i < rows; i += 1) dist[i][0] = i;
  for (let j = 0; j < cols; j += 1) dist[0][j] = j;
  for (let i = 1; i < rows; i += 1) {
    for (let j = 1; j < cols; j += 1) {
      const cost = a[i - 1] === b[j - 1] ? 0 : 1;
      dist[i][j] = Math.min(
        dist[i - 1][j] + 1,
        dist[i][j - 1] + 1,
        dist[i - 1][j - 1] + cost,
      );
      if (i > 1 && j > 1 && a[i - 1] === b[j - 2] && a[i - 2] === b[j - 1]) {
        dist[i][j] = Math.min(dist[i][j], dist[i - 2][j - 2] + cost);
      }
    }
  }
  return dist[a.length][b.length];
}

function typoSuggestion(domain: string): string | null {
  if (LEGITIMATE_PROVIDER_DOMAINS.has(domain)) return null;

  // A familiar provider stem with a mangled ending is almost certainly a
  // typo (gmail.con, gmail.cm, yahoo.com.tww). This is only a suggestion:
  // the user may confirm the original and still pass by entering the code.
  const stemTargets: Array<[string, string]> = [
    ["gmail.", "gmail.com"],
    ["googlemail.", "googlemail.com"],
    ["yahoo.", "yahoo.com"],
    ["hotmail.", "hotmail.com"],
    ["outlook.", "outlook.com"],
    ["icloud.", "icloud.com"],
    ["protonmail.", "protonmail.com"],
    ["proton.", "proton.me"],
  ];
  for (const [prefix, target] of stemTargets) {
    if (domain.startsWith(prefix) && domain !== target) {
      // Keep legitimate regional forms such as yahoo.com.tw / hotmail.com.tw.
      if (LEGITIMATE_PROVIDER_DOMAINS.has(domain)) return null;
      const closestRegional = [...LEGITIMATE_PROVIDER_DOMAINS]
        .filter((candidate) => candidate.startsWith(prefix))
        .sort((a, b) => editDistance(domain, a) - editDistance(domain, b))[0];
      return closestRegional && editDistance(domain, closestRegional) <= 2 ? closestRegional : target;
    }
  }

  let best: { domain: string; distance: number } | null = null;
  for (const target of TYPO_TARGET_DOMAINS) {
    if (Math.abs(domain.length - target.length) > 2) continue;
    const distance = editDistance(domain, target);
    if (!best || distance < best.distance) best = { domain: target, distance };
  }
  if (!best) return null;
  if (best.distance === 1) return best.domain;
  // Two edits only for longer domains sharing the first letter; this keeps
  // ordinary school/company domains from being nagged as provider typos.
  if (best.distance === 2 && domain.length >= 9 && domain[0] === best.domain[0]) {
    return best.domain;
  }
  return null;
}

function validSyntax(localPart: string, domain: string): boolean {
  if (!localPart || localPart.length > 64) return false;
  if (!domain || domain.length > 253) return false;
  if (localPart.startsWith(".") || localPart.endsWith(".") || localPart.includes("..")) return false;
  if (!/^[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]+$/.test(localPart)) return false;

  const labels = domain.split(".");
  if (labels.length < 2) return false;
  for (const label of labels) {
    if (!label || label.length > 63) return false;
    if (!/^[a-z0-9-]+$/.test(label)) return false;
    if (label.startsWith("-") || label.endsWith("-")) return false;
  }
  const tld = labels[labels.length - 1];
  if (!/^(?:[a-z]{2,63}|xn--[a-z0-9-]{2,59})$/.test(tld)) return false;
  return true;
}

export function assessEmailAddress(input: string): EmailAssessment {
  const normalizedEmail = input.trim().toLowerCase();
  const atCount = (normalizedEmail.match(/@/g) ?? []).length;
  const at = normalizedEmail.lastIndexOf("@");
  const localPart = at >= 0 ? normalizedEmail.slice(0, at) : "";
  const domain = at >= 0 ? normalizedEmail.slice(at + 1) : "";

  const base: EmailAssessment = {
    ok: false,
    normalizedEmail,
    canonicalEmail: normalizedEmail,
    localPart,
    domain,
    disposable: false,
    suggestionDomain: null,
    suggestedEmail: null,
    reason: "invalid_syntax",
  };

  if (
    normalizedEmail.length > 254 ||
    atCount !== 1 ||
    /[\s\u0000-\u001f\u007f]/.test(normalizedEmail) ||
    !validSyntax(localPart, domain)
  ) {
    return base;
  }

  const disposable = isDisposableDomain(domain);
  const suggestionDomain = disposable ? null : typoSuggestion(domain);
  return {
    ok: !disposable,
    normalizedEmail,
    canonicalEmail: normalizedEmail,
    localPart,
    domain,
    disposable,
    suggestionDomain,
    suggestedEmail: suggestionDomain ? `${localPart}@${suggestionDomain}` : null,
    reason: disposable ? "disposable_domain" : null,
  };
}
