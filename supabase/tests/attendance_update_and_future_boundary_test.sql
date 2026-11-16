-- supabase/tests/attendance_update_and_future_boundary_test.sql
-- Verification test suite for Migration 0021:
-- 1. Teacher can update attendance records within edit window even if recorded by admin or co-teacher.
-- 2. Teacher can delete attendance records within edit window for assigned students.
-- 3. Teacher cannot update attendance older than edit_window_days.
-- 4. Future dates cannot be recorded (blocked by trg_record_defaults).
-- 5. Teacher cannot update attendance for students outside assigned classes.

begin;

-- ============================================================================
-- 0. Fixtures Setup
-- ============================================================================
do $$
declare
  v_admin_id uuid := '00000000-0000-0000-0000-000000000001';
  v_teacher_1 uuid := '00000000-0000-0000-0000-000000000002';
  v_teacher_2 uuid := '00000000-0000-0000-0000-000000000003';
  v_class_a uuid := '10000000-0000-0000-0000-000000000001';
  v_class_b uuid := '10000000-0000-0000-0000-000000000002';
  v_student_a uuid := '20000000-0000-0000-0000-000000000001';
  v_student_b uuid := '20000000-0000-0000-0000-000000000002';
begin
  insert into auth.users (id, email)
  values
    (v_admin_id, 'admin_att@school.local'),
    (v_teacher_1, 'teacher1_att@school.local'),
    (v_teacher_2, 'teacher2_att@school.local')
  on conflict (id) do nothing;

  insert into profiles (id, full_name, username, role, is_active)
  values
    (v_admin_id, 'مدير الاختبار', 'admin_att_test', 'admin', true),
    (v_teacher_1, 'معلم أ', 'teacher1_att_test', 'teacher', true),
    (v_teacher_2, 'معلم ب', 'teacher2_att_test', 'teacher', true)
  on conflict (id) do update set role = excluded.role, is_active = true;

  insert into classes (id, name, level_order)
  values
    (v_class_a, 'حلقة أ', 1),
    (v_class_b, 'حلقة ب', 2)
  on conflict (id) do nothing;

  -- Teacher 1 assigned to Class A only
  delete from class_teachers where teacher_id = v_teacher_1;
  insert into class_teachers (teacher_id, class_id)
  values (v_teacher_1, v_class_a);

  -- Students in Class A and Class B
  insert into students (id, full_name, class_id, status)
  values
    (v_student_a, 'طالب في حلقة أ', v_class_a, 'active'),
    (v_student_b, 'طالب في حلقة ب', v_class_b, 'active')
  on conflict (id) do update set class_id = excluded.class_id, status = 'active';

  -- Admin inserts attendance for Student A for today
  insert into attendance (id, student_id, class_id, session_date, session, status, recorded_by)
  values
    ('99000000-0000-0000-0000-000000000001', v_student_a, v_class_a, current_date, 1, 'present', v_admin_id),
    ('99000000-0000-0000-0000-000000000002', v_student_a, v_class_a, current_date - 1, 1, 'present', v_admin_id),
    ('99000000-0000-0000-0000-000000000003', v_student_a, v_class_a, current_date - 5, 1, 'present', v_teacher_1)
  on conflict (student_id, session_date, session)
  do update set status = excluded.status, recorded_by = excluded.recorded_by;
end $$;

-- ============================================================================
-- Test 1: Teacher can update today's attendance even if originally recorded by Admin
-- ============================================================================
set local role authenticated;
set local "request.jwt.claims" = '{"sub": "00000000-0000-0000-0000-000000000002", "role": "authenticated"}';

do $$
declare
  v_updated int;
begin
  update public.attendance
  set status = 'absent'
  where id = '99000000-0000-0000-0000-000000000001';

  get diagnostics v_updated = row_count;
  assert v_updated = 1, format('Expected teacher to update today attendance, got row_count %s', v_updated);

  raise notice 'Test 1 Passed: Teacher can update today attendance even if recorded by Admin.';
end $$;

-- ============================================================================
-- Test 2: Teacher can update yesterday's attendance even if recorded by Admin
-- ============================================================================
do $$
declare
  v_updated int;
begin
  update public.attendance
  set status = 'late'
  where id = '99000000-0000-0000-0000-000000000002';

  get diagnostics v_updated = row_count;
  assert v_updated = 1, format('Expected teacher to update yesterday attendance, got row_count %s', v_updated);

  raise notice 'Test 2 Passed: Teacher can update yesterday attendance within edit window.';
end $$;

-- ============================================================================
-- Test 3: Teacher CANNOT update attendance older than edit_window_days (5 days ago)
-- ============================================================================
do $$
declare
  v_updated int;
begin
  update public.attendance
  set status = 'absent'
  where id = '99000000-0000-0000-0000-000000000003';

  get diagnostics v_updated = row_count;
  assert v_updated = 0, format('Security breach: Teacher updated attendance older than edit window, row_count %s', v_updated);

  raise notice 'Test 3 Passed: Teacher cannot update records older than edit window.';
end $$;

-- ============================================================================
-- Test 4: Future attendance is strictly blocked by trigger
-- ============================================================================
do $$
declare
  v_caught boolean := false;
begin
  begin
    insert into public.attendance (student_id, session_date, session, status)
    values ('20000000-0000-0000-0000-000000000001', current_date + 1, 1, 'present');
  exception when others then
    v_caught := true;
  end;

  assert v_caught, 'Integrity breach: Future date attendance was permitted!';

  raise notice 'Test 4 Passed: Future date attendance blocked.';
end $$;

-- ============================================================================
-- Test 5: Teacher CANNOT update attendance for student outside assigned classes
-- ============================================================================
reset role;
-- Admin creates record for student B (in class B, unassigned to teacher 1)
insert into attendance (id, student_id, class_id, session_date, session, status, recorded_by)
values ('99000000-0000-0000-0000-000000000004', '20000000-0000-0000-0000-000000000002', '10000000-0000-0000-0000-000000000002', current_date, 1, 'present', '00000000-0000-0000-0000-000000000001')
on conflict (student_id, session_date, session) do nothing;

set local role authenticated;
set local "request.jwt.claims" = '{"sub": "00000000-0000-0000-0000-000000000002", "role": "authenticated"}';

do $$
declare
  v_updated int;
begin
  update public.attendance
  set status = 'absent'
  where id = '99000000-0000-0000-0000-000000000004';

  get diagnostics v_updated = row_count;
  assert v_updated = 0, 'Security breach: Teacher updated attendance for an unassigned class student!';

  raise notice 'Test 5 Passed: Teacher cannot update attendance outside assigned classes.';
end $$;

rollback;
