import { afterEach, describe, it } from "node:test";
import assert from "node:assert/strict";
import {
  areStaffLoginShortcutsEnabled,
  staffLoginShortcutToken,
  STAFF_LOGIN_SHORTCUTS,
} from "@/lib/admin/login-shortcuts";

const savedUrl = process.env.NEXT_PUBLIC_SUPABASE_URL;
const savedKey = process.env.SUPABASE_SERVICE_ROLE_KEY;
const savedEnv = process.env.BARBERQ_ENV;

afterEach(() => {
  if (savedUrl === undefined) delete process.env.NEXT_PUBLIC_SUPABASE_URL;
  else process.env.NEXT_PUBLIC_SUPABASE_URL = savedUrl;
  if (savedKey === undefined) delete process.env.SUPABASE_SERVICE_ROLE_KEY;
  else process.env.SUPABASE_SERVICE_ROLE_KEY = savedKey;
  if (savedEnv === undefined) delete process.env.BARBERQ_ENV;
  else process.env.BARBERQ_ENV = savedEnv;
});

const env = process.env as Record<string, string | undefined>;

describe("staff login shortcuts", () => {
  it("enabled only in prototype mode (no Supabase)", () => {
    delete process.env.NEXT_PUBLIC_SUPABASE_URL;
    delete process.env.SUPABASE_SERVICE_ROLE_KEY;
    delete process.env.BARBERQ_ENV;
    assert.equal(areStaffLoginShortcutsEnabled(), true);
    assert.equal(staffLoginShortcutToken("saeb"), STAFF_LOGIN_SHORTCUTS.saeb);
  });

  it("disabled when Supabase env is set (non-prototype)", () => {
    process.env.NEXT_PUBLIC_SUPABASE_URL = "https://placeholder.supabase.co";
    process.env.SUPABASE_SERVICE_ROLE_KEY = "placeholder-service-role-key";
    delete process.env.BARBERQ_ENV;
    assert.equal(areStaffLoginShortcutsEnabled(), false);
    assert.equal(staffLoginShortcutToken("saeb"), null);
    assert.equal(staffLoginShortcutToken("tide"), null);
    assert.equal(staffLoginShortcutToken("nat"), null);
  });

  it("disabled when NODE_ENV is production with required env", () => {
    const prevNode = env.NODE_ENV;
    env.NODE_ENV = "production";
    process.env.NEXT_PUBLIC_SUPABASE_URL = "https://placeholder.supabase.co";
    process.env.SUPABASE_SERVICE_ROLE_KEY = "placeholder-service-role-key";
    process.env.NEXT_PUBLIC_LIFF_ID = "0000000000-placeholder";
    process.env.NEXT_PUBLIC_APP_URL = "https://example.com";
    process.env.SUPERADMIN_TOKEN = "ci-placeholder-superadmin-token";
    try {
      assert.equal(areStaffLoginShortcutsEnabled(), false);
      assert.equal(staffLoginShortcutToken("saeb"), null);
    } finally {
      if (prevNode === undefined) delete env.NODE_ENV;
      else env.NODE_ENV = prevNode;
    }
  });
});
