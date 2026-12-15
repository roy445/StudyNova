export const dynamic = "force-dynamic";
export const runtime = "nodejs";

export async function GET(req: Request, ctx: { params: Promise<{ id: string }> }) {
  const [{ getSession }, { readObject, verifyObjectSignature, objectOwner }, { getMaintenanceState, canAccessDuringMaintenance }] = await Promise.all([import("@/server/auth"), import("@/server/storage"), import("@/server/maintenance")]);
  const { id } = await ctx.params;
  const session = await getSession();
  const maintenance = await getMaintenanceState();
  if (maintenance.enabled && !canAccessDuringMaintenance(session?.user.role)) return Response.json({ ok: false, code: "SERVICE_MAINTENANCE", message: maintenance.notice, estimatedRecoveryAt: maintenance.estimatedRecoveryAt }, { status: 503 });
  const url = new URL(req.url);
  const exp = Number(url.searchParams.get("exp") ?? 0);
  const sig = url.searchParams.get("sig") ?? "";
  const viewer = url.searchParams.get("v") ?? "";
  // Wei 2026-12-15: PDF／AI 產物預覽沒有鎖權限，卻一直被擋住。
  // 這裡以前寫死「AI 產物只有 Pro 能開」，跟後台設定無關，免費學生
  // 自己生成的 PDF 也打不開。產物在生成時已依方案決定浮水印，
  // 預覽／下載只認擁有者（下方 ownerOk／signedOk），不再加 Pro 擋牆。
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
