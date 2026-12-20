-- 0053 precheck (Tommy runs on QA first, then production — not the agent).
-- All queries below are READ-ONLY. Then apply supabase/migrations/0053_anon_rls_hardening.sql.
-- After applying, run supabase/scripts/verify_0053_anon_rls.sql (expects "OK: 0053 ...").

-- 1) Demo staff tokens that are public in the repo (0008_seed_staff).
--    active_rows > 0 means anyone who read the repo could log in with them → apply 0053 ASAP.
select
  count(*) filter (where active) as active_rows,
  count(*) as total_rows
from staff
where token in ('saeb_admin_xyz123', 'tide_admin_abc456', 'nat_admin_def789');

-- 2) RLS state of tables 0053 touches (expect shops / line_oa_install_requests = false before 0053).
select relname, relrowsecurity
from pg_class
where relname in ('shops', 'line_oa_install_requests', 'barbers')
order by relname;

-- 3) What anon / authenticated can read today.
select table_name, grantee, privilege_type
from information_schema.role_table_grants
where table_schema = 'public'
  and table_name in ('shops', 'line_oa_install_requests', 'barbers')
  and grantee in ('anon', 'authenticated')
order by table_name, grantee, privilege_type;

-- 4) 0053 grants these barbers columns to anon/authenticated. Every name must exist
--    (expect 11 rows) or the migration will fail.
select column_name
from information_schema.columns
where table_schema = 'public'
  and table_name = 'barbers'
  and column_name in (
    'id', 'name', 'slot_duration_minutes', 'off_days', 'created_at', 'shop_id',
    'role', 'is_bookable', 'is_active', 'profile_image_url', 'show_profile_in_booking'
  )
order by column_name;
