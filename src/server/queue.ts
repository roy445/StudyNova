import { and, eq, lte, lt, sql, desc, gte } from "drizzle-orm";
import { db } from "@/db";
import {
  jobQueue,
  users,
  wrongQuestions,
  memberships,
  weeklyExamWeeks,
  activities,
  announcements,
  studyRecords,
  focusSessions,
  notifications,
  userSettings,
  questionAnalysisBatches,
  questionAnalysisJobs,
  questions,
  quizzes,
  sessions,
  aiMemory,
  aiConversations,
  aiMessages,
  fileContexts,
  pkBotJobs,
  ttsJobs,
  aiQuestionConverterJobs,
  examDatePolicies,
  examVocabularyImportJobs,
} from "@/db/schema";
import { ensureDailyTasks } from "./economy";
import { notify } from "./notify";
import { sendAccountEmail, systemAnnouncementEmailTemplate } from "./email";
import { addDaysStr, isoWeekCode, todayStr, localWeekday, localHm } from "./core";
import { analyzeQuestionWithAi } from "./question-analysis";
import { checkDisplayName } from "./name-moderation";
import { processAiBackgroundBatch } from "./ai-background";
import { processPkBotJob } from "./pk-bot-engine";
import { publishScheduledRelease } from "./release-publisher";
import { processExamPrepImport } from "./exam-prep-import";
import { processExamPrepDraftAnalysis } from "./exam-prep-draft-analysis";
import { processConverterJob } from "./ai-question-converter";
import { processExamVocabularyImport } from "./exam-vocabulary-import";
import { runMonthlyActiveAccountPromotion } from "./routes/ai-governance-routes";
import { processEnglishReaderDocument, markEnglishReaderFailed, formatReaderFailureReason, shouldFailReaderImmediately } from "./english-reader-worker";
import { runGradePromotion } from "./grade-promotion";
import { runMonthlyLeaderboardSettlement } from "./ranking";
import { runMailingBulkSend } from "./mailing";
import { isTransientDbError } from "./db-errors";

export type JobName =
  | "daily_tasks_refresh"
  | "review_reminder"
  | "weekly_exam_open"
  | "weekly_report"
  | "membership_expiry"
  | "activity_reminder"
  | "inactive_reminder"
  | "session_cleanup"
  | "study_reminder"
  | "exam_date_reminder"
  | "compression_process"
  | "compression_batch"
  | "announcement_publish"
  | "activity_promote"
  | "question_analysis_batch"
  | "ai_background_batch"
  | "tts_job"
  | "pk_bot_turn"
  | "data_retention"
  | "name_moderation_scan"
  | "release_publish"
  | "exam_prep_import"
  | "exam_vocabulary_import"
  | "exam_prep_draft_analysis"
  | "ai_question_converter"
  | "quiz_expiry_cleanup"
  | "active_pro_monthly"
  | "english_reader_analyze"
  | "grade_promotion"
  | "weekly_leaderboard_settlement"
  | "monthly_leaderboard_settlement"
  | "mailing_bulk_send";


export type JobPayload = Record<string, unknown>;
export type CronTask = JobName | "queue_drain";

export interface QueueAdapter {
  readonly name: string;
  enqueue(job: { name: JobName; payload?: JobPayload; uniqueKey: string; runAt?: Date }): Promise<{ queued: boolean }>;
  drain(limit?: number, budgetMs?: number): Promise<{ processed: number; failed: number; results: Array<{ name: string; ok: boolean; detail: string }> }>;
  health(): Promise<{ status: "healthy" | "warning" | "error"; detail: string; pending: number }>;
}

/* ------------------------------------------------------- job handlers */

/** inactive_reminder 已停用後的回傳字串（定稿，一字不差）。 */
export const INACTIVE_REMINDER_DISABLED_MESSAGE =
  "非活躍自動提醒已停用（手動名單制）：本次未寄信、未刪除任何帳號，請改用管理後台「寄件專區」的不活躍名單手動處理";

const handlers: Record<JobName, (payload: JobPayload) => Promise<string>> = {
  async release_publish(payload) {
    const releaseId = typeof payload.releaseId === "string" ? payload.releaseId : "";
    const scheduledAt = typeof payload.scheduledAt === "string" ? payload.scheduledAt : "";
    if (!releaseId || !scheduledAt) throw new Error("release_publish job requires releaseId and scheduledAt");
    return publishScheduledRelease(releaseId, scheduledAt);
  },

  async exam_prep_import(payload) {
    const jobId = typeof payload.jobId === "string" ? payload.jobId : "";
    if (!jobId) throw new Error("缺少段考考卷匯入工作 ID");
    const result = await processExamPrepImport(jobId);
    return `段考考卷匯入 ${jobId}：${result.status}，產生 ${result.draftCount} 題草稿`;
  },

  async exam_vocabulary_import(payload) {
    const jobId = typeof payload.jobId === "string" ? payload.jobId : "";
    if (!jobId) throw new Error("缺少英文段考單字匯入工作 ID");
    const result = await processExamVocabularyImport(jobId);
    return `英文段考單字匯入 ${jobId}：${result.status}，新增 ${result.accepted ?? 0} 字`;
  },

  async exam_prep_draft_analysis(payload) {
    const draftId = typeof payload.draftId === "string" ? payload.draftId : "";
    const userId = typeof payload.userId === "string" ? payload.userId : "";
    if (!draftId || !userId) throw new Error("缺少段考題目草稿分析參數");
    const result = await processExamPrepDraftAnalysis(draftId, userId);
    return `段考題目草稿 ${draftId}：${result.status}`;
  },

  async ai_question_converter(payload) {
    const jobId = typeof payload.jobId === "string" ? payload.jobId : "";
    if (!jobId) throw new Error("缺少 AI 題目互動化工作 ID");
    const result = await processConverterJob(jobId);
    return `AI 題目互動化 ${jobId}：${result.status}`;
  },

  async active_pro_monthly() {
    const result = await runMonthlyActiveAccountPromotion();
    return `每月活躍 Pro 評選完成：候選 ${result.selected.length} 位，授予 ${result.granted.length} 位`;
  },

  async grade_promotion() {
    const result = await runGradePromotion();
    return result.detail;
  },

  async weekly_leaderboard_settlement() {
    // 新制：每月年級結算取代每週發框（Wei 2026-12-14）。舊 cron 保留不報錯。
    return "每週排行榜結算已停用，改為每月 1 日年級結算（monthly_leaderboard_settlement）";
  },

  async monthly_leaderboard_settlement() {
    const result = await runMonthlyLeaderboardSettlement();
    return result.detail;
  },

  async english_reader_analyze(payload) {
    const documentId = typeof payload.documentId === "string" ? payload.documentId : "";
    if (!documentId) throw new Error("缺少英文閱讀文件 ID");
    try {
      const result = await processEnglishReaderDocument(documentId);
      return `英文閱讀分析完成：${result.vocabulary} 個單字、${result.sentences} 個句子`;
    } catch (error) {
      // A transient database blip (Neon waking from suspend, a stale pooled
      // connection) must not fail the document on the first attempt: the
      // queue below retries the job, and the document keeps its last
      // progress until retries run out. Only a real (non-transient) failure
      // marks the document failed now. Never let the mark itself mask the
      // original error when the database is the thing that is down.
      if (shouldFailReaderImmediately(error)) {
        try {
          await markEnglishReaderFailed(documentId, formatReaderFailureReason(error));
        } catch (markError) {
          console.error("[queue] failed to mark english reader document failed", { documentId, markError: markError instanceof Error ? markError.message : String(markError) });
        }
      }
      throw error;
    }
  },

  async daily_tasks_refresh() {
    const rows = await db.select({ userId: users.userId }).from(users).where(eq(users.status, "active"));
    for (const r of rows) await ensureDailyTasks(r.userId);
    return `已為 ${rows.length} 位使用者建立今日任務`;
  },

  async study_reminder(payload) {
    const today = todayStr();
    const nowHm = localHm();
    const onlyUserId = typeof payload.userId === "string" ? payload.userId : "";
    // One batched query (students + settings + today's minutes). The old
    // handler ran a progress query per student and then awaited each
    // notification + Web Push sequentially inside the cron HTTP request,
    // which is what timed out on 2026-12-14 20:00 Taipei.
    const students = await db
      .select({
        userId: users.userId,
        displayName: users.displayName,
        goal: userSettings.dailyGoalMinutes,
        proactive: userSettings.proactiveAiReminders,
        reminderTime: userSettings.reminderTime,
        minutes: sql<number>`coalesce(sum(${studyRecords.minutes}),0)::int`,
      })
      .from(users)
      .leftJoin(userSettings, eq(userSettings.userId, users.userId))
      .leftJoin(studyRecords, and(eq(studyRecords.userId, users.userId), eq(studyRecords.recordDate, today)))
      .where(and(eq(users.status, "active"), eq(users.role, "student"), onlyUserId ? eq(users.userId, onlyUserId) : sql`true`))
      .groupBy(users.userId, users.displayName, userSettings.dailyGoalMinutes, userSettings.proactiveAiReminders, userSettings.reminderTime);
    let sent = 0;
    let deferred = 0;
    const due: Array<{ userId: string; displayName: string; goal: number; minutes: number }> = [];
    for (const student of students) {
      if (student.proactive === false) continue; // respect opt-out
      const goal = student.goal ?? 45;
      const minutes = student.minutes ?? 0;
      if (minutes >= goal) continue;
      const reminderTime = student.reminderTime ?? "20:00";
      if (!onlyUserId && reminderTime > nowHm) {
        // User asked for a later reminder today: enqueue a per-user job for
        // that Taipei time instead of sending early at the 20:00 cron.
        const runAt = new Date(`${today}T${reminderTime}:00+08:00`);
        const { queued } = await queue().enqueue({
          name: "study_reminder",
          payload: { userId: student.userId },
          uniqueKey: `study-reminder-user:${student.userId}:${today}`,
          runAt,
        });
        if (queued) deferred += 1;
        continue;
      }
      due.push({ userId: student.userId, displayName: student.displayName, goal, minutes });
    }
    // Bounded concurrency: Web Push latency no longer adds up serially.
    const CONCURRENCY = 10;
    for (let i = 0; i < due.length; i += CONCURRENCY) {
      const results = await Promise.all(
        due.slice(i, i + CONCURRENCY).map((student) =>
          notify({
            userId: student.userId,
            kind: "study_reminder",
            title: "📚 記得今天讀書",
            body: `${student.displayName}，今天已學習 ${student.minutes} 分鐘，距離目標還有 ${Math.max(0, student.goal - student.minutes)} 分鐘。`,
            link: "/dashboard",
            dedupeKey: `study:${student.userId}:${today}`,
            push: true,
          }),
        ),
      );
      sent += results.filter(Boolean).length;
    }
    return `寄出 ${sent} 則每日讀書提醒${deferred ? `，另排程 ${deferred} 則稍後提醒` : ""}`;
  },

  async exam_date_reminder() {
    const today = todayStr();
    const tomorrow = addDaysStr(today, 1);
    const policies = await db.select().from(examDatePolicies).where(and(eq(examDatePolicies.enabled, true), sql`${examDatePolicies.examDate} in (${today}, ${tomorrow})`));
    if (!policies.length) return "今天與明天沒有符合條件的段考日期";
    const students = await db.select({ userId: users.userId, displayName: users.displayName, schoolLevel: userSettings.schoolLevel, schoolName: userSettings.schoolName, grade: userSettings.grade }).from(users).innerJoin(userSettings, eq(userSettings.userId, users.userId)).where(eq(users.status, "active"));
    let sent = 0;
    for (const policy of policies) {
      const examDay = policy.examDate === today;
      for (const student of students) {
        if (student.schoolLevel !== policy.educationLevel || student.grade !== policy.grade || (policy.schoolName && student.schoolName !== policy.schoolName)) continue;
        const created = await notify({
          userId: student.userId,
          kind: "exam_date_reminder",
          title: examDay ? "今天考試，祝你拿高分" : "你應該準備好了吧？",
          body: examDay ? `${student.displayName}，今天是「${policy.examName}」的考試日。相信你的準備，祝你考試順利、穩穩拿高分！` : `${student.displayName}，明天就是「${policy.examName}」了。再複習一次重點、早點休息，你應該準備好了吧？`,
          link: "/question-bank",
          dedupeKey: `exam-date:${policy.id}:${student.userId}:${policy.examDate}:${examDay ? "day" : "eve"}`,
          push: true,
        });
        if (created) sent += 1;
      }
    }
    return `段考提醒完成：寄出 ${sent} 則站內通知與 Web Push`;
  },

  async review_reminder() {
    const due = await db
      .select({ userId: wrongQuestions.userId, count: sql<number>`count(*)::int` })
      .from(wrongQuestions)
      .where(and(lte(wrongQuestions.nextReviewAt, new Date()), sql`${wrongQuestions.resolvedAt} is null`))
      .groupBy(wrongQuestions.userId);
    let sent = 0;
    for (const row of due) {
      const created = await notify({
        userId: row.userId,
        kind: "review",
        title: "🧠 今天有錯題等你複習",
        body: `你有 ${row.count} 題待複習，10 分鐘就能完成。`,
        link: "/study?tab=wrong",
        dedupeKey: `review:${row.userId}:${todayStr()}`,
        push: true,
      });
      if (created) sent += 1;
    }
    return `寄出 ${sent} 則複習提醒`;
  },

  async weekly_exam_open() {
    const weeks = await db.select().from(weeklyExamWeeks).where(eq(weeklyExamWeeks.status, "published"));
    const open = weeks.filter((w) => isWeekOpen(w));
    if (!open.length) return "目前沒有開放中的每週小考";
    const students = await db.select({ userId: users.userId }).from(users).where(eq(users.status, "active"));
    const now = new Date();
    const notificationWindow = `${todayStr()}:${now.getUTCHours()}:${Math.floor(now.getUTCMinutes() / 30)}`;
    let sent = 0;
    for (const week of open) {
      for (const s of students) {
        const created = await notify({
          userId: s.userId,
          kind: "weekly_exam",
          title: `📚 ${week.title} 已開放`,
          body: "本週補習小考開放中，快去完成快速背誦與測驗！",
          link: "/weekly",
          dedupeKey: `weekopen:${week.id}:${s.userId}:${notificationWindow}`,
          push: true,
        });
        if (created) sent += 1;
      }
    }
    return `通知 ${sent} 位學生本週小考開放`;
  },

  async weekly_report() {
    const from = addDaysStr(todayStr(), -7);
    const rows = await db
      .select({ userId: studyRecords.userId, minutes: sql<number>`coalesce(sum(${studyRecords.minutes}),0)::int` })
      .from(studyRecords)
      .where(gte(studyRecords.recordDate, from))
      .groupBy(studyRecords.userId);
    let sent = 0;
    for (const r of rows) {
      const created = await notify({
        userId: r.userId,
        kind: "report",
        title: "📈 你的每週學習報告出爐了",
        body: `過去 7 天你累積學習 ${r.minutes} 分鐘，來看看完整分析。`,
        link: "/report",
        dedupeKey: `report:${r.userId}:${isoWeekCode()}`,
        push: true,
      });
      if (created) sent += 1;
    }
    return `寄出 ${sent} 份週報通知`;
  },

  async membership_expiry() {
    const now = new Date();
    const soon = new Date(now.getTime() + 3 * 86_400_000);
    const threeDayWindowStart = new Date(now.getTime() + 2 * 86_400_000);
    const rows = await db
      .select()
      .from(memberships)
      .where(and(eq(memberships.tier, "pro"), sql`${memberships.expiresAt} is not null`, gte(memberships.expiresAt, threeDayWindowStart), lte(memberships.expiresAt, soon)));
    let sent = 0;
    for (const m of rows) {
      const created = await notify({
        userId: m.userId,
        kind: "membership",
        title: "⏳ Nova Pro 即將到期",
        body: `你的 Nova Pro 還有約 3 天到期（${m.expiresAt?.toISOString().slice(0, 10)}），如果希望續約，請填寫續約意願。`,
        link: "/profile?tab=pro",
        dedupeKey: `proexp:${m.userId}:${m.expiresAt?.toISOString().slice(0, 10)}`,
        push: true,
      });
      if (created) sent += 1;
    }
    return `寄出 ${sent} 則會員到期提醒`;
  },

  async activity_reminder() {
    const now = new Date();
    const live = await db
      .select()
      .from(activities)
      .where(and(eq(activities.published, true), lte(activities.startsAt, now), gte(activities.endsAt, now)));
    if (!live.length) return "沒有進行中的活動";
    const students = await db.select({ userId: users.userId }).from(users).where(eq(users.status, "active"));
    let sent = 0;
    for (const act of live) {
      for (const s of students) {
        const created = await notify({
          userId: s.userId,
          kind: "activity",
          title: `${act.cover} ${act.title} 進行中`,
          body: act.description.slice(0, 120),
          link: "/challenge?tab=activity",
          dedupeKey: `act:${act.id}:${s.userId}:${todayStr()}`,
        });
        if (created) sent += 1;
      }
    }
    return `通知 ${sent} 位學生活動進行中`;
  },

  async inactive_reminder() {
    // 已停用（2026-12-13，改手動名單制）：不得寄信、不得刪帳號、不得寫 DB。
    // cron-job.org 若仍每天打此 task，流程照走（驗 secret → enqueue → drain），
    // 回傳停用字串，零副作用。提醒改由管理後台「寄件專區」手動寄送。
    return INACTIVE_REMINDER_DISABLED_MESSAGE;
  },

  async mailing_bulk_send(payload) {
    const bulkSendId = typeof payload.bulkSendId === "string" ? payload.bulkSendId : "";
    if (!bulkSendId) throw new Error("缺少大量寄送任務 ID");
    const variables = (payload.variables ?? {}) as Record<string, string>;
    const link = typeof payload.link === "string" ? payload.link : undefined;
    const push = typeof payload.push === "boolean" ? payload.push : undefined;
    const result = await runMailingBulkSend(bulkSendId, { job: { variables, link, push } });
    return result.detail;
  },

  async data_retention() {
    const now = new Date();
    const memoryCutoff = new Date(now.getTime() - 180 * 86400000);
    const deletedCutoff = new Date(now.getTime() - 30 * 86400000);
    const oldMemory = await db.delete(aiMemory).where(sql`${aiMemory.deletedAt} < ${deletedCutoff} OR (${aiMemory.scope} = 'episodic' AND ${aiMemory.confidence} < 70 AND coalesce(${aiMemory.lastUsedAt}, ${aiMemory.updatedAt}) < ${memoryCutoff})`).returning({ id: aiMemory.id });
    const archived = await db.select({ id: aiConversations.id }).from(aiConversations).where(and(eq(aiConversations.archived, true), sql`${aiConversations.updatedAt} < ${memoryCutoff}`)).limit(500);
    for (const conversation of archived) await db.delete(aiMessages).where(eq(aiMessages.conversationId, conversation.id));
    const contexts = await db.delete(fileContexts).where(sql`${fileContexts.createdAt} < now() - interval '90 days'`).returning({ id: fileContexts.id });
    const converterJobs = await db.delete(aiQuestionConverterJobs).where(sql`${aiQuestionConverterJobs.expiresAt} is not null and ${aiQuestionConverterJobs.expiresAt} < now()`).returning({ id: aiQuestionConverterJobs.id });
    return `保守清理完成：刪除 ${oldMemory.length} 筆低價值記憶、${contexts.length} 筆過期檔案分析、${converterJobs.length} 筆 AI 題目互動化資料，清理 ${archived.length} 個封存對話訊息`;
  },

  async name_moderation_scan() {
    const rows = await db.select({ userId: users.userId, displayName: users.displayName }).from(users).where(eq(users.status, "active"));
    let blocked = 0;
    for (const row of rows) {
      const check = checkDisplayName(row.displayName);
      if (check.ok) continue;
      const now = new Date();
      await notify({ userId: row.userId, kind: "admin_notice", title: "名稱違反 StudyNova 規範", body: `你的名稱「${row.displayName}」含有不適當內容，帳號已永久封鎖。原因：${check.reason}`, link: "/support", dedupeKey: `name-block:${row.userId}:${now.toISOString().slice(0, 10)}` });
      await db.update(users).set({ status: "blocked", blockedReason: `名稱審查違規：${check.reason}`, blockedAt: now, blockedUntil: null, nameModerationStatus: "blocked", nameModerationReason: check.reason, nameLastCheckedAt: now, updatedAt: now }).where(eq(users.userId, row.userId));
      await db.delete(sessions).where(eq(sessions.userId, row.userId));
      blocked += 1;
    }
    return `名稱巡檢完成：檢查 ${rows.length} 個帳號，永久封鎖 ${blocked} 個違規帳號`;
  },

  async session_cleanup() {
    const { purgeExpiredSessions } = await import("./auth");
    await purgeExpiredSessions();
    await db.delete(notifications).where(sql`${notifications.createdAt} < now() - interval '90 days'`);
    return "已清理過期 session 與 90 天前通知";
  },
  async quiz_expiry_cleanup() {
    const expired = await db.delete(quizzes).where(sql`${quizzes.expiresAt} is not null and ${quizzes.expiresAt} <= now()`).returning({ id: quizzes.id });
    return `已清理 ${expired.length} 份超過 3 天的 AI 題組`;
  },

  async compression_process(payload) {
    const { processCompressionJob } = await import("./compression");
    const jobId = typeof payload.jobId === "string" ? payload.jobId : "";
    if (!jobId) throw new Error("缺少壓縮工作 ID");
    await processCompressionJob(jobId, (payload.settings ?? {}) as Record<string, number>);
    return `已完成壓縮工作 ${jobId}`;
  },

  async compression_batch(payload) {
    const { processCompressionBatch } = await import("./compression");
    const batchId = typeof payload.batchId === "string" ? payload.batchId : "";
    if (!batchId) throw new Error("缺少批次 ID");
    await processCompressionBatch(batchId, (payload.settings ?? {}) as Record<string, number>);
    return `已完成批次 ZIP ${batchId}`;
  },

  async announcement_publish(payload) {
    const id = typeof payload.announcementId === "string" ? payload.announcementId : "";
    const announcement = id ? (await db.select().from(announcements).where(eq(announcements.id, id)).limit(1))[0] : null;
    if (!announcement) throw new Error("找不到排程公告");
    if (announcement.status === "archived" || announcement.status === "draft") return `公告 ${announcement.title} 仍為${announcement.status === "draft" ? "草稿" : "封存"}，未發布`;
    if (announcement.status !== "published") await db.update(announcements).set({ status: "published" }).where(eq(announcements.id, announcement.id));
    const allUsers = await db.select({ userId: users.userId }).from(users).where(eq(users.status, "active"));
    const proUsers = await db.select({ userId: memberships.userId, expiresAt: memberships.expiresAt }).from(memberships).where(eq(memberships.tier, "pro"));
    const proIds = new Set(proUsers.filter((row) => !row.expiresAt || new Date(row.expiresAt) > new Date()).map((row) => row.userId));
    const audienceIds = new Set(Array.isArray(announcement.audienceIds) ? announcement.audienceIds : []);
    const targets = allUsers.filter((row) => announcement.audience === "all" || (announcement.audience === "pro" && proIds.has(row.userId)) || (announcement.audience === "users" && audienceIds.has(row.userId)) || (announcement.audience === "group" && audienceIds.has(row.userId)));
    let sent = 0;
    for (const target of targets) {
      const created = await notify({ userId: target.userId, kind: "announcement", title: `📢 ${announcement.title}`, body: announcement.body.slice(0, 200), link: announcement.link, dedupeKey: `ann:${announcement.id}:${target.userId}`, push: announcement.push });
      if (created) sent += 1;
      if (announcement.email) {
        const profile = (await db.select({ email: users.email, displayName: users.displayName }).from(users).where(eq(users.userId, target.userId)).limit(1))[0];
        if (profile?.email) await sendAccountEmail(profile.email, systemAnnouncementEmailTemplate({ displayName: profile.displayName, title: announcement.title, body: announcement.body, link: announcement.link, category: announcement.category, tags: announcement.tags }), { kind: "announcement_email", origin: "automatic", displayName: profile.displayName, metadata: { announcementId: announcement.id, userId: target.userId, source: "scheduled_announcement" } });
      }
    }
    return `已推播公告 ${announcement.title}，通知 ${sent} 位使用者`;
  },

  async activity_promote(payload) {
    const id = typeof payload.activityId === "string" ? payload.activityId : "";
    const activity = id ? (await db.select().from(activities).where(eq(activities.id, id)).limit(1))[0] : null;
    if (!activity) throw new Error("找不到排程活動");
    if (!activity.notifyOnStart) return `活動 ${activity.title} 已設定不發送開始推播`;
    const allUsers = await db.select({ userId: users.userId }).from(users).where(eq(users.status, "active"));
    let sent = 0;
    for (const target of allUsers) {
      const created = await notify({ userId: target.userId, kind: "activity", title: `◇ 活動開始：${activity.title}`, body: activity.description || "新的學習活動已開始，快來參加吧！", link: "/activities", dedupeKey: `activity-start:${activity.id}:${target.userId}`, push: true });
      if (created) sent += 1;
    }
    return `已推播活動 ${activity.title}，通知 ${sent} 位使用者`;
  },

  async ai_background_batch(payload) {
    const jobId = typeof payload.jobId === "string" ? payload.jobId : "";
    if (!jobId) throw new Error("缺少 AI 背景工作 ID");
    const progress = await processAiBackgroundBatch(jobId);
    if (progress && progress.remainingItems > 0 && ["queued", "processing"].includes(progress.status)) {
      await queue().enqueue({
        name: "ai_background_batch",
        payload: { jobId },
        uniqueKey: `ai-background:${jobId}:continue:${progress.nextRunAt?.getTime() ?? Date.now()}`,
        runAt: progress.nextRunAt ?? new Date(),
      });
    }
    return progress ? `AI 背景工作進度 ${progress.completedItems}/${progress.totalItems}` : "AI 背景工作不存在";
  },

  async tts_job(payload) {
    const jobId = typeof payload.jobId === "string" ? payload.jobId : "";
    if (!jobId) throw new Error("缺少舊版朗讀工作 ID");
    await db.update(ttsJobs).set({ status: "cancelled", errorCode: "TTS_BROWSER_SPEECH_ONLY", errorMessage: "伺服器音檔朗讀已停用，請改用裝置內建朗讀。", updatedAt: new Date() }).where(and(eq(ttsJobs.id, jobId), sql`${ttsJobs.status} in ('queued', 'processing')`));
    return `舊版朗讀工作 ${jobId} 已停用，未產生音檔`;
  },

  async pk_bot_turn(payload) {
    const jobId = typeof payload.jobId === "string" ? payload.jobId : "";
    if (!jobId) throw new Error("缺少 Bot 回合工作 ID");
    const result = await processPkBotJob(jobId);
    if (result.nextJobId) {
      const next = (await db.select({ availableAt: pkBotJobs.availableAt }).from(pkBotJobs).where(eq(pkBotJobs.id, result.nextJobId)).limit(1))[0];
      await queue().enqueue({ name: "pk_bot_turn", payload: { jobId: result.nextJobId }, uniqueKey: `pk-bot:${result.nextJobId}:${next?.availableAt?.getTime() ?? Date.now()}`, runAt: next?.availableAt ?? new Date() });
    } else if (!result.done) {
      const current = (await db.select({ status: pkBotJobs.status, availableAt: pkBotJobs.availableAt }).from(pkBotJobs).where(eq(pkBotJobs.id, jobId)).limit(1))[0];
      if (current?.status === "queued") await queue().enqueue({ name: "pk_bot_turn", payload: { jobId }, uniqueKey: `pk-bot:${jobId}:${current.availableAt.getTime()}`, runAt: current.availableAt });
    }
    return result.done ? `Bot 回合 ${jobId} 已完成` : `Bot 回合 ${jobId} 等待開場`;
  },

  async question_analysis_batch(payload) {
    const batchId = typeof payload.batchId === "string" ? payload.batchId : "";
    if (!batchId) throw new Error("缺少批次分析 ID");
    const batch = (await db.select().from(questionAnalysisBatches).where(eq(questionAnalysisBatches.id, batchId)).limit(1))[0];
    if (!batch) throw new Error("找不到批次分析");
    if (["completed", "partial", "cancelled"].includes(batch.status)) return `批次 ${batchId} 已完成`;
    await db.update(questionAnalysisBatches).set({ status: "running", updatedAt: new Date() }).where(eq(questionAnalysisBatches.id, batchId));
    let processed = batch.processed;
    let succeeded = batch.succeeded;
    let failed = batch.failed;
    let qualityFailed = batch.qualityFailed;
    for (const questionId of batch.questionIds.slice(batch.processed)) {
      const current = (await db.select({ status: questionAnalysisBatches.status }).from(questionAnalysisBatches).where(eq(questionAnalysisBatches.id, batchId)).limit(1))[0];
      if (current?.status === "cancelled") break;
      const question = (await db.select().from(questions).where(eq(questions.id, questionId)).limit(1))[0];
      try {
        if (!question) throw new Error("題目不存在");
        const existing = (await db.insert(questionAnalysisJobs).values({ questionId, requestedBy: batch.requestedBy, status: "analyzing", attempts: 1 }).returning())[0];
        const analysis = await analyzeQuestionWithAi(question, batch.requestedBy ?? "system");
        await db.update(questionAnalysisJobs).set({ status: analysis.status, result: analysis.result, quality: analysis.quality, updatedAt: new Date() }).where(eq(questionAnalysisJobs.id, existing.id));
        succeeded += 1;
        if (!analysis.quality.passed) qualityFailed += 1;
      } catch (error) {
        failed += 1;
        console.error("[question-analysis-batch] item failed", { batchId, questionId, error });
      }
      processed += 1;
      await db.update(questionAnalysisBatches).set({ processed, succeeded, failed, qualityFailed, updatedAt: new Date() }).where(eq(questionAnalysisBatches.id, batchId));
    }
    const finalStatus = processed >= batch.total ? (failed ? "partial" : "completed") : "cancelled";
    await db.update(questionAnalysisBatches).set({ status: finalStatus, processed, succeeded, failed, qualityFailed, completedAt: new Date(), updatedAt: new Date() }).where(eq(questionAnalysisBatches.id, batchId));
    return `批次分析完成：${succeeded} 成功、${qualityFailed} 品質待審核、${failed} 失敗`;
  },
};

/** 匯出 handlers 供測試直接呼叫（例如停用的 inactive_reminder no-op 斷言）；drain 仍走同一份表。 */
export const jobHandlers: Record<JobName, (payload: JobPayload) => Promise<string>> = handlers;

/* ------------------------------------------------------------ helpers */

export function isWeekOpen(week: {
  status: string;
  openMode: string;
  openDays: number[];
  openTime: string;
  closeTime: string;
  openFrom: Date | null;
  openUntil: Date | null;
}): boolean {
  if (week.status !== "published") return false;
  if (week.openMode === "manual_close") return false;
  if (week.openMode === "manual_open") {
    const now = new Date();
    if (week.openFrom && now < new Date(week.openFrom)) return false;
    if (week.openUntil && now > new Date(week.openUntil)) return false;
    return true;
  }
  const day = localWeekday();
  if (!week.openDays.includes(day)) return false;
  const hm = localHm();
  return hm >= week.openTime && hm <= week.closeTime;
}

/* ------------------------------------------------------ pg adapter */

class PostgresQueue implements QueueAdapter {
  readonly name = "postgres";

  async enqueue(job: { name: JobName; payload?: JobPayload; uniqueKey: string; runAt?: Date }) {
    const rows = await db
      .insert(jobQueue)
      .values({ name: job.name, payload: job.payload ?? {}, uniqueKey: job.uniqueKey, runAt: job.runAt ?? new Date() })
      .onConflictDoNothing()
      .returning({ id: jobQueue.id });
    return { queued: Boolean(rows[0]) };
  }

  async drain(limit = 20, budgetMs = 25_000) {
    const drainStartedAt = Date.now();
    const staleBefore = new Date(Date.now() - 10 * 60_000);
    await db.update(jobQueue).set({ status: "pending", lastError: "Worker lease expired; job recovered for retry", startedAt: null }).where(and(eq(jobQueue.status, "running"), lte(jobQueue.startedAt, staleBefore)));
    const due = await db
      .select()
      .from(jobQueue)
      .where(and(eq(jobQueue.status, "pending"), lte(jobQueue.runAt, new Date())))
      // Priority is stored in the job payload so existing queue rows remain
      // compatible. Pro jobs go first; within the same tier FIFO is preserved.
      .orderBy(sql`case when ${jobQueue.payload}->>'priority' = 'pro' then 0 else 1 end`, jobQueue.runAt, jobQueue.createdAt)
      .limit(limit);
    const results: Array<{ name: string; ok: boolean; detail: string }> = [];
    let processed = 0;
    let failed = 0;
    const runOne = async (job: typeof due[number]) => {
      const claimed = await db
        .update(jobQueue)
        .set({ status: "running", startedAt: new Date(), attempts: sql`${jobQueue.attempts} + 1` })
        .where(and(eq(jobQueue.id, job.id), eq(jobQueue.status, "pending")))
        .returning({ id: jobQueue.id });
      if (!claimed[0]) return;
      try {
        const handler = handlers[job.name as JobName];
        if (!handler) throw new Error(`unknown job ${job.name}`);
        const detail = await handler(job.payload ?? {});
        await db.update(jobQueue).set({ status: "done", finishedAt: new Date(), lastError: "" }).where(eq(jobQueue.id, job.id));
        results.push({ name: job.name, ok: true, detail });
        console.info("[queue] job completed", { jobId: job.id, name: job.name, attempts: job.attempts + 1, detail });
        processed += 1;
      } catch (err) {
        const message = err instanceof Error ? err.message.slice(0, 300) : "unknown";
        const attemptNumber = job.attempts + 1;
        const errorDetails = err && typeof err === "object" ? (err as { details?: { category?: unknown } }).details : undefined;
        const providerCategory = typeof errorDetails?.category === "string" ? errorDetails.category : "";
        const providerTransient = ["timeout", "rate_limited", "quota_exhausted", "server_error", "bad_gateway", "service_unavailable", "gateway_timeout", "network"].includes(providerCategory);
        // Database connection blips (Neon waking from suspend, a stale pooled
        // connection) ride the 5-attempt branch below: a short first backoff
        // suits a wake-up better than the provider branch's 3 attempts. The
        // handler above already avoids marking the document failed for these,
        // so the user only sees a failure once retries are exhausted.
        const dbTransient = isTransientDbError(err);
        const retryableQueue = Boolean(err && typeof err === "object" && (err as { retryableQueue?: unknown }).retryableQueue) || providerTransient;
        const maxAttempts = providerTransient ? 3 : 5;
        if (retryableQueue && attemptNumber < maxAttempts) {
          // Provider load, rate limits and timeouts are not OCR failures. Keep
          // the import queued and retry with backoff without surfacing a red
          // failure state to the admin.
          const baseDelayMs = Math.min(15 * 60_000, 60_000 * 2 ** Math.min(attemptNumber - 1, 4));
          const delayMs = Math.round(baseDelayMs * (0.75 + Math.random() * 0.5));
          await db.update(jobQueue).set({ status: "pending", lastError: message, runAt: new Date(Date.now() + delayMs), startedAt: null, finishedAt: null }).where(eq(jobQueue.id, job.id));
          results.push({ name: job.name, ok: false, detail: `暫時忙碌，已排隊重試（${Math.ceil(delayMs / 60000)} 分鐘後）` });
          console.warn("[queue] job retry scheduled", { jobId: job.id, name: job.name, attempts: attemptNumber, maxAttempts, retryableQueue: true, dbTransient, retryAt: new Date(Date.now() + delayMs).toISOString(), error: message });
        } else if (!retryableQueue && attemptNumber < maxAttempts) {
          const baseDelayMs = Math.min(15 * 60_000, 30_000 * 2 ** (attemptNumber - 1));
          const delayMs = Math.round(baseDelayMs * (0.75 + Math.random() * 0.5));
          await db.update(jobQueue).set({ status: "pending", lastError: message, runAt: new Date(Date.now() + delayMs), startedAt: null, finishedAt: null }).where(eq(jobQueue.id, job.id));
          results.push({ name: job.name, ok: false, detail: `retry ${attemptNumber + 1}/${maxAttempts} scheduled in ${Math.ceil(delayMs / 1000)}s: ${message}` });
          console.warn("[queue] job retry scheduled", { jobId: job.id, name: job.name, attempts: attemptNumber, maxAttempts, retryableQueue: false, dbTransient, retryAt: new Date(Date.now() + delayMs).toISOString(), error: message });
        } else {
          await db.update(jobQueue).set({ status: "failed", lastError: message, finishedAt: new Date() }).where(eq(jobQueue.id, job.id));
          // Retries are exhausted: a reader document left in a progress state
          // would otherwise sit there until the 30-minute stuck sweeper flips
          // it. Fail it now with the real reason so the user sees it and can
          // press 重試. Never let this mark break the drain when the
          // database itself is down.
          if (job.name === "exam_vocabulary_import") {
            // 同理：重試耗盡就把 import job 標 failed 並寫明原因，後台才
            // 看得到失敗＋重試鈕；以前停在 queued，刷新也永遠不跑。
            const payload = (job.payload ?? {}) as { jobId?: unknown };
            const jobId = typeof payload.jobId === "string" ? payload.jobId : "";
            if (jobId) {
              try {
                await db.update(examVocabularyImportJobs)
                  .set({ status: "failed", progress: 100, errorMessage: `OCR 分析多次重試仍失敗：${message}`.slice(0, 500), updatedAt: new Date() })
                  .where(and(eq(examVocabularyImportJobs.id, jobId), sql`${examVocabularyImportJobs.status} in ('queued', 'processing')`));
              } catch (markError) {
                console.error("[queue] failed to mark exam vocabulary job failed after retries", { jobId, markError: markError instanceof Error ? markError.message : String(markError) });
              }
            }
          }
          if (job.name === "english_reader_analyze") {
            const payload = (job.payload ?? {}) as { documentId?: unknown };
            const documentId = typeof payload.documentId === "string" ? payload.documentId : "";
            if (documentId) {
              try {
                await markEnglishReaderFailed(documentId, formatReaderFailureReason(err, { exhausted: true }));
              } catch (markError) {
                console.error("[queue] failed to mark english reader document failed after retries", { jobId: job.id, documentId, markError: markError instanceof Error ? markError.message : String(markError) });
              }
            }
          }
          results.push({ name: job.name, ok: false, detail: `failed after ${maxAttempts} attempts: ${message}` });
          console.error("[queue] job failed permanently", { jobId: job.id, name: job.name, attempts: attemptNumber, maxAttempts, error: message });
          failed += 1;
        }
      }
    };
    const concurrency = due.length > 1 && due.every((job) => job.name === "exam_vocabulary_import") ? 20 : due.length > 1 && due.every((job) => job.name === "english_reader_analyze") ? 3 : 1;
    for (let index = 0; index < due.length; index += concurrency) {
      // Time budget: never start another job once this drain has run long;
      // remaining jobs stay pending for the next per-minute queue_drain.
      // (A single job already running cannot be interrupted, so handlers
      // themselves must stay batched/bounded — see study_reminder.)
      if (index > 0 && Date.now() - drainStartedAt > budgetMs) break;
      await Promise.all(due.slice(index, index + concurrency).map(runOne));
    }
    return { processed, failed, results };
  }

  async health() {
    const rows = await db
      .select({ count: sql<number>`count(*)::int` })
      .from(jobQueue)
      .where(eq(jobQueue.status, "pending"));
    return { status: "healthy" as const, detail: "PostgreSQL job queue", pending: rows[0]?.count ?? 0 };
  }
}

/* --------------------------------------------------- redis adapter */

class RedisQueue implements QueueAdapter {
  readonly name = "postgres-fallback";
  private fallback = new PostgresQueue();

  async enqueue(job: { name: JobName; payload?: JobPayload; uniqueKey: string; runAt?: Date }) {
    // This repository has no BullMQ Worker process. Never put work in Redis
    // where the deployed app/cron cannot consume it; PostgreSQL is authoritative.
    return this.fallback.enqueue(job);
  }

  /** Redis configuration is intentionally not used for dispatch until a consumer exists. */
  async drain(limit = 20, budgetMs = 25_000) {
    return this.fallback.drain(limit, budgetMs);
  }

  async health() {
    const pg = await this.fallback.health();
    return { status: "warning" as const, detail: "此部署未啟動 BullMQ consumer；工作已安全改走 PostgreSQL queue，需設定 queue_drain cron", pending: pg.pending };
  }
}

let adapter: QueueAdapter | null = null;
export function queue(): QueueAdapter {
  if (!adapter) adapter = process.env.REDIS_URL ? new RedisQueue() : new PostgresQueue();
  return adapter;
}

export const CRON_TASKS: Array<{ task: CronTask; label: string; schedule: string }> = [
  { task: "queue_drain", label: "背景工作佇列（AI／寄件／版本排程）", schedule: "每分鐘" },
  { task: "membership_expiry", label: "Nova Pro 到期提醒", schedule: "每日 10:00" },
  { task: "inactive_reminder", label: "久未登入關懷提醒（已停用，改手動名單）", schedule: "已停用" },
  { task: "session_cleanup", label: "Session / 通知清理", schedule: "每日 03:00" },
  { task: "data_retention", label: "保守資料保留清理", schedule: "每日 03:30" },
  { task: "active_pro_monthly", label: "每月活躍帳號 Pro 評選", schedule: "每月 1 日 03:20" },
  { task: "name_moderation_scan", label: "使用者名稱巡檢", schedule: "每 6 小時" },
  { task: "study_reminder", label: "每日讀書提醒", schedule: "每日 20:00" },
  { task: "grade_promotion", label: "年級升學（每年 9/1，全體升一級）", schedule: "每年 9 月 1 日 03:00" },
  { task: "weekly_leaderboard_settlement", label: "每週排行榜結算（已停用，改每月）", schedule: "已停用" },
  { task: "monthly_leaderboard_settlement", label: "每月排行榜結算（每年級前 3 名專屬頭像框）", schedule: "每月 1 日 00:05" },
];

export async function runCronTask(task: CronTask, taskUid: string) {
  const q = queue();
  if (task === "queue_drain") return { deduped: false, queued: false, ...(await q.drain(10)) };
  // Enqueue only and return immediately. The old code drained up to 50 jobs
  // synchronously inside the cron HTTP request, so one slow handler (or an
  // unrelated backlog) made cron-job.org report Timeout even though the
  // job itself was safely queued. The per-minute queue_drain cron executes
  // the work; admin manual runs show the queued job in the job list.
  const { queued } = await q.enqueue({ name: task, uniqueKey: `${task}:${taskUid}` });
  if (!queued) return { deduped: true, queued: false, processed: 0, failed: 0, results: [] as Array<{ name: string; ok: boolean; detail: string }> };
  return {
    deduped: false,
    queued: true,
    processed: 0,
    failed: 0,
    results: [{ name: task, ok: true, detail: "已排入背景佇列，將由每分鐘 queue_drain 執行；進度見後台 Cron 工作清單" }],
  };
}

export async function recentJobs(limit = 25) {
  return db.select().from(jobQueue).orderBy(desc(jobQueue.createdAt)).limit(limit);
}

export async function focusMinutesToday(userId: string) {
  const rows = await db
    .select({ minutes: sql<number>`coalesce(sum(${focusSessions.minutes}),0)::int` })
    .from(focusSessions)
    .where(and(eq(focusSessions.userId, userId), sql`${focusSessions.completedAt} >= current_date`));
  return rows[0]?.minutes ?? 0;
}
