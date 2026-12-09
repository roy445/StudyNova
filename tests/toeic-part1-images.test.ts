import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import {
  DEFAULT_TOEIC_PART1_IMAGES,
  getToeicPart1Image,
  resolveToeicPart1Image,
  sortOrderWithinPart,
  TOEIC_PART1_SCENE_ALT,
  TOEIC_PART1_SORT_ORDER_BY_TITLE,
} from "@/lib/toeic-part1-images";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

/**
 * TOEIC Part 1 photos — single source of truth is
 * src/lib/toeic-part1-images.ts (reconciled 2026-12-09: the zone worker's
 * hardcoded map and the admin worker's settings-backed resolver were two
 * modules; the hardcoded one was deleted and its alt texts, title map,
 * sortOrderWithinPart and getToeicPart1Image moved here).
 *
 * The student UI (ToeicPart1Photo) fetches GET /listening/part1-images
 * for admin overrides and falls back to these defaults while loading or
 * on error, so an admin path edit now actually reaches the student UI.
 */
describe("TOEIC Part 1 photo map (sort_order → file)", () => {
  it("maps all 6 sort_orders to the files Wei uploads", () => {
    expect(DEFAULT_TOEIC_PART1_IMAGES).toEqual({
      1: "/toeic-p1-office.webp",
      2: "/toeic-p1-airport.webp",
      3: "/toeic-p1-warehouse.webp",
      4: "/toeic-p1-cafe.webp",
      5: "/toeic-p1-meeting.webp",
      6: "/toeic-p1-hotel.webp",
    });
  });

  it("gives every photo a plain scene alt text for accessibility", () => {
    expect(TOEIC_PART1_SCENE_ALT).toEqual({
      1: "辦公室裡，兩位同事站在白板前討論圖表",
      2: "機場大廳裡，旅客拉著行李箱走路",
      3: "倉庫裡，工人站在貨架前盤點貨物",
      4: "咖啡廳裡，客人坐在桌子旁，女子靠窗用筆記型電腦工作",
      5: "會議室裡，男士站在投影螢幕前向聽眾簡報",
      6: "飯店大廳櫃檯前，接待員把房卡遞給剛抵達的旅客",
    });
    for (const [order, alt] of Object.entries(TOEIC_PART1_SCENE_ALT)) {
      expect(alt.length, `sort_order ${order}`).toBeGreaterThan(4);
      expect(alt).not.toMatch(/toeic-p1|webp|照片\d/);
    }
  });

  it("returns the photo only for TOEIC Part 1 sets", () => {
    for (let order = 1; order <= 6; order++) {
      expect(getToeicPart1Image({ zone: "toeic", part: "1", sortOrder: order })).toEqual({
        src: DEFAULT_TOEIC_PART1_IMAGES[order],
        alt: TOEIC_PART1_SCENE_ALT[order],
      });
    }
    // Other zones / parts never get a photo.
    expect(getToeicPart1Image({ zone: "ielts", part: "1", sortOrder: 1 })).toBeNull();
    for (const part of ["2", "3", "4"]) {
      expect(getToeicPart1Image({ zone: "toeic", part, sortOrder: 1 })).toBeNull();
    }
    // Unknown sort_order / title → nothing (never a broken image).
    expect(getToeicPart1Image({ zone: "toeic", part: "1", sortOrder: 7 })).toBeNull();
    expect(getToeicPart1Image({ zone: "toeic", part: "1", sortOrder: null })).toBeNull();
    expect(getToeicPart1Image({ zone: "toeic", part: "1", title: "不存在的標題" })).toBeNull();
  });

  it("falls back to the verified SQL title → sort_order map", () => {
    // Titles verified against drizzle/0149_toeic_listening_sets.sql.
    expect(TOEIC_PART1_SORT_ORDER_BY_TITLE).toEqual({
      "辦公室白板討論": 1,
      "機場大廳": 2,
      "倉庫盤點": 3,
      "咖啡廳裡的工作": 4,
      "會議簡報": 5,
      "飯店櫃檯": 6,
    });
    for (const [title, order] of Object.entries(TOEIC_PART1_SORT_ORDER_BY_TITLE)) {
      expect(getToeicPart1Image({ zone: "toeic", part: "1", title })).toEqual({
        src: DEFAULT_TOEIC_PART1_IMAGES[order],
        alt: TOEIC_PART1_SCENE_ALT[order],
      });
    }
    const sql = read("drizzle/0149_toeic_listening_sets.sql");
    for (const title of Object.keys(TOEIC_PART1_SORT_ORDER_BY_TITLE)) {
      expect(sql).toContain(`'${title}'`);
    }
  });

  it("an admin override wins; a blank override falls back to the default", () => {
    const overrides = { "2": "/custom-airport.webp" };
    expect(getToeicPart1Image({ zone: "toeic", part: "1", sortOrder: 2 }, overrides)).toEqual({
      src: "/custom-airport.webp",
      alt: TOEIC_PART1_SCENE_ALT[2],
    });
    // Other sets are unaffected by a partial override map.
    expect(getToeicPart1Image({ zone: "toeic", part: "1", sortOrder: 1 }, overrides)?.src).toBe(
      "/toeic-p1-office.webp",
    );
    expect(resolveToeicPart1Image(2, { "2": "   " })).toBe("/toeic-p1-airport.webp");
    // No overrides at all (fetch loading / failed) → defaults, photo still shows.
    expect(getToeicPart1Image({ zone: "toeic", part: "1", sortOrder: 3 }, undefined)?.src).toBe(
      "/toeic-p1-warehouse.webp",
    );
    expect(getToeicPart1Image({ zone: "toeic", part: "1", sortOrder: 3 }, null)?.src).toBe(
      "/toeic-p1-warehouse.webp",
    );
  });

  it("resolves sort_order from a set's position within its part", () => {
    const sets = [
      { id: "p1-a", part: "1" },
      { id: "p2-a", part: "2" },
      { id: "p1-b", part: "1" },
      { id: "p1-c", part: "1" },
    ];
    expect(sortOrderWithinPart(sets, "p1-a", "1")).toBe(1);
    expect(sortOrderWithinPart(sets, "p1-b", "1")).toBe(2);
    expect(sortOrderWithinPart(sets, "p1-c", "1")).toBe(3);
    expect(sortOrderWithinPart(sets, "p2-a", "2")).toBe(1);
    expect(sortOrderWithinPart(sets, "missing", "1")).toBeNull();
  });
});

describe("ToeicPart1Photo hides silently when the file is missing", () => {
  it("renders nothing on image error and never shows a broken-image UI", () => {
    const component = read("src/components/ToeicPart1Photo.tsx");
    expect(component).toContain("onError");
    expect(component).toContain("return null");
    // No error text, no placeholder box, no fallback message anywhere
    // in the rendered output (comments excluded — the doc comment itself
    // describes the silent-failure rule in words).
    const code = component.replace(/\/\*[\s\S]*?\*\//g, "").replace(/\/\/.*$/gm, "");
    expect(code).not.toMatch(/破圖|載入失敗|圖片不存在|無法顯示/);
    expect(component).toContain("getToeicPart1Image");
  });

  it("reads admin overrides from GET /listening/part1-images via useApi", () => {
    const component = read("src/components/ToeicPart1Photo.tsx");
    expect(component).toContain('"/listening/part1-images"');
    expect(component).toContain("useApi");
    // Resolves through the single module, not a second hardcoded map.
    expect(component).toContain("@/lib/toeic-part1-images");
  });

  it("is wired above the player in the formal test area of both zone pages", () => {
    for (const page of ["src/app/(zones)/ielts/page.tsx", "src/app/(zones)/toeic/page.tsx"]) {
      const src = read(page);
      const photoAt = src.indexOf("<ToeicPart1Photo");
      const playerAt = src.indexOf("<ListeningPlayer");
      expect(photoAt).toBeGreaterThan(0);
      expect(playerAt).toBeGreaterThan(photoAt);
    }
  });
});
