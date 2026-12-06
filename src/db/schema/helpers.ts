import { customType, timestamp, uuid } from "drizzle-orm/pg-core";

export const bytea = customType<{ data: Buffer; driverData: Buffer }>({
  dataType() {
    return "bytea";
  },
});

export const id = () => uuid("id").primaryKey().defaultRandom();
export const created = () => timestamp("created_at", { withTimezone: true }).notNull().defaultNow();
export const updated = () => timestamp("updated_at", { withTimezone: true }).notNull().defaultNow();
