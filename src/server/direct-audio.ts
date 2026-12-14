import { issueSignedToken, presignUrl } from "@vercel/blob";

/** 50-min exam + buffer; short-lived, single-object, GET-only. */
export const DIRECT_AUDIO_TTL_MS = 65 * 60 * 1000;

export function blobPathname(audioUrl: string): string | null {
  try { const u = new URL(audioUrl); if (!u.hostname.endsWith(".blob.vercel-storage.com")) return null; return decodeURIComponent(u.pathname.replace(/^\//, "")) || null; } catch { return null; }
}

/** Direct Blob signed URL: audio bytes bypass Vercel Functions / Fast Origin. */
export async function directSignedAudioUrl(audioUrl: string): Promise<string | null> {
  const pathname = blobPathname(audioUrl);
  if (!pathname || !process.env.BLOB_READ_WRITE_TOKEN) return null;
  const validUntil = Date.now() + DIRECT_AUDIO_TTL_MS;
  const token = await issueSignedToken({ pathname, operations: ["get"], validUntil });
  const { presignedUrl } = await presignUrl(token, { operation: "get", pathname, access: "private", validUntil, useCache: true });
  return presignedUrl;
}
