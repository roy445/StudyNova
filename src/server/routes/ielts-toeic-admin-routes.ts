/**
 * IELTS / TOEIC admin console API + zone image-path reads.
 *
 * Admin (auth: admin):
 *   GET /admin/ielts-toeic/overview          — real counts per zone (see
 *     src/server/ielts-toeic-admin.ts); a failed section reports an error
 *     instead of a guessed 0. Reading 0 passages flags migration 0157 as
 *     not run; VOA 0 quiz questions flags migration 0158 as not run.
 *   GET /admin/ielts-toeic/part1-images     — the 6 TOEIC Part 1 sets with
 *     resolved photo paths.
 *   PUT /admin/ielts-toeic/part1-images     — body { images: { "1": path,
 *     ... } }; stored as platformSettings `toeic_part1_images` (overrides
 *     only; anything not listed falls back to the defaults in
 *     src/lib/toeic-part1-images.ts).
 *   GET /admin/ielts-toeic/question-images  — every mapped image-dependent
 *     question (audit map in src/lib/listening-question-images.ts) with
 *     resolved path + set/question context.
 *   PUT /admin/ielts-toeic/question-images  — body { images: {
 *     "<setId>:<qIndex>": path, ... } }; stored as platformSettings
 *     `listening_question_images` (overrides only).
 *
 * Zone image-path reads (auth: admin while the zones are admin-only —
 * the zone UI itself is gated to admins, so these stay admin-only too):
 *   GET /listening/part1-images      — { images: { "1": path, ... "6": path } }
 *   GET /listening/question-images   — { images: { "<setId>:<qIndex>": path } }
 *
 * Vocab publish toggling reuses the existing admin endpoint
 * PATCH /admin/exam-vocabulary/:id { published: boolean } — no new route.
 */
import { z } from "zod";
import { route, type RouteDef } from "../router";
import {
  getIeltsToeicOverview,
  getListeningQuestionImages,
  getPublicListeningQuestionImages,
  getPublicToeicPart1Images,
  getToeicPart1Images,
  updateListeningQuestionImages,
  updateToeicPart1Images,
} from "../ielts-toeic-admin";

const imagesBody = z.object({ images: z.record(z.string(), z.string()) });

export const routes: RouteDef[] = [
  route({
    method: "GET",
    path: "/admin/ielts-toeic/overview",
    auth: "admin",
    handler: async () => getIeltsToeicOverview(),
  }),
  route({
    method: "GET",
    path: "/admin/ielts-toeic/part1-images",
    auth: "admin",
    handler: async () => getToeicPart1Images(),
  }),
  route({
    method: "PUT",
    path: "/admin/ielts-toeic/part1-images",
    auth: "admin",
    handler: async (ctx) => {
      const body = await ctx.json(imagesBody);
      return updateToeicPart1Images(body.images);
    },
  }),
  route({
    method: "GET",
    path: "/listening/part1-images",
    auth: "admin",
    handler: async () => getPublicToeicPart1Images(),
  }),
  route({
    method: "GET",
    path: "/admin/ielts-toeic/question-images",
    auth: "admin",
    handler: async () => getListeningQuestionImages(),
  }),
  route({
    method: "PUT",
    path: "/admin/ielts-toeic/question-images",
    auth: "admin",
    handler: async (ctx) => {
      const body = await ctx.json(imagesBody);
      return updateListeningQuestionImages(body.images);
    },
  }),
  route({
    method: "GET",
    path: "/listening/question-images",
    auth: "admin",
    handler: async () => getPublicListeningQuestionImages(),
  }),
];
