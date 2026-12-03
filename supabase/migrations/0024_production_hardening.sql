-- Migration 0024: Production Hardening, RLS Security Enhancement, and Cleanup
-- ============================================================================
-- 1. Drop destructive demo/maintenance procedure permanently
-- 2. Add is_active_user() helper and harden SELECT RLS policies (InitPlan-optimized)
-- 3. Re-anchor SET search_path = public on fn_limit_teacher_classes
-- 4. Guard complete_password_change() with is_active = true
-- 5. Restrict avatars storage bucket (size <= 2MB, allowed image MIME types)
-- 6. Revoke direct execute on trigger functions from authenticated
-- ============================================================================

-- 1. Drop reset_school_operational_data permanently
drop function if exists public.reset_school_operational_data();

-- 2. Add is_active_user helper function
create or replace function public.is_active_user()
returns boolean
language sql
security definer
stable
set search_path = public
as $$
  select coalesce(
    (select is_active from public.profiles where id = auth.uid()),
    false
  );
$$;

revoke all on function public.is_active_user() from public, anon;
grant execute on function public.is_active_user() to authenticated;

-- Harden profiles, classes, and class_teachers SELECT policies
drop policy if exists "Profiles are viewable by authenticated users" on public.profiles;
create policy "Profiles are viewable by authenticated users"
  on public.profiles for select
  to authenticated
  using (id = auth.uid() or (select public.is_active_user()));

drop policy if exists "Classes viewable by authenticated users" on public.classes;
create policy "Classes viewable by authenticated users"
  on public.classes for select
  to authenticated
  using ((select public.is_active_user()));

drop policy if exists "Class teachers viewable by authenticated users" on public.class_teachers;
create policy "Class teachers viewable by authenticated users"
  on public.class_teachers for select
  to authenticated
  using ((select public.is_active_user()));

-- 3. Re-anchor search_path on fn_limit_teacher_classes trigger function
create or replace function public.fn_limit_teacher_classes()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  if (select count(*) from public.class_teachers
      where teacher_id = NEW.teacher_id
        and class_id != NEW.class_id) >= 2 then
    raise exception 'لا يمكن للمعلم أن يتولى أكثر من طبقتين في نفس الوقت';
  end if;
  return NEW;
end;
$$;

revoke all on function public.fn_limit_teacher_classes() from public, anon, authenticated;

-- 4. Guard complete_password_change with is_active = true
create or replace function public.complete_password_change()
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_profile public.profiles;
begin
  if auth.uid() is null then
    raise exception 'غير مصرح: يلزم تسجيل الدخول';
  end if;

  -- Enable local bypass flag within the current transaction only
  perform set_config('app.completing_password_change', 'true', true);

  update public.profiles
  set must_change_password = false
  where id = auth.uid() and is_active = true
  returning * into v_profile;

  perform set_config('app.completing_password_change', 'false', true);

  if not found then
    raise exception 'غير مصرح: الحساب غير مفعل أو غير موجود';
  end if;

  -- Also update auth.users raw_app_meta_data so it stays in sync
  update auth.users
  set raw_app_meta_data = coalesce(raw_app_meta_data, '{}'::jsonb) || jsonb_build_object('must_change_password', false)
  where id = auth.uid();

  return to_jsonb(v_profile);
end;
$$;

revoke all on function public.complete_password_change() from public, anon;
grant execute on function public.complete_password_change() to authenticated;

-- 5. Restrict avatars storage bucket
update storage.buckets
set file_size_limit = 2097152, -- 2 MB
    allowed_mime_types = array['image/jpeg', 'image/png', 'image/webp']
where id = 'avatars';

-- 6. Revoke direct execute on trigger functions from authenticated role
revoke all on function public.fn_on_class_status_change() from public, anon, authenticated;
revoke all on function public.fn_on_teacher_status_change() from public, anon, authenticated;
revoke all on function public.sync_holiday_date() from public, anon, authenticated;
