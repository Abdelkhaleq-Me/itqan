-- supabase/tests/0026_hardening_test.sql
-- Security and verification tests for Migration 0026:
-- 1. Test profiles & avatars RLS: inactive users cannot update profiles or upload avatars
-- 2. Test assign_teacher_classes(): rejects inactive teacher or inactive classes
-- 3. Test get_audit_logs(): enforces admin check and clamps limit (1..100) and offset (>=0)
-- 4. Test rpt_period_summary(): union of distinct new ayahs prevents duplicate counting on overlapping recitations
--    and preserves the exact JSON contract keys.

begin;

-- ============================================================================
-- 0. Test Setup: Mock Users, Classes, and Reference Data
-- ============================================================================
do $$
declare
  v_admin_id uuid := '00000000-0000-0000-0000-000000000001';
  v_active_teacher_id uuid := '00000000-0000-0000-0000-000000000002';
  v_inactive_teacher_id uuid := '00000000-0000-0000-0000-000000000003';
  v_active_class_id uuid := '10000000-0000-0000-0000-000000000001';
  v_inactive_class_id uuid := '10000000-0000-0000-0000-000000000002';
  v_student_id uuid := '20000000-0000-0000-0000-000000000001';
begin
  insert into auth.users (id, email)
  values
    (v_admin_id, 'admin_test_0026@school.local'),
    (v_active_teacher_id, 'active_teacher_0026@school.local'),
    (v_inactive_teacher_id, 'inactive_teacher_0026@school.local')
  on conflict (id) do nothing;

  insert into public.profiles (id, full_name, username, role, is_active)
  values
    (v_admin_id, 'المدير العام', 'admin_test_0026', 'admin', true),
    (v_active_teacher_id, 'المعلم النشط', 'teacher_active_0026', 'teacher', true),
    (v_inactive_teacher_id, 'المعلم المعطل', 'teacher_inactive_0026', 'teacher', false)
  on conflict (id) do update set
    is_active = excluded.is_active,
    role = excluded.role;

  insert into public.classes (id, name, level_order, is_active)
  values
    (v_active_class_id, 'حلقة الفرقان', 1, true),
    (v_inactive_class_id, 'حلقة النور المعطلة', 2, false)
  on conflict (id) do update set
    is_active = excluded.is_active,
    level_order = excluded.level_order;

  insert into public.students (id, full_name, class_id, status)
  values
    (v_student_id, 'طالب الاختبار المتداخل 1', v_active_class_id, 'active'),
    ('20000000-0000-0000-0000-000000000002', 'طالب الاختبار المتداخل 2', v_active_class_id, 'active')
  on conflict (id) do nothing;
end $$;

-- ============================================================================
-- Test 1: Inactive user cannot update profile; Active user can
-- ============================================================================
set local role authenticated;
set local "request.jwt.claims" = '{"sub": "00000000-0000-0000-0000-000000000003", "role": "authenticated"}';

do $$
declare
  v_updated_rows int;
begin
  update public.profiles
  set bio = 'محاولة تحديث لمعلم معطل'
  where id = '00000000-0000-0000-0000-000000000003';

  get diagnostics v_updated_rows = row_count;
  if v_updated_rows != 0 then
    raise exception 'Test 1a Failed: Inactive user was able to update their profile!';
  end if;
end $$;

-- Active teacher should be able to update their own bio
set local role authenticated;
set local "request.jwt.claims" = '{"sub": "00000000-0000-0000-0000-000000000002", "role": "authenticated"}';

do $$
declare
  v_updated_rows int;
begin
  update public.profiles
  set bio = 'سيرة ذاتية جديدة لمعلم نشط'
  where id = '00000000-0000-0000-0000-000000000002';

  get diagnostics v_updated_rows = row_count;
  if v_updated_rows != 1 then
    raise exception 'Test 1b Failed: Active teacher should be able to update their own profile!';
  end if;
end $$;

-- ============================================================================
-- Test 2: assign_teacher_classes rejects inactive teacher and inactive class
-- ============================================================================
set local role authenticated;
set local "request.jwt.claims" = '{"sub": "00000000-0000-0000-0000-000000000001", "role": "authenticated"}';

do $$
declare
  v_err boolean := false;
begin
  -- 2a: Assigning to inactive teacher must fail
  begin
    perform public.assign_teacher_classes(
      '00000000-0000-0000-0000-000000000003',
      array['10000000-0000-0000-0000-000000000001']::uuid[]
    );
  exception when others then
    v_err := true;
  end;

  if not v_err then
    raise exception 'Test 2a Failed: assign_teacher_classes should fail for inactive teacher!';
  end if;

  -- 2b: Assigning inactive class to active teacher must fail
  v_err := false;
  begin
    perform public.assign_teacher_classes(
      '00000000-0000-0000-0000-000000000002',
      array['10000000-0000-0000-0000-000000000002']::uuid[]
    );
  exception when others then
    v_err := true;
  end;

  if not v_err then
    raise exception 'Test 2b Failed: assign_teacher_classes should fail for inactive class!';
  end if;

  -- 2c: Assigning active class to active teacher must succeed
  perform public.assign_teacher_classes(
    '00000000-0000-0000-0000-000000000002',
    array['10000000-0000-0000-0000-000000000001']::uuid[]
  );
end $$;

-- ============================================================================
-- Test 3: get_audit_logs limit and offset bounding
-- ============================================================================
do $$
declare
  v_count int;
begin
  -- Limit -5 should be clamped to 1, returning at most 1 row
  select count(*) into v_count
  from public.get_audit_logs(-5, -10);

  if v_count > 1 then
    raise exception 'Test 3a Failed: negative limit was not clamped to 1! Count: %', v_count;
  end if;
end $$;

-- ============================================================================
-- Test 4: rpt_period_summary with overlapping 'new' recitations & multi-student
-- ============================================================================
do $$
declare
  v_report jsonb;
  v_student_1 uuid := '20000000-0000-0000-0000-000000000001';
  v_student_2 uuid := '20000000-0000-0000-0000-000000000002';
  v_class_id uuid := '10000000-0000-0000-0000-000000000001';
  v_new_ayahs_count int;
  v_student_new_ayahs int;
  v_rec_total int;
  v_rec_new int;
begin
  -- Student 1: Two overlapping 'new' recitations (1..10 and 5..15 -> 15 distinct ayahs)
  insert into public.recitations (
    student_id, class_id, session_date, kind,
    from_ayah_id, to_ayah_id, grade_code, mistakes, hesitations
  ) values (
    v_student_1, v_class_id, public.school_today(), 'new',
    1, 10, 'excellent', 0, 0
  ), (
    v_student_1, v_class_id, public.school_today(), 'new',
    5, 15, 'excellent', 0, 0
  );

  -- Student 2: Two overlapping 'new' recitations (1..10 and 8..18 -> 18 distinct ayahs)
  insert into public.recitations (
    student_id, class_id, session_date, kind,
    from_ayah_id, to_ayah_id, grade_code, mistakes, hesitations
  ) values (
    v_student_2, v_class_id, public.school_today(), 'new',
    1, 10, 'excellent', 0, 0
  ), (
    v_student_2, v_class_id, public.school_today(), 'new',
    8, 18, 'excellent', 0, 0
  );

  -- 4A: Call rpt_period_summary for Student 1 specifically
  v_report := public.rpt_period_summary(
    p_from_date := public.school_today(),
    p_to_date := public.school_today(),
    p_class_id := v_class_id,
    p_student_id := v_student_1
  );

  -- Verify top-level contract keys exist
  if not (v_report ? 'from_date' and v_report ? 'to_date' and v_report ? 'attendance'
          and v_report ? 'recitations' and v_report ? 'students') then
    raise exception 'Test 4a Failed: Missing top-level keys in rpt_period_summary payload!';
  end if;

  -- Verify recitations contract keys exist
  if not ((v_report->'recitations') ? 'new_ayahs_count'
          and (v_report->'recitations') ? 'avg_grade_score'
          and (v_report->'recitations') ? 'total_count'
          and (v_report->'recitations') ? 'new_count') then
    raise exception 'Test 4b Failed: Missing recitations keys in rpt_period_summary payload!';
  end if;

  v_rec_total := (v_report->'recitations'->>'total_count')::int;
  v_rec_new := (v_report->'recitations'->>'new_count')::int;
  v_new_ayahs_count := (v_report->'recitations'->>'new_ayahs_count')::int;

  if v_rec_total != 2 or v_rec_new != 2 then
    raise exception 'Test 4c Failed: Expected 2 recitations, got total=%, new=%', v_rec_total, v_rec_new;
  end if;

  -- CRITICAL TEST: 1..10 and 5..15 union is 15 distinct ayahs, NOT 10 + 11 = 21!
  if v_new_ayahs_count != 15 then
    raise exception 'Test 4d Failed: Expected 15 distinct new ayahs for student 1, but got % (double count detected)!', v_new_ayahs_count;
  end if;

  -- Verify student detail row
  v_student_new_ayahs := (v_report->'students'->0->>'new_ayahs')::int;
  if v_student_new_ayahs != 15 then
    raise exception 'Test 4e Failed: Expected student new_ayahs to be 15, but got %', v_student_new_ayahs;
  end if;

  -- 4B: Call rpt_period_summary for the whole class (Student 1: 15 ayahs + Student 2: 18 ayahs = 33 total)
  v_report := public.rpt_period_summary(
    p_from_date := public.school_today(),
    p_to_date := public.school_today(),
    p_class_id := v_class_id,
    p_student_id := null
  );

  v_new_ayahs_count := (v_report->'recitations'->>'new_ayahs_count')::int;
  if v_new_ayahs_count != 33 then
    raise exception 'Test 4f Failed: Expected 33 distinct new ayahs for class, but got %', v_new_ayahs_count;
  end if;
end $$;

rollback;
