/* ---------------------------------------------------------------- NOVI */

import {
  pgTable,
  text,
  integer,
  boolean,
  jsonb,
  uuid,
  uniqueIndex,
} from "drizzle-orm/pg-core";
import { id, created, updated } from "./helpers";
import { users } from "./auth";

export const assistantLevels = pgTable("assistant_levels", {
  level: integer("level").primaryKey(),
  name: text("name").notNull(),
  requiredXp: integer("required_xp").notNull(),
  upgradeCostNova: integer("upgrade_cost_nova").notNull().default(0),
  ability: text("ability").notNull().default(""),
  aura: text("aura").notNull().default("#1cb0f6"),
});

export const assistantProfiles = pgTable("assistant_profiles", {
  userId: uuid("user_id").primaryKey().references(() => users.userId, { onDelete: "cascade" }),
  name: text("name").notNull().default("Novi"),
  level: integer("level").notNull().default(1),
  xp: integer("xp").notNull().default(0),
  skin: text("skin").notNull().default("core-classic"),
  core: text("core").notNull().default("none"),
  effect: text("effect").notNull().default("none"),
  float: text("float").notNull().default("none"),
  voice: text("voice").notNull().default("default"),
  title: text("title").notNull().default(""),
  badge: text("badge").notNull().default(""),
  frame: text("frame").notNull().default("frame-default"),
  updatedAt: updated(),
});

export const assistantItems = pgTable(
  "assistant_items",
  {
    id: id(),
    code: text("code").notNull(),
    name: text("name").notNull(),
    category: text("category").notNull(), // skin | core | effect | float | voice | title | badge | pass
    priceNova: integer("price_nova").notNull().default(100),
    description: text("description").notNull().default(""),
    payload: jsonb("payload").$type<Record<string, unknown>>().notNull().default({}),
    requiredLevel: integer("required_level").notNull().default(1),
    proOnly: boolean("pro_only").notNull().default(false),
    enabled: boolean("enabled").notNull().default(true),
  },
  (t) => [uniqueIndex("assistant_items_code_uq").on(t.code)],
);

export const assistantInventory = pgTable(
  "assistant_inventory",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    itemId: uuid("item_id").notNull().references(() => assistantItems.id, { onDelete: "cascade" }),
    equipped: boolean("equipped").notNull().default(false),
    acquiredAt: created(),
  },
  (t) => [uniqueIndex("assistant_inv_uq").on(t.userId, t.itemId)],
);

export const assistantTransactions = pgTable("assistant_transactions", {
  id: id(),
  userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
  itemId: uuid("item_id").references(() => assistantItems.id, { onDelete: "set null" }),
  kind: text("kind").notNull(),
  costNova: integer("cost_nova").notNull().default(0),
  createdAt: created(),
});
