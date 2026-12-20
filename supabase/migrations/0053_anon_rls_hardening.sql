-- Harden anon/authenticated access: no cross-shop secrets via public key.
-- App APIs use service_role (bypasses RLS). This migration is for direct
-- PostgREST / anon key clients.

-- 1) Disable known demo staff login tokens if present (from 0008_seed_staff).
-- Soft-revoke only — keep rows; do not DELETE (RULES.md: no destructive DB without backup).
update staff
set
  active = false,
  token = 'revoked_' || id::text
where token in (
  'saeb_admin_xyz123',
  'tide_admin_abc456',
  'nat_admin_def789'
);

-- 2) shops: enable RLS, no policies for anon/authenticated → deny by default.
alter table shops enable row level security;
revoke all on table shops from anon, authenticated;

-- 3) line_oa_install_requests: enable RLS (contains contact_phone).
alter table line_oa_install_requests enable row level security;
revoke all on table line_oa_install_requests from anon, authenticated;

-- 4) barbers: keep public row select for booking UI, but hide LINE identity columns.
revoke all on table barbers from anon, authenticated;
grant select (
  id,
  name,
  slot_duration_minutes,
  off_days,
  created_at,
  shop_id,
  role,
  is_bookable,
  is_active,
  profile_image_url,
  show_profile_in_booking
) on table barbers to anon, authenticated;
-- existing policy barbers_select_public (using true) still applies to granted columns only.
-- line_id / line_display_name are not granted → anon cannot read them.
