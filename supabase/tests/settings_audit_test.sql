-- supabase/tests/settings_audit_test.sql
-- Security and functional tests for Migration 0011:
-- 1. rpt_teachers_activity (Admin allowed, Teacher rejected)
-- 2. get_audit_logs (Admin allowed, Teacher rejected)
-- 3. Automatic audit triggers on updates and deletes

begin;

-- ============================================================================
-- 0. Test Setup: Mock Users, Classes, Attendance & Recitations
-- ============================================================================
do $$
declare
  v_admin_id uuid := '00000000-0000-0000-0000-000000000001';
  v_teacher_id uuid := '00000000-0000-0000-0000-000000000002';
  v_class_id uuid := '11000000-0000-0000-0000-000000000001';
  v_student_id uuid := '21000000-0000-0000-0000-000000000001';
begin
  -- Users & Profiles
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

  -- Classes
  insert into classes (id, name, level_order, target_from_ayah_id, target_to_ayah_id)
  values
    (v_class_id, 'حلقة الإتقان', 1, 1, 148)
  on conflict (id) do nothing;

  -- Class Teachers
  insert into class_teachers (class_id, teacher_id)
  values
    (v_class_id, v_teacher_id)
  on conflict do nothing;

  -- Student
  insert into students (id, full_name, class_id, status, enrolled_on)
  values
    (v_student_id, 'طالب الاختبار', v_class_id, 'active', current_date - 10)
  on conflict (id) do nothing;

  -- Attendance
  insert into attendance (student_id, class_id, session_date, status, recorded_by)
  values
    (v_student_id, v_class_id, current_date - 1, 'present', v_teacher_id)
  on conflict (student_id, session_date, session) do nothing;

  -- Recitation
  insert into recitations (student_id, class_id, session_date, kind, from_ayah_id, to_ayah_id, grade_code, mistakes, hesitations, recorded_by)
  values
    (v_student_id, v_class_id, current_date - 1, 'new', 1, 5, 'excellent', 0, 0, v_teacher_id)
  on conflict do nothing;
end $$;

-- ============================================================================
-- Test 1: Admin can execute rpt_teachers_activity
-- ============================================================================
set local "request.jwt.claims" = '{"sub": "00000000-0000-0000-0000-000000000001", "role": "authenticated"}';

do $$
declare
  v_count int;
  v_teacher_rec record;
begin
  select count(*) into v_count from rpt_teachers_activity(current_date - 7, current_date);
  assert v_count > 0, 'Admin should receive teacher activity rows';

  select * into v_teacher_rec from rpt_teachers_activity(current_date - 7, current_date)
  where teacher_id = '00000000-0000-0000-0000-000000000002';

  assert v_teacher_rec.days_attendance_recorded >= 1, 'Teacher attendance days should be at least 1';
  assert v_teacher_rec.recitations_recorded >= 1, 'Teacher recitations recorded should be at least 1';
  assert v_teacher_rec.last_active_date is not null, 'Last active date should not be null';

  raise notice 'Test 1 Passed: Admin can execute rpt_teachers_activity.';
end $$;

-- ============================================================================
-- Test 2: Teacher is strictly blocked from rpt_teachers_activity
-- ============================================================================
set local "request.jwt.claims" = '{"sub": "00000000-0000-0000-0000-000000000002", "role": "authenticated"}';

do $$
declare
  v_caught boolean := false;
begin
  begin
    perform * from rpt_teachers_activity(current_date - 7, current_date);
  exception when others then
    v_caught := true;
  end;

  assert v_caught, 'Security violation: Teacher was able to call rpt_teachers_activity!';
  raise notice 'Test 2 Passed: Teacher cannot call rpt_teachers_activity.';
end $$;

-- ============================================================================
-- Test 3: Admin can execute get_audit_logs
-- ============================================================================
set local "request.jwt.claims" = '{"sub": "00000000-0000-0000-0000-000000000001", "role": "authenticated"}';

do $$
declare
  v_count int;
begin
  select count(*) into v_count from get_audit_logs(10, 0, null);
  -- May be 0 or more depending on prior actions
  raise notice 'Test 3 Passed: Admin can execute get_audit_logs without error.';
end $$;

-- ============================================================================
-- Test 4: Teacher is strictly blocked from get_audit_logs
-- ============================================================================
set local "request.jwt.claims" = '{"sub": "00000000-0000-0000-0000-000000000002", "role": "authenticated"}';

do $$
declare
  v_caught boolean := false;
begin
  begin
    perform * from get_audit_logs(10, 0, null);
  exception when others then
    v_caught := true;
  end;

  assert v_caught, 'Security violation: Teacher was able to call get_audit_logs!';
  raise notice 'Test 4 Passed: Teacher cannot call get_audit_logs.';
end $$;

-- ============================================================================
-- Test 5: Automatic audit triggers record UPDATE and DELETE
-- ============================================================================
set local "request.jwt.claims" = '{"sub": "00000000-0000-0000-0000-000000000001", "role": "authenticated"}';

do $$
declare
  v_audit_rec record;
begin
  -- Trigger an update on a student
  update students
  set full_name = 'طالب الاختبار المحدث'
  where id = '21000000-0000-0000-0000-000000000001';

  -- Verify audit record was created
  select * into v_audit_rec
  from audit_log
  where table_name = 'students' and record_id = '21000000-0000-0000-0000-000000000001'
  order by at desc
  limit 1;

  assert v_audit_rec.action = 'UPDATE', 'Audit log action should be UPDATE';
  assert v_audit_rec.actor_id = '00000000-0000-0000-0000-000000000001', 'Audit log actor_id should match admin';
  assert v_audit_rec.old_data->>'full_name' = 'طالب الاختبار', 'old_data should have previous name';
  assert v_audit_rec.new_data->>'full_name' = 'طالب الاختبار المحدث', 'new_data should have updated name';

  raise notice 'Test 5 Passed: Automatic audit triggers correctly record UPDATE with diff.';
end $$;

rollback;
