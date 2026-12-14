import { readFileSync } from "node:fs";
import { describe, expect, it } from "vitest";
import { LISTENING_EXAM_SECONDS } from "@/lib/exam-mode";
const page = readFileSync("src/app/(app)/gsat/listening/[id]/page.tsx", "utf8");
describe("listening stable audio + 50min + submit gate", () => {
  it("freezes signed src so refetch cannot restart playback", () => {
    expect(page).toContain("const [stableSrc] = useState(src)");
    expect(page).toContain("src={stableSrc}");
    expect(page).not.toContain("<audio ref={audioRef} src={src}");
  });
  it("resumes at last position on stream error", () => {
    expect(page).toContain("audio.currentTime = at");
  });
  it("fixed 50 minutes", () => { expect(LISTENING_EXAM_SECONDS).toBe(3000); });
  it("submit disabled until all answered", () => {
    expect(page).toContain("disabled={doneCount < total || submitting}");
  });
});
