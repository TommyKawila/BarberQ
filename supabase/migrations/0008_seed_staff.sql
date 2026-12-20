-- Local/demo staff rows for early single DB setups.
-- Tokens here are NOT login shortcuts. Shortcuts live only in memory
-- prototype mode (src/lib/data/staff-seed.ts) and are disabled when
-- Supabase is configured. Migration 0053 soft-revokes any legacy shortcut tokens.
insert into staff (id, name, role, token, barber_id, active) values
  (
    'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
    'Saeb',
    'super_admin',
    'seed_staff_disabled_saeb_do_not_use',
    '11111111-1111-4111-8111-111111111111',
    false
  ),
  (
    'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb',
    'Tide',
    'barber',
    'seed_staff_disabled_tide_do_not_use',
    '22222222-2222-4222-8222-222222222222',
    false
  ),
  (
    'cccccccc-cccc-4ccc-8ccc-cccccccccccc',
    'Nat',
    'barber',
    'seed_staff_disabled_nat_do_not_use',
    '33333333-3333-4333-8333-333333333333',
    false
  )
on conflict (id) do nothing;
