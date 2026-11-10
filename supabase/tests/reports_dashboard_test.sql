-- supabase/tests/reports_dashboard_test.sql
-- Comprehensive SQL test suite for Migration 0007 RPCs:
-- 1. rpt_attendance_matrix
-- 2. dashboard_today
-- 3. student_alerts
-- 4. student_quality
-- 5. promote_students
-- 6. rpt_period_summary

begin;

-- ============================================================================
-- 0. Test Setup: Mock Users, Classes, Students, Attendance & Recitations
-- ============================================================================

do $$
declare
  v_admin_id uuid := '00000000-0000-0000-0000-000000000001';
  v_teacher_id uuid := '00000000-0000-0000-0000-000000000002';
  v_class_1 uuid := '11000000-0000-0000-0000-000000000001';
  v_class_2 uuid := '11000000-0000-0000-0000-000000000002';
  v_student_1 uuid := '21000000-0000-0000-0000-000000000001';
  v_student_2 uuid := '21000000-0000-0000-0000-000000000002';
  v_student_3 uuid := '21000000-0000-0000-0000-000000000003';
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
  on conflict (id) do nothing;

  -- Classes
  insert into classes (id, name, level_order, target_from_ayah_id, target_to_ayah_id)
  values
    (v_class_1, 'حلقة الفرقان', 1, 1, 148),
    (v_class_2, 'حلقة النور', 2, 149, 300)
  on conflict (id) do nothing;

  -- Class Teachers
  insert into class_teachers (class_id, teacher_id)
  values
    (v_class_1, v_teacher_id)
  on conflict do nothing;

  -- Students
  insert into students (id, full_name, class_id, status, enrolled_on)
  values
    (v_student_1, 'الطالب الأول المتفوق', v_class_1, 'active', current_date - 30),
    (v_student_2, 'الطالب الثاني الغائب', v_class_1, 'active', current_date - 20),
    (v_student_3, 'الطالب الثالث المنقطع', v_class_2, 'active', current_date - 15)
  on conflict (id) do nothing;

  -- Seed Attendance
  -- Student 1: Present today, yesterday, and 2 days ago
  insert into attendance (student_id, class_id, session_date, session, status, recorded_by)
  values
    (v_student_1, v_class_1, current_date, 1, 'present', v_teacher_id),
    (v_student_1, v_class_1, current_date - 1, 1, 'present', v_teacher_id),
    (v_student_1, v_class_1, current_date - 2, 1, 'late', v_teacher_id);

  -- Student 2: Absent for 3 consecutive days (to trigger absence alert)
  insert into attendance (student_id, class_id, session_date, session, status, recorded_by)
  values
    (v_student_2, v_class_1, current_date, 1, 'absent', v_teacher_id),
    (v_student_2, v_class_1, current_date - 1, 1, 'absent', v_teacher_id),
    (v_student_2, v_class_1, current_date - 2, 1, 'absent', v_teacher_id);

  -- Seed Recitations
  -- Student 1: Multiple recitations
  insert into recitations (student_id, class_id, session_date, session, kind, from_ayah_id, to_ayah_id, grade_code, mistakes, hesitations, recorded_by)
  values
    (v_student_1, v_class_1, current_date, 1, 'new', 1, 25, 'excellent', 0, 1, v_teacher_id),
    (v_student_1, v_class_1, current_date - 2, 1, 'near_review', 1, 20, 'very_good', 1, 2, v_teacher_id),
    (v_student_1, v_class_1, current_date - 7, 1, 'new', 26, 50, 'good', 2, 3, v_teacher_id);

  -- Student 1 progress: reaches target for Class 1 (target_to_ayah_id = 148)
  insert into student_progress (student_id, memorized_ayahs, memorized_thumns, last_new_ayah_id, last_new_date)
  values (v_student_1, 150, 10, 150, current_date)
  on conflict (student_id) do update set
    last_new_ayah_id = 150,
    memorized_ayahs = 150;

  -- Student 3: No recitations ever (enrolled 15 days ago -> should trigger no_recitation alert)
end $$;

-- Set auth context to Admin
set local role authenticated;
set local "request.jwt.claims" = '{"sub": "00000000-0000-0000-0000-000000000001", "role": "authenticated"}';

-- ============================================================================
-- Test 1: rpt_attendance_matrix returns valid matrix structure and stats
-- ============================================================================
do $$
declare
  v_res jsonb;
  v_dates_count int;
  v_students_count int;
begin
  v_res := rpt_attendance_matrix(
    '11000000-0000-0000-0000-000000000001',
    current_date - 2,
    current_date
  );

  assert (v_res->>'class_id') = '11000000-0000-0000-0000-000000000001', 'rpt_attendance_matrix: incorrect class_id';
  assert (v_res->>'class_name') = 'حلقة الفرقان', 'rpt_attendance_matrix: incorrect class_name';

  v_dates_count := jsonb_array_length(v_res->'dates');
  assert v_dates_count = 3, format('rpt_attendance_matrix: expected 3 dates, got %s', v_dates_count);

  v_students_count := jsonb_array_length(v_res->'students');
  assert v_students_count >= 2, format('rpt_attendance_matrix: expected at least 2 students, got %s', v_students_count);

  raise notice 'Test 1 Passed: rpt_attendance_matrix returns correct matrix structure.';
end $$;

-- ============================================================================
-- Test 2: dashboard_today calculates accurate counts and weekly metrics
-- ============================================================================
do $$
declare
  v_res jsonb;
begin
  v_res := dashboard_today(current_date);

  assert (v_res->>'total_active_students')::int >= 3, 'dashboard_today: active students count mismatch';
  assert (v_res->>'present_today')::int >= 1, 'dashboard_today: present_today count mismatch';
  assert (v_res->>'absent_today')::int >= 1, 'dashboard_today: absent_today count mismatch';
  assert (v_res->>'recited_today')::int >= 1, 'dashboard_today: recited_today count mismatch';
  assert (v_res->>'week_avg_grade')::numeric > 0, 'dashboard_today: week_avg_grade should be > 0';
  assert jsonb_array_length(v_res->'classes') >= 2, 'dashboard_today: classes list should contain at least 2 classes';

  raise notice 'Test 2 Passed: dashboard_today returns live KPI metrics.';
end $$;

-- ============================================================================
-- Test 3: student_alerts triggers absence streak, no recitation, & promotion
-- ============================================================================
do $$
declare
  v_alerts jsonb;
  v_has_absence boolean := false;
  v_has_no_recitation boolean := false;
  v_has_promotion boolean := false;
  v_elem jsonb;
begin
  v_alerts := student_alerts();

  for v_elem in select * from jsonb_array_elements(v_alerts) loop
    if v_elem->>'alert_type' = 'consecutive_absence' then
      v_has_absence := true;
    elsif v_elem->>'alert_type' = 'no_recitation' then
      v_has_no_recitation := true;
    elsif v_elem->>'alert_type' = 'promotion_ready' then
      v_has_promotion := true;
    end if;
  end loop;

  assert v_has_absence, 'student_alerts: consecutive absence alert was not triggered for Student 2';
  assert v_has_no_recitation, 'student_alerts: no recitation alert was not triggered for Student 3';
  assert v_has_promotion, 'student_alerts: promotion ready alert was not triggered for Student 1';

  raise notice 'Test 3 Passed: student_alerts accurately identifies warning triggers.';
end $$;

-- ============================================================================
-- Test 4: student_quality returns 12-week breakdown and summary
-- ============================================================================
do $$
declare
  v_res jsonb;
  v_weeks_count int;
begin
  v_res := student_quality('21000000-0000-0000-0000-000000000001', 12);

  assert (v_res->>'student_id') = '21000000-0000-0000-0000-000000000001', 'student_quality: incorrect student_id';
  assert (v_res->>'overall_avg_score')::numeric > 0, 'student_quality: overall_avg_score should be > 0';
  assert (v_res->>'quality_tier') in ('ممتاز', 'جيد جداً', 'جيد', 'مقبول', 'ضعيف'), 'student_quality: invalid quality_tier';

  v_weeks_count := jsonb_array_length(v_res->'weeks');
  assert v_weeks_count = 12, format('student_quality: expected 12 weeks, got %s', v_weeks_count);

  raise notice 'Test 4 Passed: student_quality returns 12-week series and overall quality tier.';
end $$;

-- ============================================================================
-- Test 5: promote_students updates class and creates class history
-- ============================================================================
do $$
declare
  v_promoted_count int;
  v_history_exists boolean;
  v_student_class_id uuid;
begin
  v_promoted_count := promote_students(
    array['21000000-0000-0000-0000-000000000001']::uuid[],
    '11000000-0000-0000-0000-000000000002'
  );

  assert v_promoted_count = 1, format('promote_students: expected 1 promoted student, got %s', v_promoted_count);

  select class_id into v_student_class_id
  from students
  where id = '21000000-0000-0000-0000-000000000001';

  assert v_student_class_id = '11000000-0000-0000-0000-000000000002', 'promote_students: student class_id was not updated';

  select exists(
    select 1 from student_class_history
    where student_id = '21000000-0000-0000-0000-000000000001'
      and to_class_id = '11000000-0000-0000-0000-000000000002'
  ) into v_history_exists;

  assert v_history_exists, 'promote_students: student_class_history entry was not recorded by trigger';

  raise notice 'Test 5 Passed: promote_students moved student and triggered history entry.';
end $$;

-- ============================================================================
-- Test 6: Non-admin CANNOT promote students
-- ============================================================================
set local "request.jwt.claims" = '{"sub": "00000000-0000-0000-0000-000000000002", "role": "authenticated"}';

do $$
declare
  v_caught boolean := false;
begin
  begin
    perform promote_students(
      array['21000000-0000-0000-0000-000000000002']::uuid[],
      '11000000-0000-0000-0000-000000000002'
    );
  exception when others then
    v_caught := true;
  end;

  assert v_caught, 'Security violation: Teacher was able to call promote_students!';
  raise notice 'Test 6 Passed: Teacher cannot call promote_students.';
end $$;

-- Reset to Admin
set local "request.jwt.claims" = '{"sub": "00000000-0000-0000-0000-000000000001", "role": "authenticated"}';

-- ============================================================================
-- Test 7: rpt_period_summary calculates period attendance & recitations
-- ============================================================================
do $$
declare
  v_res jsonb;
begin
  v_res := rpt_period_summary(
    current_date - 7,
    current_date
  );

  assert (v_res->'attendance'->>'total_sessions')::int > 0, 'rpt_period_summary: total attendance sessions should be > 0';
  assert (v_res->'recitations'->>'total_count')::int > 0, 'rpt_period_summary: total recitations should be > 0';
  assert jsonb_array_length(v_res->'students') > 0, 'rpt_period_summary: students breakdown should not be empty';

  raise notice 'Test 7 Passed: rpt_period_summary aggregates period metrics accurately.';
end $$;

rollback;
