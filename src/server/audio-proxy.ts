import { signObjectUrl, verifyObjectSignature } from "./storage";

/**
 * Short-lived listening-audio proxy URLs (anti-download).
 *
 * The real audio (Vercel Blob / storage-object URL) is NEVER sent to a
 * client. A set's segment only ever exposes a proxy URL of the form:
 *
 *   /api/audio/listening?set=<setId>&q=<qIndex>&exp=<unixSec>&sig=<hmac>&v=<viewerId>
 *
 * Signing reuses the exact HMAC pattern in src/server/storage.ts
 * (signObjectUrl / verifyObjectSignature) with objectId
 * `listening-audio:<setId>:<qIndex>` — no new secret, no second scheme.
 * The proxy route (src/app/api/audio/listening/route.ts) verifies the
 * token, checks the viewer matches the logged-in session, then fetches
 * the stored audio server-side and streams it back with
 * `content-disposition: inline` and NO filename.
 */

/** Default proxy-URL lifetime: 30 minutes (long enough for one set). */
export const LISTENING_AUDIO_TTL_SEC = 1800;

function listeningAudioObjectId(setId: string, qIndex: number): string {
  return `listening-audio:${setId}:${qIndex}`;
}

/**
 * Sign a proxy URL for one segment's audio, bound to one viewer.
 * signObjectUrl returns `/api/files/<objectId>?exp=&sig=&v=`; only the
 * query string (exp/sig/v) is reused — the path is the listening proxy.
 */
export function signListeningAudioUrl(setId: string, qIndex: number, viewerId: string, ttlSec = LISTENING_AUDIO_TTL_SEC): string {
  const signed = signObjectUrl(listeningAudioObjectId(setId, qIndex), viewerId, ttlSec);
  const query = new URL(signed, "http://localhost").search;
  return `/api/audio/listening?set=${encodeURIComponent(setId)}&q=${qIndex}${query ? `&${query.slice(1)}` : ""}`;
}

/** Verify a proxy token (checks signature + expiry + viewer binding). */
export function verifyListeningAudioToken(setId: string, qIndex: number, viewerId: string, exp: number, sig: string): boolean {
  if (!setId || !viewerId || !sig) return false;
  if (!Number.isInteger(qIndex) || qIndex < 0) return false;
  return verifyObjectSignature(listeningAudioObjectId(setId, qIndex), viewerId, exp, sig);
}

/**
 * GSAT listening set-level audio (Wei 2026-12-13): one full-test mp3 per
 * example (not per-question segments), streamed through a signed proxy
 * exactly like the Kokoro audio above. The Blob URL never reaches a
 * client; the proxy URL is bound to one viewer and carries no filename.
 * The player is custom (no native <audio controls>, no download
 * button) — see src/app/(app)/gsat/listening/[id]/page.tsx.
 *
 * TTL is 3 hours, not the segment default of 30 minutes: the URL is
 * signed when the set page loads, the audio itself runs ~30 minutes,
 * and the media element issues fresh range requests throughout (chunk
 * resumes, pauses). A 30-minute token could expire mid-exam and every
 * later chunk request would 403, stopping playback. The token is still
 * viewer-bound and the proxy still requires the logged-in session on
 * every request, so the longer window does not make the URL shareable.
 */
export const GSAT_LISTENING_AUDIO_TTL_SEC = 3 * 60 * 60;

function gsatListeningAudioObjectId(setId: string): string {
  return `gsat-listening-audio:${setId}`;
}

export function signGsatListeningAudioUrl(setId: string, viewerId: string, ttlSec = GSAT_LISTENING_AUDIO_TTL_SEC): string {
  const signed = signObjectUrl(gsatListeningAudioObjectId(setId), viewerId, ttlSec);
  const query = new URL(signed, "http://localhost").search;
  return `/api/audio/gsat-listening?set=${encodeURIComponent(setId)}${query ? `&${query.slice(1)}` : ""}`;
}

export function verifyGsatListeningAudioToken(setId: string, viewerId: string, exp: number, sig: string): boolean {
  if (!setId || !viewerId || !sig) return false;
  return verifyObjectSignature(gsatListeningAudioObjectId(setId), viewerId, exp, sig);
}
