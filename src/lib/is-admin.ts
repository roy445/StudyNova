/**
 * Shared admin-role check, usable from both server and client code.
 *
 * Single source of truth for the role list: src/server/auth.ts re-exports
 * this as `isAdminRole`. The owner account (`roy`) has role "owner", so
 * admin-only gates built on this let Wei through while blocking students,
 * testers and logged-out visitors.
 */
export function isAdminRole(role: string | null | undefined): boolean {
  return role === "admin" || role === "owner" || role === "ADMIN" || role === "SUPER_ADMIN";
}
