import { readFileSync } from "node:fs";
import { describe, expect, it } from "vitest";

const page = readFileSync("src/app/(app)/gsat/listening/[id]/page.tsx", "utf8");

describe("GSAT listening audio cannot be seeked", () => {
  it("progress is display-only, no drag/click/keyboard seek", () => {
    expect(page).toContain('role="progressbar"');
    expect(page).not.toContain("seekToFraction");
    expect(page).not.toContain("onPointerDown");
    expect(page).not.toContain("ArrowRight");
    expect(page).toContain("進度條不能拖動或快轉");
  });
  it("reverts seeking attempts; no play/pause control at all (Wei 2026-12-14)", () => {
    expect(page).toContain('addEventListener("seeking"');
    expect(page).toContain("audio.currentTime = lastPlayedRef.current");
    // Autoplay after the 注意事項 start click; the student cannot pause.
    expect(page).toContain("audio.play()");
    expect(page).not.toContain("audio.pause()");
    expect(page).not.toContain("const toggle =");
  });
});
