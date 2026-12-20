-- Run on a test Supabase DB after applying migrations (never on production with real data).
-- Expect: all asserts pass (raise exception on failure).

do $$
declare
  v_shops_rls boolean;
  v_line_rls boolean;
  v_seed_staff int;
  v_has_line_id_grant boolean;
  v_has_invite_grant boolean;
begin
  select relrowsecurity into v_shops_rls
  from pg_class where relname = 'shops';
  if coalesce(v_shops_rls, false) is not true then
    raise exception 'FAIL: shops RLS not enabled';
  end if;

  select relrowsecurity into v_line_rls
  from pg_class where relname = 'line_oa_install_requests';
  if coalesce(v_line_rls, false) is not true then
    raise exception 'FAIL: line_oa_install_requests RLS not enabled';
  end if;

  select count(*) into v_seed_staff
  from staff
  where token in ('saeb_admin_xyz123', 'tide_admin_abc456', 'nat_admin_def789')
     or (active = true and token like 'revoked_%');
  if v_seed_staff <> 0 then
    raise exception 'FAIL: usable demo staff tokens still present (%)', v_seed_staff;
  end if;

  select exists (
    select 1
    from information_schema.column_privileges
    where table_schema = 'public'
      and table_name = 'barbers'
      and grantee in ('anon', 'authenticated')
      and column_name in ('line_id', 'line_display_name')
      and privilege_type = 'SELECT'
  ) into v_has_line_id_grant;
  if v_has_line_id_grant then
    raise exception 'FAIL: anon/authenticated can still SELECT barbers.line_id or line_display_name';
  end if;

  select exists (
    select 1
    from information_schema.role_table_grants
    where table_schema = 'public'
      and table_name = 'shops'
      and grantee in ('anon', 'authenticated')
      and privilege_type in ('SELECT', 'INSERT', 'UPDATE', 'DELETE')
  ) into v_has_invite_grant;
  if v_has_invite_grant then
    raise exception 'FAIL: anon/authenticated still have table grants on shops';
  end if;

  raise notice 'OK: 0053 anon RLS hardening verified';
end $$;
