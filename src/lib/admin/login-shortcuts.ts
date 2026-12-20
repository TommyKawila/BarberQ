import { isPrototypeMode } from "@/lib/data";
import { STAFF_SEED } from "@/lib/data/staff-seed";

/** Memory/prototype login shortcuts only — never enabled against Supabase. */
export const STAFF_LOGIN_SHORTCUTS: Record<string, string> = {
  saeb: STAFF_SEED[0].token,
  tide: STAFF_SEED[1].token,
  nat: STAFF_SEED[2].token,
};

export const STAFF_LOGIN_SHORTCUT_SLUGS = Object.keys(STAFF_LOGIN_SHORTCUTS);

export function areStaffLoginShortcutsEnabled(): boolean {
  return isPrototypeMode();
}

export function isStaffLoginShortcut(slug: string): boolean {
  return slug in STAFF_LOGIN_SHORTCUTS;
}

export function staffLoginShortcutToken(slug: string): string | null {
  if (!areStaffLoginShortcutsEnabled()) return null;
  return STAFF_LOGIN_SHORTCUTS[slug] ?? null;
}
