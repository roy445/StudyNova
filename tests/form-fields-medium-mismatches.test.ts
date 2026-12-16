import { describe, expect, it} from "vitest";
import { readFileSync} from "node:fs";
import { resolve} from "node:path";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

const examHubs = read("src/app/admin/exam-hubs/page.tsx");
const challenge = read("src/app/(app)/challenge/page.tsx");
const panelsB = read("src/features/study/panels-b.tsx");
const panelsC = read("src/features/study/panels-c.tsx");

describe("exam-hubs admin form fields", () => {
it("exposes the marquee toggle for the announcement", () => {
expect(examHubs).toContain("建立時同步發布跑馬燈公告");
expect(examHubs).toContain("checked={form.showMarquee}");
// Reset after create so the next hub does not silently publish one too.
expect(examHubs).toContain('announcement: "", showMarquee: false');
});

it("lets the admin edit answer and explanation in AI question review", () => {
expect(examHubs).toContain("答案（多個答案以 | 分隔）");
expect(examHubs).toContain("answer: e.target.value.split");
expect(examHubs).toContain("explanation: e.target.value");
expect(examHubs).toContain("答案不可空白");
});

it("resets generation material state per hub", () => {
expect(examHubs).toContain("uploadedMaterialIdsByHub");
expect(examHubs).not.toContain("const [uploadedMaterialIds,");
expect(examHubs).toContain("function activateHub");
expect(examHubs).toContain("materialIds: materialIds.join(\",\")");
expect(examHubs).toContain("本專區尚未確認匯入任何教材");
});
});

describe("challenge form fields", () => {
it("disables the wordbank consistently for mine/vocabulary sources", () => {
const disables = challenge.match(/disabled=\{cForm\.source === "mine" \|\| cForm\.source === "vocabulary"\}/g)?? [];
const selfDisables = challenge.match(/disabled=\{selfForm\.source === "mine" \|\| selfForm\.source === "vocabulary"\}/g)?? [];
expect(disables).toHaveLength(1);
expect(selfDisables).toHaveLength(1);
});

it("hides direction for listening / part-of-speech / meaning modes", () => {
expect(challenge).toContain('const DIRECTIONLESS_MODES: ChallengeMode[] = ["listening", "part_of_speech", "meaning"]');
expect(challenge).toContain("directionApplies(selfForm.challengeMode)");
expect(challenge).toContain("directionApplies(cForm.challengeMode)");
    // A hidden direction must not leak a stale/mixed value into the session.
    expect(challenge).toContain('direction: directionApplies(cForm.challengeMode) ? cForm.direction : "en2zh"');
});

it("lets the creator choose opponent friends instead of inviting everyone", () => {
expect(challenge).toContain("邀請對手（好友）");
expect(challenge).toContain("inviteIds: chosenInviteIds");
expect(challenge).not.toContain("inviteIds: friends.data?.friends.map");
expect(challenge).toContain("請至少選擇一位好友作為對手");
});

it("labels the class room honestly (no school/grade/class fields server-side)", () => {
expect(challenge).toContain("班級讀書房（分類標籤）");
expect(challenge).toContain("沒有學校／年級／班級欄位");
expect(challenge).not.toContain("私人／好友／班級讀書房");
});
});

describe("panels-b AI question form fields", () => {
it("filters English-only question types by subject", () => {
expect(panelsB).toContain("questionTypesForSubject");
expect(panelsB).toContain('englishOnly: true');
expect(panelsB).toContain("questionTypesForSubject(form.subject).map");
});

it("has a reading passage field routed into the generate payload", () => {
expect(panelsB).toContain("閱讀文章（題組文章）");
expect(panelsB).toContain("");
expect(panelsB).toContain("閱讀測驗請貼上閱讀文章");
});

it("drops the mixed type (no ratio control server-side)", () => {
expect(panelsB).not.toContain('value="mixed"');
expect(panelsB).not.toContain("混合題型</option>");
});

it("exposes the time limit that the payload already sent", () => {
expect(panelsB).toContain("作答時間（分鐘）");
expect(panelsB).toContain("timeLimitSec: Math.max(1, Math.min(120,");
});
});

describe("panels-c speaking form fields", () => {
it("shows reference text only for recitation/reading and requires it there", () => {
expect(panelsC).toContain('mode === "speaking"');
expect(panelsC).toContain("朗讀／背誦必須提供");
expect(panelsC).toContain('reference.trim()');
});

it("has a dialogue topic field for speaking mode", () => {
expect(panelsC).toContain("對話主題");
expect(panelsC).toContain("`對話主題：${topic.trim()}`");
});
});
