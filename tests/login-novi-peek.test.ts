import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

/**
 * Login Novi peek (Wei 2026-12-11, screenshot): the Novi avatar peeking over
 * the top edge of the login card was cut off — only a small half showed.
 * Root cause: .auth-card had overflow: hidden while the avatar div pulls
 * -mt-16 (64px) up over the card's top edge, so everything above the card's
 * top border was clipped.
 *
 * NOTE 2026-12-11: the login page was refactored into a 9-line server
 * wrapper (src/app/login/page.tsx, maintenance state only) + LoginClient.tsx
 * (the actual markup). These tests read LoginClient.tsx, not page.tsx.
 */
describe("login Novi peek", () => {
  it(".auth-card no longer clips its children", () => {
    const css = read("src/app/globals.css");
    expect(css).toContain(".auth-card { position: relative; overflow: visible; }");
    expect(css).not.toMatch(/\.auth-card \{[^}]*overflow: hidden/);
  });
  it("the login avatar still peeks over the card's top edge", () => {
    const page = read("src/app/login/LoginClient.tsx");
    expect(page).toContain('<div className="-mt-16 mb-2 flex justify-center"><NoviAvatar size={72} state="happy" /></div>');
  });
  it("mobile (390px): fluid card, side padding, centred avatar — nothing fixed-width to overflow", () => {
    const page = read("src/app/login/LoginClient.tsx");
    expect(page).toContain("px-4 py-8");
    expect(page).toContain("w-full max-w-md");
    expect(page).not.toMatch(/w-\[\d+px\]/);
    const css = read("src/app/globals.css");
    // The decorative scan/orbit pseudos stay hidden, so making the card
    // overflow visible cannot leak decoration outside it.
    expect(css).toContain(".auth-card::before, .auth-card::after { display: none; }");
  });
});
