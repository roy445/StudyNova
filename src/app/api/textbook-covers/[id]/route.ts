import { textbookEditions } from "@/db/schema";
import { eq } from "drizzle-orm";

export const dynamic = "force-dynamic";
export const runtime = "nodejs";

export async function GET(request: Request, context: { params: Promise<{ id: string }> }) {
  const [{ readObject }, { getMaintenanceState, canAccessDuringMaintenance }, { db }, { getSession }] = await Promise.all([import("@/server/storage"), import("@/server/maintenance"), import("@/db"), import("@/server/auth")]);
  const session = await getSession();
  const maintenance = await getMaintenanceState();
  if (maintenance.enabled && !canAccessDuringMaintenance(session?.user.role)) return Response.json({ ok: false, code: "SERVICE_MAINTENANCE", message: maintenance.notice, estimatedRecoveryAt: maintenance.estimatedRecoveryAt }, { status: 503 });
  try {
    const { id } = await context.params;
    const referenced = (await db.select({ id: textbookEditions.id }).from(textbookEditions).where(eq(textbookEditions.coverObjectId, id)).limit(1))[0];
    if (!referenced) return new Response("Not found", { status: 404 });
    const etag = `"${id}"`;
    if (request.headers.get("if-none-match") === etag) return new Response(null, { status: 304, headers: { etag, "cache-control": "public, max-age=604800, s-maxage=2592000, immutable" } });
    const object = await readObject(id);
    if (!object.mimeType.startsWith("image/")) return new Response("Not found", { status: 404 });
    return new Response(new Uint8Array(object.data), {
      // Addressed by immutable object id (a new cover is a new id), and the
      // handler only serves images referenced as textbook covers: safe for
      // long CDN caching. Note a cached cover can outlive maintenance mode.
      headers: { "content-type": object.mimeType, etag, "cache-control": "public, max-age=604800, s-maxage=2592000, immutable", "x-content-type-options": "nosniff" },
    });
  } catch {
    return new Response("Not found", { status: 404 });
  }
}
