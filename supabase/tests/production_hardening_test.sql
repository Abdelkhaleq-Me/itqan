-- supabase/tests/production_hardening_test.sql
-- Security and verification tests for Migration 0024:
-- 1. Verify reset_school_operational_data() function is completely dropped
-- 2. Test is_active_user() logic
-- 3. Test RLS on profiles: deactivated user can only read own profile, active user can read all
-- 4. Test RLS on classes & class_teachers: deactivated user cannot read any classes
-- 5. Test complete_password_change() guard: fails for deactivated user
-- 6. Test storage.buckets constraints on avatars

begin;

-- ============================================================================
-- 0. Test Setup: Mock Users (Admin, Active Teacher, Inactive Teacher)
-- ============================================================================
do $$
declare
  v_admin_id uuid := '00000000-0000-0000-0000-000000000001';
  v_active_teacher_id uuid := '00000000-0000-0000-0000-000000000002';
  v_inactive_teacher_id uuid := '00000000-0000-0000-0000-000000000003';
  v_class_id uuid := '10000000-0000-0000-0000-000000000001';
begin
  insert into auth.users (id, email)
  values
    (v_admin_id, 'admin@school.local'),
    (v_active_teacher_id, 'active_teacher@school.local'),
    (v_inactive_teacher_id, 'inactive_teacher@school.local')
  on conflict (id) do nothing;

  insert into public.profiles (id, full_name, username, role, is_active)
  values
    (v_admin_id, 'المدير العام', 'admin_test', 'admin', true),
    (v_active_teacher_id, 'المعلم النشط', 'teacher_active', 'teacher', true),
    (v_inactive_teacher_id, 'المعلم المعطل', 'teacher_inactive', 'teacher', false)
  on conflict (id) do update set
    is_active = excluded.is_active,
    role = excluded.role;

  insert into public.classes (id, name, is_active)
  values (v_class_id, 'حلقة الفجر النموذجية', true)
  on conflict (id) do nothing;

  insert into public.class_teachers (class_id, teacher_id)
  values (v_class_id, v_active_teacher_id)
  on conflict (class_id, teacher_id) do nothing;
end $$;

-- ============================================================================
-- Test 1: Verify reset_school_operational_data() function is completely dropped
-- ============================================================================
do $$
begin
  if exists (
    select 1 from pg_proc
    where proname = 'reset_school_operational_data'
      and pronamespace = 'public'::regnamespace
  ) then
    raise exception 'Test 1 Failed: reset_school_operational_data() should be dropped!';
  end if;
end $$;

-- ============================================================================
-- Test 2: Inactive user can view own profile row, but cannot view other profiles
-- ============================================================================
set local "request.jwt.claims" = '{"sub": "00000000-0000-0000-0000-000000000003", "role": "authenticated"}';

do $$
declare
  v_own_profile_count int;
  v_total_profiles_visible int;
begin
  -- Should see own profile
  select count(*) into v_own_profile_count
  from public.profiles
  where id = '00000000-0000-0000-0000-000000000003';

  if v_own_profile_count != 1 then
    raise exception 'Test 2a Failed: Inactive user should be able to view their own profile row!';
  end if;

  -- Should NOT see other profiles (only 1 profile row total)
  select count(*) into v_total_profiles_visible
  from public.profiles;

  if v_total_profiles_visible != 1 then
    raise exception 'Test 2b Failed: Inactive user saw % profiles instead of 1 (their own only)!', v_total_profiles_visible;
  end if;
end $$;

-- ============================================================================
-- Test 3: Inactive user cannot view classes or class_teachers
-- ============================================================================
do $$
declare
  v_classes_visible int;
  v_teachers_visible int;
begin
  select count(*) into v_classes_visible from public.classes;
  if v_classes_visible != 0 then
    raise exception 'Test 3a Failed: Inactive user saw % classes (should be 0)!', v_classes_visible;
  end if;

  select count(*) into v_teachers_visible from public.class_teachers;
  if v_teachers_visible != 0 then
    raise exception 'Test 3b Failed: Inactive user saw % class_teachers (should be 0)!', v_teachers_visible;
  end if;
end $$;

-- ============================================================================
-- Test 4: Inactive user cannot call complete_password_change()
-- ============================================================================
do $$
declare
  v_failed boolean := false;
begin
  begin
    perform public.complete_password_change();
  exception when others then
    v_failed := true;
  end;

  if not v_failed then
    raise exception 'Test 4 Failed: Inactive user should NOT be able to complete password change!';
  end if;
end $$;

-- ============================================================================
-- Test 5: Active user can view profiles and classes normally
-- ============================================================================
set local "request.jwt.claims" = '{"sub": "00000000-0000-0000-0000-000000000002", "role": "authenticated"}';

do $$
declare
  v_profiles_count int;
  v_classes_count int;
begin
  select count(*) into v_profiles_count from public.profiles;
  if v_profiles_count < 3 then
    raise exception 'Test 5a Failed: Active user should see all profiles, saw %', v_profiles_count;
  end if;

  select count(*) into v_classes_count from public.classes;
  if v_classes_count < 1 then
    raise exception 'Test 5b Failed: Active user should see classes, saw %', v_classes_count;
  end if;
end $$;

-- ============================================================================
-- Test 6: Verify avatars bucket constraints
-- ============================================================================
do $$
declare
  v_size_limit bigint;
  v_mime_types text[];
begin
  select file_size_limit, allowed_mime_types
  into v_size_limit, v_mime_types
  from storage.buckets
  where id = 'avatars';

  if v_size_limit != 2097152 then
    raise exception 'Test 6a Failed: avatars file_size_limit should be 2097152, got %', v_size_limit;
  end if;

  if not ('image/webp' = any(v_mime_types) and 'image/jpeg' = any(v_mime_types)) then
    raise exception 'Test 6b Failed: avatars allowed_mime_types is incomplete: %', v_mime_types;
  end if;
end $$;

rollback;
