import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { join } from "node:path";

const repoRoot = join(__dirname, "..");

function readSource(relativePath: string): string {
  return readFileSync(join(repoRoot, relativePath), "utf-8");
}

/**
 * Maintenance modal scroll bug (Wei, 2026-12-09): the recovery-time control
 * sat at the very bottom of the maintenance modal and could not be scrolled
 * to. Root cause: the shared Modal overlay was `flex items-center
 * justify-center` with no overflow of its own, so it relied entirely on the
 * dialog's own max-height + internal scroll. Whenever the dialog grew taller
 * than the viewport (max-height cap not applying, extreme zoom, short
 * viewport), flex centring clipped it equally at the top and bottom, the
 * page behind was locked (body overflow hidden), and the dialog itself had
 * no internal overflow to scroll — the bottom controls were unreachable.
 *
 * Fix: the overlay is itself the scroll container (overflow-y-auto) and the
 * dialog is vertically centred with m-auto — auto margins centre it when it
 * fits and collapse to 0 when it overflows, so the overlay scrolls the whole
 * dialog into reach. The same treatment applies to every other centred
 * overlay with the same pattern.
 */
describe("modal / overlay scroll reachability", () => {
  function modalSource(): string {
    const ui = readSource("src/components/ui.tsx");
    const start = ui.indexOf("export function Modal(");
    const end = ui.indexOf("export function Tabs(", start);
    expect(start).toBeGreaterThan(-1);
    return ui.slice(start, end);
  }

  it("Modal overlay is itself scrollable instead of only centring the dialog", () => {
    const modal = modalSource();
    expect(modal).toContain("fixed inset-0 z-[150] flex justify-center overflow-y-auto");
    expect(modal).not.toContain("items-center justify-center");
  });

  it("Modal dialog centres with m-auto and keeps its own max-height + scroll", () => {
    const modal = modalSource();
    expect(modal).toContain("m-auto overflow-y-auto");
    expect(modal).toContain("max-h-[calc(100dvh-1.5rem)]");
    expect(modal).toContain("sm:max-h-[calc(100dvh-2rem)]");
  });

  it("Modal dialog does not block scroll chaining to the overlay fallback", () => {
    // overscroll-contain on the dialog would stop wheel/touch from reaching
    // the overlay when the dialog itself cannot scroll. (Strip // comments
    // first: the fix is documented in a comment that names the property.)
    const code = modalSource().replace(/\/\/.*$/gm, "");
    expect(code).not.toContain("overscroll-contain");
  });

  it("maintenance modal uses the shared Modal and its recovery-time field is inside it", () => {
    const system = readSource("src/app/admin/system/page.tsx");
    expect(system).toContain('<Modal open={maintenanceAction !== null}');
    const modalOpen = system.indexOf('<Modal open={maintenanceAction !== null}');
    const timeField = system.indexOf('label="預計恢復時間（台灣時間）"');
    expect(timeField).toBeGreaterThan(modalOpen);
    expect(system).toContain('type="datetime-local"');
  });

  it("exam-prep PK overlays scroll and centre with m-auto", () => {
    const examPrep = readSource("src/app/(app)/exam-prep/page.tsx");
    // Mint rebuild: the scrim lost its glass blur (plan bans backdrop-blur)
    // and lightened bg-black/70 -> bg-black/50. Scroll + m-auto centring
    // is the logic under test and is unchanged.
    expect(examPrep).toContain('fixed inset-0 z-[80] grid overflow-y-auto bg-black/50 p-4');
    expect(examPrep).not.toContain("grid place-items-center");
    expect(examPrep).toContain('m-auto w-full max-w-lg');
    expect(examPrep).toContain('m-auto w-full max-w-md');
  });

  it("usage-rules overlay scrolls and centres with m-auto", () => {
    const shell = readSource("src/components/AppShell.tsx");
    // Mint rebuild: the scrim changed from bg-white/95 to a dark slate
    // scrim bg-[#1E293B]/40. Scroll + m-auto centring is unchanged.
    expect(shell).toContain('fixed inset-0 z-[120] flex justify-center overflow-y-auto bg-[#1E293B]/40 p-3 sm:p-5');
    expect(shell).toContain('m-auto flex max-h-[calc(100dvh-1.5rem)] w-full max-w-2xl flex-col overflow-hidden');
  });

  it("maintenance notice overlay keeps the working scroll pattern (regression guard)", () => {
    const notice = readSource("src/components/MaintenanceNotice.tsx");
    expect(notice).toContain('fixed inset-0 z-[94] grid overflow-y-auto');
    expect(notice).toContain('m-auto w-full max-w-lg');
  });

  it("Novi quick-chat panel is capped and scrollable on short viewports", () => {
    const css = readSource("src/app/globals.css");
    const rule = css.slice(css.indexOf(".novi-mobile-panel {"));
    expect(rule).toContain("max-height: calc(100dvh - 10rem)");
    expect(rule).toContain("overflow-y: auto");
  });

  it("floating ZoneAssistant panel lets its chat list shrink so the input stays reachable", () => {
    // Fixed-height panel (height: min(68dvh, 560px), overflow-hidden):
    // on short viewports the list's min-h-[240px] pushed the input row
    // below the panel's bottom edge. Inside the floating panel the list
    // must be allowed to shrink to 0; it still scrolls internally.
    const assistant = readSource("src/components/ZoneAssistant.tsx");
    expect(assistant).toContain("zone-assistant-list");
    const css = readSource("src/app/globals.css");
    const rule = css.slice(css.indexOf(".zone-assistant-panel .zone-assistant-list {"));
    expect(rule).toContain("min-height: 0");
    // The inline (in-page) assistant keeps its 240px list minimum.
    expect(assistant).toContain("min-h-[240px]");
  });

  it("account menu dropdown is capped and scrollable (audit guard)", () => {
    const shell = readSource("src/components/AppShell.tsx");
    expect(shell).toContain("max-h-[calc(100dvh-4.5rem)]");
    expect(shell).toContain("overflow-y-auto rounded-2xl border border-[var(--line)] bg-[var(--surface-solid)]");
  });

  it("admin mobile drawer nav scrolls internally (audit guard)", () => {
    const shell = readSource("src/app/admin/admin-shell.tsx");
    // Mint rebuild added the .admin-nav-scroll hook class; the scroll
    // behaviour itself (min-h-0 flex-1 overflow-y-auto) is unchanged.
    expect(shell).toContain('className="admin-nav-scroll min-h-0 flex-1 overflow-y-auto px-3 py-4"');
  });

  it("word detail sheet scrolls its content area internally (audit guard)", () => {
    const sheet = readSource("src/components/WordDetailSheet.tsx");
    expect(sheet).toContain("h-[100dvh] flex-col");
    expect(sheet).toContain("min-h-0 flex-1 touch-pan-y select-none overflow-y-auto");
  });
});
