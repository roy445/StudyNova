import { z} from "zod";
import { route, type RouteDef} from "../router";
import { aiConfigured, runAiJson} from "../ai";
import { fail} from "../core";
import { consumeFeature} from "../economy";
import { buildZoneAssistantSystemPrompt, getZoneAssistantSettings, ZONE_ASSISTANT_NAMES, type ZoneAssistantZone} from "../zone-assistant";

const chatBody = z.object({
zone: z.enum(["ielts", "toeic"]),
message: z.string().trim().min(1, "請輸入訊息").max(4000),
context: z
.object({
setId: z.string().max(120).optional(),
questionIndex: z.number().int().min(0).max(1000).optional(),
script: z.string().max(8000).optional(),
question: z.string().max(4000).optional(),
})
.optional(),
});

function buildContextBlock(context: NonNullable<z.infer<typeof chatBody>["context"]>): string {
const lines: string[] = [];
if (context.setId) lines.push(`題組 ID：${context.setId}`);
if (typeof context.questionIndex === "number") lines.push(`題號：第 ${context.questionIndex + 1} 題`);
if (context.question) lines.push(`題目：\n${context.question}`);
if (context.script) lines.push(`聽力稿／文章：\n${context.script}`);
return lines.join("\n\n");
}

export const routes: RouteDef[] = [
route({
method: "POST",
path: "/zones/assistant/chat",
auth: "admin",
rate: { limit: 25, windowSec: 60, key: "zone-assistant-chat"},
handler: async (ctx) => {
const user = ctx.requireUser();
const body = await ctx.json(chatBody);
const zone: ZoneAssistantZone = body.zone;
if (!aiConfigured()) throw fail("AI_NOT_CONFIGURED");
// 與 Novi 共用 learning_ai_chat 額度（每日免費 10 次／Pro 40 次）。
await consumeFeature(user.userId, "learning_ai_chat");
const settings = await getZoneAssistantSettings(zone);
const system = buildZoneAssistantSystemPrompt(zone, settings);
const contextBlock = body.context? buildContextBlock(body.context): "";
const { data, meta} = await runAiJson<{ reply?: string; citedEvidence?: string}>(
{
feature: "learning_ai_chat",
userId: user.userId,
system:
system +
'\n回傳 JSON：{"reply":"回覆內容（markdown，繁體中文為主）","citedEvidence":"本次講解引用的題目文字或聽力稿原文（簡短引用；若無題目上下文可為空字串）"}。只回傳 JSON，不要加其他文字。',
parts: [
{
kind: "text",
text: contextBlock
? `學生正在做的題目上下文（講解必須引用這裡的原文作證據）：\n${contextBlock}\n\n學生問題：${body.message}`
: `學生問題：${body.message}`,
},
],
maxOutputTokens: 2400,
},
{},
);
const reply = (data.reply?? "").trim() || meta.text.trim();
if (!reply) {
console.error("[zone-assistant] provider returned no usable reply", { zone, provider: meta.provider, model: meta.model});
throw fail("AI_EMPTY_RESULT", { message: `${ZONE_ASSISTANT_NAMES[zone]}這次沒有回傳可用答案，請重新送出。`});
}
return {
reply,
citedEvidence: (data.citedEvidence?? "").trim() || undefined,
};
},
}),
route({
method: "GET",
path: "/zones/assistant/voice",
auth: "admin",
handler: async (ctx) => {
const zone = ctx.query.get("zone") === "toeic" ? "toeic" : "ielts";
const settings = await getZoneAssistantSettings(zone);
return { voiceName: settings.voiceName ?? "", voiceLang: settings.voiceLang ?? "auto" };
},
}),
];
