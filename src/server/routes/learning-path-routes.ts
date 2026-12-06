import { and, asc, desc, eq, inArray } from "drizzle-orm";
import { z } from "zod";
import { db } from "@/db";
import { questions } from "@/db/schema";
import { route, type RouteDef } from "../router";
import { fail, notFound, safeErrorMessage } from "../core";
import { aiConfigured } from "../ai";
import {
  appendModuleSummary,
  coveredSummaryForModule,
  generateModuleContent,
  generateModuleQuestions,
  learningPathModules,
  learningPaths,
  linearModuleSequence,
  nextModule,
  planLearningPath,
} from "../learning-paths";

const createPathSchema = z.object({
  goal: z.string().trim().min(2).max(500),
  subject: z.string().trim().max(40).default(""),
  level: z.enum(["junior", "senior", ""]).default(""),
  moduleCount: z.coerce.number().int().min(3).max(10).default(6),
});

const deepDiveSchema = z.object({
  focus: z.string().trim().min(2).max(200),
});

async function loadOwnedPath(userId: string, pathId: string) {
  const path = (await db.select().from(learningPaths).where(and(eq(learningPaths.id, pathId), eq(learningPaths.userId, userId))).limit(1))[0];
  if (!path) throw notFound("找不到學習路徑");
  return path;
}

async function loadModules(pathId: string) {
  return db.select().from(learningPathModules).where(eq(learningPathModules.pathId, pathId)).orderBy(asc(learningPathModules.orderIndex), asc(learningPathModules.createdAt));
}

async function loadQuestionsForModules(modules: Array<{ questionIds: string[] }>) {
  const ids = [...new Set(modules.flatMap((targetModule) => targetModule.questionIds ?? []))];
  if (!ids.length) return [];
  return db.select().from(questions).where(inArray(questions.id, ids));
}

export const routes: RouteDef[] = [
  route({
    method: "GET",
    path: "/learning-paths",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const paths = await db.select().from(learningPaths).where(eq(learningPaths.userId, user.userId)).orderBy(desc(learningPaths.createdAt)).limit(50);
      const summaries = await Promise.all(paths.map(async (path) => {
        const modules = await db.select({ status: learningPathModules.status }).from(learningPathModules).where(eq(learningPathModules.pathId, path.id));
        return {
          ...path,
          totalModules: modules.length,
          doneModules: modules.filter((targetModule) => targetModule.status === "done").length,
        };
      }));
      return { paths: summaries };
    },
  }),
  route({
    method: "POST",
    path: "/learning-paths",
    auth: "user",
    rate: { limit: 5, windowSec: 3600, key: "learning-path-create" },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      if (!aiConfigured()) throw fail("AI_NOT_CONFIGURED");
      const body = await ctx.json(createPathSchema);
      const path = (await db.insert(learningPaths).values({
        userId: user.userId,
        goal: body.goal,
        subject: body.subject,
        level: body.level,
        status: "generating",
      }).returning())[0];
      try {
        const plan = await planLearningPath({
          userId: user.userId,
          goal: body.goal,
          subject: body.subject,
          level: body.level,
          moduleCount: body.moduleCount,
        });
        const modules = [];
        for (let index = 0; index < plan.modules.length; index += 1) {
          const planned = plan.modules[index];
          const inserted = (await db.insert(learningPathModules).values({
            pathId: path.id,
            parentModuleId: null,
            orderIndex: index,
            title: planned.title,
            objective: planned.objective,
            summary: "",
            lesson: "",
            keyPoints: planned.keyPoints,
            flashcards: [],
            questionIds: [],
            status: index === 0 ? "current" : "locked",
            estimatedMinutes: planned.estimatedMinutes,
          }).returning())[0];
          modules.push(inserted);
        }
        const updated = (await db.update(learningPaths).set({
          status: "active",
          totalModules: modules.length,
          updatedAt: new Date(),
        }).where(eq(learningPaths.id, path.id)).returning())[0];
        return { path: updated, modules };
      } catch (error) {
        await db.delete(learningPaths).where(eq(learningPaths.id, path.id));
        throw fail("AI_EMPTY_RESULT", { message: safeErrorMessage(error) });
      }
    },
  }),
  route({
    method: "GET",
    path: "/learning-paths/:id",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const path = await loadOwnedPath(user.userId, ctx.params.id);
      const modules = linearModuleSequence(await loadModules(path.id));
      const questions = await loadQuestionsForModules(modules);
      return { path, modules, questions };
    },
  }),
  route({
    method: "POST",
    path: "/learning-paths/:id/modules/:moduleId/generate",
    auth: "user",
    rate: { limit: 20, windowSec: 3600, key: "learning-path-generate" },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      if (!aiConfigured()) throw fail("AI_NOT_CONFIGURED");
      const path = await loadOwnedPath(user.userId, ctx.params.id);
      const allModules = await loadModules(path.id);
      const targetModule = allModules.find((item) => item.id === ctx.params.moduleId);
      if (!targetModule) throw notFound("找不到單元");
      if (targetModule.status !== "current") throw fail("REQ_VALIDATION", { message: "請先完成前面的單元，再產生這個單元的內容。" });
      // Idempotent: content already generated — just return it.
      if (targetModule.lesson.trim()) {
        const questions = await loadQuestionsForModules([targetModule]);
        return { targetModule, questions };
      }
      const covered = coveredSummaryForModule(allModules, targetModule.id);
      const content = await generateModuleContent({
        userId: user.userId,
        goal: path.goal,
        subject: path.subject,
        level: path.level,
        moduleTitle: targetModule.title,
        moduleObjective: targetModule.objective,
        coveredSummary: covered,
        isDeepDive: Boolean(targetModule.parentModuleId),
      });
      const questionIds = await generateModuleQuestions({
        userId: user.userId,
        pathId: path.id,
        moduleId: targetModule.id,
        subject: path.subject,
        level: path.level,
        moduleTitle: targetModule.title,
        topics: content.questionTopics,
      });
      const updated = (await db.update(learningPathModules).set({
        lesson: content.lesson,
        summary: content.summary,
        keyPoints: content.keyPoints,
        flashcards: content.flashcards,
        questionIds,
        updatedAt: new Date(),
      }).where(eq(learningPathModules.id, targetModule.id)).returning())[0];
      const questions = await loadQuestionsForModules([updated]);
      return { targetModule: updated, questions };
    },
  }),
  route({
    method: "POST",
    path: "/learning-paths/:id/modules/:moduleId/complete",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const path = await loadOwnedPath(user.userId, ctx.params.id);
      const allModules = await loadModules(path.id);
      const targetModule = allModules.find((item) => item.id === ctx.params.moduleId);
      if (!targetModule) throw notFound("找不到單元");
      if (targetModule.status !== "current") throw fail("REQ_VALIDATION", { message: "這個單元不是目前的單元。" });
      if (!targetModule.lesson.trim() || !targetModule.summary.trim()) throw fail("REQ_VALIDATION", { message: "請先產生單元內容並讀完它，再標記完成。" });
      const done = (await db.update(learningPathModules).set({
        status: "done",
        completedAt: new Date(),
        updatedAt: new Date(),
      }).where(eq(learningPathModules.id, targetModule.id)).returning())[0];
      const remaining = allModules.map((item) => (item.id === targetModule.id ? done : item));
      const following = nextModule(remaining);
      if (following) {
        await db.update(learningPathModules).set({ status: "current", updatedAt: new Date() }).where(eq(learningPathModules.id, following.id));
      }
      const updatedPath = (await db.update(learningPaths).set({
        summary: appendModuleSummary(path.summary, targetModule.summary),
        status: following ? "active" : "completed",
        completedAt: following ? null : new Date(),
        updatedAt: new Date(),
      }).where(eq(learningPaths.id, path.id)).returning())[0];
      const modules = linearModuleSequence(await loadModules(path.id));
      return { path: updatedPath, modules, nextModuleId: following?.id ?? null };
    },
  }),
  route({
    method: "POST",
    path: "/learning-paths/:id/modules/:moduleId/deep-dive",
    auth: "user",
    rate: { limit: 10, windowSec: 3600, key: "learning-path-deep-dive" },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      if (!aiConfigured()) throw fail("AI_NOT_CONFIGURED");
      const body = await ctx.json(deepDiveSchema);
      const path = await loadOwnedPath(user.userId, ctx.params.id);
      const allModules = await loadModules(path.id);
      const targetModule = allModules.find((item) => item.id === ctx.params.moduleId);
      if (!targetModule) throw notFound("找不到單元");
      if (targetModule.status !== "done") throw fail("REQ_VALIDATION", { message: "請先完成這個單元，再深入探索它的某個部分。" });
      if (path.status === "completed") throw fail("REQ_VALIDATION", { message: "這條路徑已經完成了，請建立新的學習路徑。" });
      const siblings = allModules.filter((item) => item.parentModuleId === targetModule.id);
      if (siblings.length >= 3) throw fail("REQ_VALIDATION", { message: "這個單元已經有 3 個深入探索，請先完成它們。" });
      if (allModules.length >= 20) throw fail("REQ_VALIDATION", { message: "這條路徑的單元已達上限（20 個）。" });
      // The dive becomes the current module; whatever was current goes back
      // to locked so there is always exactly one current module. Completing
      // the dive advances to it again (it sits after the dive in order).
      const current = allModules.find((item) => item.status === "current");
      if (current) {
        await db.update(learningPathModules).set({ status: "locked", updatedAt: new Date() }).where(eq(learningPathModules.id, current.id));
      }
      const child = (await db.insert(learningPathModules).values({
        pathId: path.id,
        parentModuleId: targetModule.id,
        orderIndex: targetModule.orderIndex,
        title: body.focus,
        objective: `深入探索「${targetModule.title}」中的「${body.focus}」`,
        summary: "",
        lesson: "",
        keyPoints: [],
        flashcards: [],
        questionIds: [],
        status: "current",
        estimatedMinutes: 15,
      }).returning())[0];
      const modules = linearModuleSequence(await loadModules(path.id));
      return { targetModule: child, modules };
    },
  }),
  route({
    method: "DELETE",
    path: "/learning-paths/:id",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const path = await loadOwnedPath(user.userId, ctx.params.id);
      await db.delete(learningPaths).where(eq(learningPaths.id, path.id));
      return { deleted: true };
    },
  }),
];
