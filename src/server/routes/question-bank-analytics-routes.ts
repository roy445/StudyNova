import { route, type RouteDef } from "../router";
import { attemptDetail, listPapers, paperDetail, paperReportExport, studentOverview, type PaperKind } from "../question-bank-analytics";
import { notFound } from "../core";

function kindOf(value: string): PaperKind {
  if (value === "hub" || value === "listening") return value;
  throw notFound("找不到這份試卷");
}
function filtersOf(ctx: { query: URLSearchParams }) {
  return { from: ctx.query.get("from"), to: ctx.query.get("to"), student: ctx.query.get("student") };
}

export const routes: RouteDef[] = [
  route({ method: "GET", path: "/admin/question-bank-analytics/papers", auth: "admin", handler: async () => ({ papers: await listPapers() }) }),
  route({ method: "GET", path: "/admin/question-bank-analytics/papers/:kind/:id", auth: "admin", handler: async (ctx) => paperDetail(kindOf(ctx.params.kind), ctx.params.id, filtersOf(ctx)) }),
  route({ method: "GET", path: "/admin/question-bank-analytics/papers/:kind/:id/export", auth: "admin", handler: async (ctx) =>
    paperReportExport(kindOf(ctx.params.kind), ctx.params.id, ctx.query.get("format"), filtersOf(ctx)) }),
  route({ method: "GET", path: "/admin/question-bank-analytics/papers/:kind/:id/attempts/:attemptId", auth: "admin", handler: async (ctx) =>
    attemptDetail(kindOf(ctx.params.kind), ctx.params.id, ctx.params.attemptId, ctx.requireUser().userId) }),
  route({ method: "GET", path: "/admin/question-bank-analytics/students/:userId", auth: "admin", handler: async (ctx) => studentOverview(ctx.params.userId) }),
];
