import { describe, it } from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";

const migration = readFileSync(
  resolve(import.meta.dirname, "../../../supabase/migrations/0053_anon_rls_hardening.sql"),
  "utf8",
);
const verifySql = readFileSync(
  resolve(import.meta.dirname, "../../../supabase/scripts/verify_0053_anon_rls.sql"),
  "utf8",
);

describe("0053 anon RLS hardening migration", () => {
  it("soft-revokes demo staff login tokens without delete", () => {
    assert.match(migration, /saeb_admin_xyz123/);
    assert.match(migration, /update staff/i);
    assert.match(migration, /active = false/);
    assert.match(migration, /revoked_.*\|\| id/i);
    assert.doesNotMatch(migration, /delete from staff/i);
  });

  it("enables RLS on shops and line_oa_install_requests", () => {
    assert.match(migration, /alter table shops enable row level security/i);
    assert.match(
      migration,
      /alter table line_oa_install_requests enable row level security/i,
    );
  });

  it("revokes anon table access on shops and install requests", () => {
    assert.match(migration, /revoke all on table shops from anon, authenticated/i);
    assert.match(
      migration,
      /revoke all on table line_oa_install_requests from anon, authenticated/i,
    );
  });

  it("does not grant barbers.line_id or line_display_name to anon", () => {
    const grant = migration.match(
      /grant select \(([\s\S]*?)\) on table barbers to anon, authenticated;/i,
    );
    assert.ok(grant, "missing barbers column grant");
    const cols = grant![1].toLowerCase();
    assert.equal(cols.includes("line_id"), false);
    assert.equal(cols.includes("line_display_name"), false);
    assert.equal(cols.includes("name"), true);
    assert.equal(cols.includes("shop_id"), true);
  });

  it("ships a SQL verifier for test databases", () => {
    assert.match(verifySql, /line_id/);
    assert.match(verifySql, /invite/);
    assert.match(verifySql, /OK: 0053/);
  });
});
