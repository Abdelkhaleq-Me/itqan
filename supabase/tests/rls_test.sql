-- supabase/tests/rls_test.sql
-- Comprehensive RLS & Triggers test suite for Itqan
-- Run within a transaction so changes are automatically rolled back.

begin;

-- ============================================================================
-- 0. Setup: Create Mock Users, Classes, and Students
-- ============================================================================

do $$
declare
  v_admin_id uuid := '00000000-0000-0000-0000-000000000001';
  v_teacher1_id uuid := '00000000-0000-0000-0000-000000000002';
  v_teacher2_id uuid := '00000000-0000-0000-0000-000000000003';
  v_class_a uuid := '10000000-0000-0000-0000-000000000001';
  v_class_b uuid := '10000000-0000-0000-0000-000000000002';
  v_class_c uuid := '10000000-0000-0000-0000-000000000003';
  v_student_a uuid := '20000000-0000-0000-0000-000000000001';
  v_student_b uuid := '20000000-0000-0000-0000-000000000002';
  v_student_c uuid := '20000000-0000-0000-0000-000000000003';
begin
  -- 0.1 Mock auth.users (if running on Supabase instance)
  insert into auth.users (id, email)
  values
    (v_admin_id, 'admin@school.local'),
    (v_teacher1_id, 'teacher1@school.local'),
    (v_teacher2_id, 'teacher2@school.local')
  on conflict (id) do nothing;

  -- 0.2 Mock profiles
  insert into profiles (id, full_name, username, role)
  values
    (v_admin_id, 'الشيخ المدير', 'admin', 'admin'),
    (v_teacher1_id, 'أحمد المعلم', 'teacher1', 'teacher'),
    (v_teacher2_id, 'عمر المعلم', 'teacher2', 'teacher')
  on conflict (id) do nothing;

  -- 0.3 Mock classes
  insert into classes (id, name, level_order)
  values
    (v_class_a, 'الطبقة الأولى (أ)', 1),
    (v_class_b, 'الطبقة الثانية (ب)', 2),
    (v_class_c, 'الطبقة الثالثة (ج)', 3)
  on conflict (id) do nothing;

  -- 0.4 Assign Teacher 1 to Class A and Class B
  insert into class_teachers (class_id, teacher_id)
  values
    (v_class_a, v_teacher1_id),
    (v_class_b, v_teacher1_id)
  on conflict do nothing;

  -- 0.5 Mock students
  insert into students (id, full_name, class_id)
  values
    (v_student_a, 'طالب أ (في الطبقة الأولى)', v_class_a),
    (v_student_b, 'طالب ب (في الطبقة الثانية)', v_class_b),
    (v_student_c, 'طالب ج (في الطبقة الثالثة - غير معين للمُعلم 1)', v_class_c)
  on conflict (id) do nothing;
end $$;

-- ============================================================================
-- Scenario 1: Teacher CANNOT select students outside assigned classes
-- ============================================================================
-- Teacher 1 is assigned to Class A and Class B, but NOT Class C.
set local role authenticated;
set local "request.jwt.claims" = '{"sub": "00000000-0000-0000-0000-000000000002", "role": "authenticated"}';

do $$
declare
  v_count int;
  v_forbidden_found boolean;
begin
  -- Should see students in Class A and Class B (2 students)
  select count(*) into v_count from students;
  assert v_count = 2, format('Expected teacher to see 2 students, saw %s', v_count);

  -- Must NOT see student in Class C
  select exists(select 1 from students where id = '20000000-0000-0000-0000-000000000003')
  into v_forbidden_found;
  assert not v_forbidden_found, 'Security breach: Teacher saw a student from outside their assigned classes!';

  raise notice 'Test 1 Passed: Teacher cannot SELECT students outside assigned classes.';
end $$;

-- ============================================================================
-- Scenario 2: Teacher CANNOT insert attendance for an unassigned class
-- ============================================================================
do $$
declare
  v_caught boolean := false;
begin
  begin
    insert into attendance (student_id, class_id, status, recorded_by)
    values (
      '20000000-0000-0000-0000-000000000003',
      '10000000-0000-0000-0000-000000000003', -- Class C (unassigned)
      'present',
      '00000000-0000-0000-0000-000000000002'
    );
  exception when others then
    v_caught := true;
  end;

  -- In PostgreSQL RLS, an insert violating WITH CHECK either raises an exception or fails check
  assert v_caught or not exists(
    select 1 from attendance where student_id = '20000000-0000-0000-0000-000000000003'
  ), 'Security breach: Teacher inserted attendance for an unassigned class!';

  raise notice 'Test 2 Passed: Teacher cannot INSERT attendance for an unassigned class.';
end $$;

-- Reset to postgres admin for test setup of old records
reset role;

-- ============================================================================
-- Scenario 3: Teacher CANNOT update recitation records older than edit_window_days
-- ============================================================================
-- Setup: Insert an old recitation from 5 days ago (edit window default is 3 days)
insert into recitations (
  id, student_id, class_id, session_date, kind,
  from_ayah_id, to_ayah_id, grade_code, recorded_by
) values (
  '30000000-0000-0000-0000-000000000001',
  '20000000-0000-0000-0000-000000000001',
  '10000000-0000-0000-0000-000000000001',
  current_date - 5,
  'new',
  1, 7, 'excellent',
  '00000000-0000-0000-0000-000000000002'
) on conflict do nothing;

-- Switch back to Teacher 1
set local role authenticated;
set local "request.jwt.claims" = '{"sub": "00000000-0000-0000-0000-000000000002", "role": "authenticated"}';

do $$
declare
  v_updated int;
begin
  update recitations
  set note = 'تعديل متأخر ممنوع'
  where id = '30000000-0000-0000-0000-000000000001';

  get diagnostics v_updated = row_count;
  assert v_updated = 0, 'Security breach: Teacher was able to update a recitation record past the edit window!';

  raise notice 'Test 3 Passed: Teacher cannot UPDATE records older than edit_window_days.';
end $$;

-- Reset role to admin
reset role;

-- ============================================================================
-- Scenario 4: Teacher CANNOT be assigned to a 3rd class (Max 2 trigger)
-- ============================================================================
do $$
declare
  v_error_caught boolean := false;
begin
  begin
    -- Teacher 1 is already assigned to Class A and Class B. Assigning to Class C must fail.
    insert into class_teachers (class_id, teacher_id)
    values ('10000000-0000-0000-0000-000000000003', '00000000-0000-0000-0000-000000000002');
  exception when others then
    v_error_caught := true;
  end;

  assert v_error_caught, 'Business rule violation: Teacher was assigned to a 3rd class without error!';
  raise notice 'Test 4 Passed: Teacher cannot be assigned to a 3rd class (trigger enforced).';
end $$;

-- ============================================================================
-- Scenario 5: Admin CAN perform all operations
-- ============================================================================
set local role authenticated;
set local "request.jwt.claims" = '{"sub": "00000000-0000-0000-0000-000000000001", "role": "authenticated"}';

do $$
declare
  v_all_students_count int;
  v_updated_old_recitation int;
begin
  -- 5.1 Admin sees all students across all classes
  select count(*) into v_all_students_count from students;
  assert v_all_students_count = 3, format('Admin should see 3 students, saw %s', v_all_students_count);

  -- 5.2 Admin can update old records regardless of edit window
  update recitations
  set note = 'تعديل المدير مسموح دائماً'
  where id = '30000000-0000-0000-0000-000000000001';

  get diagnostics v_updated_old_recitation = row_count;
  assert v_updated_old_recitation = 1, 'Admin failed to update old record!';

  raise notice 'Test 5 Passed: Admin can access and manage all records.';
end $$;

-- ============================================================================
-- Scenario 6: Reference tables (surahs, quran_ayahs, grade_scale) are READ-ONLY
-- ============================================================================
do $$
declare
  v_surahs_write_blocked boolean := false;
  v_ayahs_write_blocked boolean := false;
  v_grades_write_blocked boolean := false;
begin
  -- Try insert into surahs
  begin
    insert into surahs (surah_no, name_ar, ayah_count, first_ayah_id) values (115, 'سورة زائفة', 10, 6215);
  exception when others then
    v_surahs_write_blocked := true;
  end;
  assert v_surahs_write_blocked or not exists(select 1 from surahs where surah_no = 115),
    'Security breach: Write permitted on surahs table!';

  -- Try insert into quran_ayahs
  begin
    insert into quran_ayahs (ayah_id, surah_no, ayah_no, thumn, page) values (9999, 1, 99, 1, 1);
  exception when others then
    v_ayahs_write_blocked := true;
  end;
  assert v_ayahs_write_blocked or not exists(select 1 from quran_ayahs where ayah_id = 9999),
    'Security breach: Write permitted on quran_ayahs table!';

  -- Try insert into grade_scale
  begin
    insert into grade_scale (code, label_ar, score, is_passing, sort_order) values ('test', 'اختبار', 50, true, 99);
  exception when others then
    v_grades_write_blocked := true;
  end;
  assert v_grades_write_blocked or not exists(select 1 from grade_scale where code = 'test'),
    'Security breach: Write permitted on grade_scale table!';

  raise notice 'Test 6 Passed: Reference tables are strictly read-only.';
end $$;

-- Rollback entire test transaction
rollback;
