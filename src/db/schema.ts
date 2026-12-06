// Schema tables live in ./schema/*, split by domain. This file stays as a
// thin barrel so every existing `from "@/db/schema"` import keeps working.
export * from "./schema/index";
