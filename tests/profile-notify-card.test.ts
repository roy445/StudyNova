import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
const page = readFileSync("src/app/(app)/profile/page.tsx", "utf8");
describe("profile notification card", () => {
  it("notification is its own prominent card separate from password", () => {
    expect(page).toContain('title="🔔 推播通知"');
    expect(page).toContain('title="密碼"');
    expect(page).toContain("🔔 開啟通知");
    expect(page.indexOf("推播通知")).toBeLessThan(page.indexOf('title="密碼"'));
    expect(page).not.toContain(">\n                    開啟推播");
  });
});
