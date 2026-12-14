// Post-exam AI 解析 + 評語 (Wei 2026-12-14).
//
// After a timed exam, each auto-scored question can show a 解析 and a
// per-student 評語:
// - 解析： the official detailed 詳解 when the paper has one; otherwise an
// AI-generated explanation, labelled 「AI生成」 everywhere and cached on
// the question (questions.metadata.aiExplanation, fingerprint-checked)
// so the next student reuses it instead of paying to regenerate it.
// - 評語： always personal to THIS attempt (what this student picked and
// what to do next), stored on the attempt
// (examHubUsageLogs.metadata.postExamAnalysis) — never shared.
//
// Honesty / cost rules:
// - Generation is explicit (student taps the button), batched: one tap
// covers up to POST_EXAM_BATCH_SIZE questions (wrong + unanswered
// first) and consumes exactly 1 unit of the ask-AI quota
// (ai_solution, no Nova — same precedent as translation judging).
// Already-generated 解析/評語 are returned from cache with no charge.
// - The correct answer from the paper's key is ground truth in the
// prompt; the AI must explain it, never dispute it. Replies that are
// unusable (too short, 「資訊不足」, provider names, 待補） are dropped,
// not cached — the question stays honestly 「尚無詳細解析」.
// - Image-only questions (figure needed, stem carries no text) are not
// sent to the AI at all: explaining a question it cannot see would be
// fabrication. The UI says so plainly.
// - Student-facing text never mentions a model or provider name.

import { runAi} from "./ai";
import { parseJudgmentJson} from "./translation-judging";

export const POST_EXAM_ANALYSIS_FEATURE = "post_exam_analysis" as const;
/** Questions covered by one generation tap (= 1 ask-AI quota unit). */
export const POST_EXAM_BATCH_SIZE = 16;
/** Questions per AI call inside a batch (output-size bound). */
export const POST_EXAM_CHUNK_SIZE = 6;
/** Input-char bound per AI call (reading passages repeat per question). */
export const POST_EXAM_CHUNK_MAX_CHARS = 9000;

export type PostExamQuestionInput = {
questionId: string;
number: number;
type: string;
topic: string;
stem: string;
options: string[];
correctAnswer: string[];
studentAnswer: string | string[];
answered: boolean;
correct: boolean | null;
/** True when no official/cached detailed 解析 exists yet. */
needExplanation: boolean;
/** Official or cached 解析 text, as context for the 評語 (may be ""). */
knownExplanation: string;
};

export type PostExamGenerated = {
questionId: string;
explanation?: string;
comment?: string;
};

const PROVIDER_NAME_RE = /openai|chatgpt|gemini|nvidia|claude|anthropic/i;
const UNUSABLE_RE = /待補|資訊不足|無法判斷|無法可靠|看不清楚|圖片無法/;

function cleanGeneratedText(value: unknown, min: number, max: number): string | undefined {
if (typeof value!== "string") return undefined;
const text = value.trim();
if (text.length < min || text.length > max) return undefined;
if (PROVIDER_NAME_RE.test(text) || UNUSABLE_RE.test(text)) return undefined;
return text;
}

/**
* Validate + normalize one chunk's raw AI JSON against the questions that
* were actually asked (matched by question number — the AI never sees or
* invents question ids). Unusable fields are dropped per-question; a
* question with neither usable field simply does not appear.
*/
export function validatePostExamBatch(
raw: unknown,
inputs: PostExamQuestionInput[],
): PostExamGenerated[] {
if (!raw || typeof raw!== "object") return [];
const items = (raw as Record<string, unknown>).items;
if (!Array.isArray(items)) return [];
const byNumber = new Map(inputs.map((input) => [input.number, input]));
const out: PostExamGenerated[] = [];
const seen = new Set<string>();
for (const item of items) {
if (!item || typeof item!== "object") continue;
const rec = item as Record<string, unknown>;
const number = typeof rec.number === "number"? rec.number: Number(rec.number);
const input = byNumber.get(number);
if (!input || seen.has(input.questionId)) continue;
const explanation = input.needExplanation
? cleanGeneratedText(rec.explanation, 30, 1200)
: undefined;
const comment = cleanGeneratedText(rec.comment, 12, 400);
if (!explanation &&!comment) continue;
seen.add(input.questionId);
out.push({
questionId: input.questionId,
...(explanation? { explanation}: {}),
...(comment? { comment}: {}),
});
}
return out;
}

function formatAnswer(value: string | string[]): string {
if (Array.isArray(value)) return value.filter(Boolean).join("、") || "未作答";
return value.trim() || "未作答";
}

export function postExamPrompt(inputs: PostExamQuestionInput[]): { system: string; user: string} {
const system =
"你是台灣高中英文老師，正在幫學生檢討剛考完的英文試卷。請用繁體中文回答，只輸出 JSON，不要輸出其他文字，也不要提到任何模型或 AI 供應商名稱。正確答案是官方答案，必須以它為準解釋，不可以質疑或改答案。";
const blocks = inputs.map((input) => {
const lines = [
`${input.topic? `（${input.topic}）`: ""}`,
`題目：${input.stem}`,
];
if (input.options.length) {
lines.push(`選項：${input.options.map((option, i) => `(${String.fromCharCode(65 + i)}) ${option}`).join("　")}`);
}
lines.push(`正確答案：${formatAnswer(input.correctAnswer)}`);
lines.push(
input.answered
? `學生答案：${formatAnswer(input.studentAnswer)}（${input.correct? "答對": "答錯"}）`
: "學生答案：未作答",
);
if (!input.needExplanation && input.knownExplanation) {
lines.push(`已有解析（供寫評語參考，不要重寫）：${input.knownExplanation}`);
}
lines.push(input.needExplanation? "需要：解析 + 評語": "需要：只要評語，explanation 回空字串");
return lines.join("\n");
});
const user = [
"請逐題產生解析與評語。",
...blocks,
"規則：",
"1. 解析（explanation）120 到 220 字：說明為什麼正確答案是對的（關鍵字義、文法點或文章線索），學生答錯時也要說明他選的為什麼錯。不要只重複正確答案。",
"2. 評語（comment）40 到 80 字：針對這位學生這一題的作答，指出他這次的問題或做對的地方，並給一個具體的下一步（例如複習哪個字、哪種句型、答題時先看什麼）。不要空泛鼓勵，不要每題寫一樣的話。",
"3. 題目資訊不足以可靠解釋時，explanation 回空字串，不要猜測題目內容。",
'只輸出 JSON：{"items":[{"number":題號,"explanation":"解析","comment":"評語"}]}，每一題都要有一筆。',
].join("\n\n");
return { system, user};
}

/** Split a batch into AI-call chunks bounded by count and input size. */
export function chunkPostExamInputs(inputs: PostExamQuestionInput[]): PostExamQuestionInput[][] {
const chunks: PostExamQuestionInput[][] = [];
let current: PostExamQuestionInput[] = [];
let chars = 0;
for (const input of inputs) {
const size = input.stem.length + input.options.join("").length + input.knownExplanation.length;
if (current.length && (current.length >= POST_EXAM_CHUNK_SIZE || chars + size > POST_EXAM_CHUNK_MAX_CHARS)) {
chunks.push(current);
current = [];
chars = 0;
}
current.push(input);
chars += size;
}
if (current.length) chunks.push(current);
return chunks;
}

type AiCall = (req: {
feature: string;
system?: string;
parts: Array<{ kind: "text"; text: string}>;
json?: boolean;
temperature?: number;
maxOutputTokens?: number;
userId?: string | null;
}) => Promise<{ text: string}>;

/**
* Generate 解析/評語 for one batch, chunk by chunk. A failed chunk does
* not sink the others — whatever was generated is returned and stored,
* the rest stays pending. Never throws.
*/
export async function generatePostExamAnalysis(args: {
inputs: PostExamQuestionInput[];
userId: string;
aiCall?: AiCall;
}): Promise<PostExamGenerated[]> {
const call: AiCall =
args.aiCall??
(async (req) => {
const out = await runAi(req);
return { text: out.text};
});
const generated: PostExamGenerated[] = [];
for (const chunk of chunkPostExamInputs(args.inputs)) {
try {
const { system, user} = postExamPrompt(chunk);
const out = await call({
feature: POST_EXAM_ANALYSIS_FEATURE,
system,
parts: [{ kind: "text", text: user}],
json: true,
temperature: 0.2,
maxOutputTokens: 5000,
userId: args.userId,
});
generated.push(...validatePostExamBatch(parseJudgmentJson(out.text), chunk));
} catch {
// Chunk failed: keep going; un-generated questions stay pending and
// the caller refunds the quota unit if nothing was generated at all.
}
}
return generated;
}

/** Stored per-attempt 評語 map (examHubUsageLogs.metadata.postExamAnalysis). */
export type StoredPostExamAnalysis = {
items: Record<string, { comment: string; generatedAt: string}>;
updatedAt: string;
};

export function parseStoredPostExamAnalysis(metadata: Record<string, unknown>): StoredPostExamAnalysis {
const raw = metadata.postExamAnalysis;
const items: StoredPostExamAnalysis["items"] = {};
if (raw && typeof raw === "object" &&!Array.isArray(raw)) {
const rawItems = (raw as Record<string, unknown>).items;
if (rawItems && typeof rawItems === "object" &&!Array.isArray(rawItems)) {
for (const [questionId, value] of Object.entries(rawItems as Record<string, unknown>)) {
if (!value || typeof value!== "object" || Array.isArray(value)) continue;
const comment = (value as Record<string, unknown>).comment;
if (typeof comment === "string" && comment.trim()) {
items[questionId] = {
comment: comment.trim(),
generatedAt: String((value as Record<string, unknown>).generatedAt?? ""),
};
}
}
}
}
return { items, updatedAt: ""};
}
