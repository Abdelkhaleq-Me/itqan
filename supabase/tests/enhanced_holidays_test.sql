-- supabase/tests/enhanced_holidays_test.sql
-- Security and functional tests for Migration 0023:
-- 1. Multi-day holidays (e.g., Eid al-Fitr 3-5 days)
-- 2. Annual recurring holidays (e.g., 1 November, 5 July)
-- 3. is_school_day function behavior across single, multi-day, and annual holidays
-- 4. RLS enforcement (Admin allowed, Teacher read-only)

begin;

-- ============================================================================
-- 0. Test Setup: Mock Users & School Settings
-- ============================================================================
do $$
declare
  v_admin_id uuid := '00000000-0000-0000-0000-000000000001';
  v_teacher_id uuid := '00000000-0000-0000-0000-000000000002';
begin
  insert into auth.users (id, email)
  values
    (v_admin_id, 'admin@school.local'),
    (v_teacher_id, 'teacher@school.local')
  on conflict (id) do nothing;

  insert into profiles (id, full_name, username, role)
  values
    (v_admin_id, 'المدير العام', 'admin', 'admin'),
    (v_teacher_id, 'الأستاذ أحمد', 'teacher', 'teacher')
  on conflict (id) do update set role = excluded.role;

  -- Ensure standard school days (Sat to Wed = {6,0,1,2,3})
  update public.school_settings
  set school_days = '{6,0,1,2,3}'
  where id = 1;
end $$;

-- ============================================================================
-- Test 1: Admin can insert a multi-day holiday and it excludes all dates
-- ============================================================================
set local "request.jwt.claims" = '{"sub": "00000000-0000-0000-0000-000000000001", "role": "authenticated"}';

do $$
declare
  v_holiday_id uuid := gen_random_uuid();
begin
  -- Eid al-Fitr: 5 consecutive days (Sunday 2026-03-22 to Thursday 2026-03-26)
  insert into public.holidays (id, label, start_date, end_date, is_annual)
  values (v_holiday_id, 'عيد الفطر المبارك', '2026-03-22', '2026-03-26', false);

  -- Sunday 2026-03-22 is normally a school day, but is now a holiday
  assert not public.is_school_day('2026-03-22'::date), '2026-03-22 should not be a school day (holiday start)';
  assert not public.is_school_day('2026-03-23'::date), '2026-03-23 should not be a school day (holiday middle)';
  assert not public.is_school_day('2026-03-25'::date), '2026-03-25 should not be a school day (holiday middle)';

  -- Saturday 2026-03-28 is a school day and after holiday end
  assert public.is_school_day('2026-03-28'::date), '2026-03-28 should be a school day after holiday ended';
end $$;

-- ============================================================================
-- Test 2: Admin can insert an annual recurring holiday (e.g. 1 November)
-- ============================================================================
do $$
declare
  v_rev_id uuid := gen_random_uuid();
  v_indep_id uuid := gen_random_uuid();
begin
  -- Revolution Day (1 November)
  insert into public.holidays (id, label, start_date, end_date, is_annual)
  values (v_rev_id, 'ذكرى اندلاع الثورة', '2026-11-01', '2026-11-01', true);

  -- 2026-11-01 is Sunday (school day normally, but holiday)
  assert not public.is_school_day('2026-11-01'::date), '2026-11-01 must be recognized as holiday';

  -- 2027-11-01 is Monday (school day normally, but recurring annual holiday)
  assert not public.is_school_day('2027-11-01'::date), '2027-11-01 must be recognized as annual holiday';

  -- 2028-11-01 is Wednesday (school day normally, but recurring annual holiday)
  assert not public.is_school_day('2028-11-01'::date), '2028-11-01 must be recognized as annual holiday';

  -- Independence Day (5 July)
  insert into public.holidays (id, label, start_date, end_date, is_annual)
  values (v_indep_id, 'عيد الاستقلال والشباب', '2026-07-05', '2026-07-05', true);

  -- 2026-07-05 is Sunday
  assert not public.is_school_day('2026-07-05'::date), '2026-07-05 must be recognized as annual holiday';
  -- 2027-07-05 is Monday
  assert not public.is_school_day('2027-07-05'::date), '2027-07-05 must be recognized as annual holiday';
end $$;

-- ============================================================================
-- Test 3: Constraint check - end_date must be >= start_date
-- ============================================================================
do $$
begin
  begin
    insert into public.holidays (label, start_date, end_date)
    values ('عطلة غير صالحة', '2026-05-10', '2026-05-08');
    raise exception 'Expected constraint violation not thrown';
  exception when check_violation then
    -- expected
    null;
  end;
end $$;

-- ============================================================================
-- Test 4: RLS Enforcement - Teacher can view but cannot insert or delete
-- ============================================================================
set local "request.jwt.claims" = '{"sub": "00000000-0000-0000-0000-000000000002", "role": "authenticated"}';

do $$
declare
  v_count int;
begin
  -- Teacher can read
  select count(*) into v_count from public.holidays;
  assert v_count >= 2, 'Teacher should be able to view holidays';

  -- Teacher cannot insert
  begin
    insert into public.holidays (label, start_date, end_date)
    values ('عطلة غير مسموحة', '2026-06-01', '2026-06-01');
    raise exception 'Teacher should not be allowed to insert holidays';
  exception when insufficient_privilege then
    null;
  end;
end $$;

rollback;
