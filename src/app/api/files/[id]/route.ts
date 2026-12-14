import { aiArtifacts } from "@/db/schema";
import { eq } from "drizzle-orm";

export const dynamic = "force-dynamic";
export const runtime = "nodejs";

export async function GET(req: Request, ctx: { params: Promise<{ id: string }> }) {
  const [{ getSession }, { readObject, verifyObjectSignature, objectOwner }, { db }, { isProUser }, { getMaintenanceState, canAccessDuringMaintenance }] = await Promise.all([import("@/server/auth"), import("@/server/storage"), import("@/db"), import("@/server/economy"), import("@/server/maintenance")]);
  const { id } = await ctx.params;
  const session = await getSession();
  const maintenance = await getMaintenanceState();
  if (maintenance.enabled && !canAccessDuringMaintenance(session?.user.role)) return Response.json({ ok: false, code: "SERVICE_MAINTENANCE", message: maintenance.notice, estimatedRecoveryAt: maintenance.estimatedRecoveryAt }, { status: 503 });
  const url = new URL(req.url);
  const exp = Number(url.searchParams.get("exp") ?? 0);
  const sig = url.searchParams.get("sig") ?? "";
  const viewer = url.searchParams.get("v") ?? "";
  const artifact = (await db.select({ userId: aiArtifacts.userId }).from(aiArtifacts).where(eq(aiArtifacts.objectId, id)).limit(1))[0];
  if (artifact && (!session || session.user.userId !== artifact.userId || !(await isProUser(session.user.userId)))) return new Response("Nova Pro required", { status: 402 });
  const owner = await objectOwner(id);
  if (!owner) return new Response("Not found", { status: 404 });

  const signedOk = sig && viewer && verifyObjectSignature(id, viewer, exp, sig) && session?.user.userId === viewer;
  const ownerOk = session && owner.userId === session.user.userId;
  const adminOk = session && (session.user.role === "admin" || session.user.role === "owner") && owner.userId === session.user.userId;

  if (!signedOk && !ownerOk && !adminOk) return new Response("Forbidden", { status: 403 });

  const etag = `"${id}"`;
  if (req.headers.get("if-none-match") === etag) return new Response(null, { status: 304, headers: { etag, "cache-control": "private, max-age=86400, immutable" } });
  const obj = await readObject(id);
  return new Response(new Uint8Array(obj.data), {
    headers: {
      "content-type": obj.mimeType,
      etag,
      "cache-control": "private, max-age=86400, immutable",
      "content-disposition": `inline; filename="${encodeURIComponent(obj.filename)}"`,
      "x-content-type-options": "nosniff",
    },
  });
}
