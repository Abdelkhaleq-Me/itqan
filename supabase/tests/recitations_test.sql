-- supabase/tests/recitations_test.sql
-- Security and functional tests for recitation saving, progress recomputation,
-- and memorization ranges (Migration 0013).

begin;

-- ============================================================================
-- 0. Setup: Mock Users, Class, and Student
-- ============================================================================
do $$
declare
  v_admin_id uuid := '00000000-0000-0000-0000-000000000001';
  v_teacher_id uuid := '00000000-0000-0000-0000-000000000002';
  v_class_id uuid := '12000000-0000-0000-0000-000000000001';
  v_student_id uuid := '22000000-0000-0000-0000-000000000001';
begin
  insert into auth.users (id, email)
  values
    (v_admin_id, 'test_rec_admin@school.local'),
    (v_teacher_id, 'test_rec_teacher@school.local')
  on conflict (id) do nothing;

  insert into profiles (id, full_name, username, role, is_active)
  values
    (v_admin_id, 'المدير العام للاختبار', 'test_rec_admin', 'admin', true),
    (v_teacher_id, 'الأستاذ أحمد للاختبار', 'test_rec_teacher', 'teacher', true)
  on conflict (id) do update set role = excluded.role, is_active = true;

  insert into classes (id, name, level_order)
  values (v_class_id, 'حلقة التسميع التجريبية', 1)
  on conflict (id) do nothing;

  insert into class_teachers (class_id, teacher_id)
  values (v_class_id, v_teacher_id)
  on conflict do nothing;

  insert into students (id, full_name, class_id, status, enrolled_on)
  values (v_student_id, 'طالب التسميع', v_class_id, 'active', current_date - 30)
  on conflict (id) do nothing;
end $$;

-- ============================================================================
-- Test 1: Teacher inserts recitation and student_progress recomputes cleanly
-- ============================================================================
set local role authenticated;
set local "request.jwt.claims" = '{"sub": "00000000-0000-0000-0000-000000000002", "role": "authenticated"}';

do $$
declare
  v_rec_id uuid;
  v_memorized int;
  v_last_ayah_id smallint;
  v_student_id uuid := '22000000-0000-0000-0000-000000000001';
begin
  -- Insert recitation (from_ayah_id: 1, to_ayah_id: 7 - Al-Fatihah)
  insert into recitations (
    student_id,
    session_date,
    session,
    kind,
    from_ayah_id,
    to_ayah_id,
    grade_code,
    mistakes,
    hesitations,
    note
  ) values (
    v_student_id,
    public.school_today(),
    1,
    'new',
    1::smallint,
    7::smallint,
    'excellent',
    0,
    0,
    'تسميع ممتاز'
  ) returning id into v_rec_id;

  assert v_rec_id is not null, 'Failed to insert recitation';

  -- Verify student progress recomputation
  select memorized_ayahs, last_new_ayah_id
  into v_memorized, v_last_ayah_id
  from student_progress
  where student_id = v_student_id;

  assert v_memorized = 7, format('Expected 7 memorized ayahs, got %s', v_memorized);
  assert v_last_ayah_id = 7, format('Expected last_new_ayah_id = 7, got %s', v_last_ayah_id);

  raise notice 'Test 1 Passed: Recitation inserted and student_progress computed without generate_series error.';
end $$;

-- ============================================================================
-- Test 2: get_student_memorization_range returns contiguous intervals
-- ============================================================================
do $$
declare
  v_ranges jsonb;
  v_student_id uuid := '22000000-0000-0000-0000-000000000001';
begin
  select public.get_student_memorization_range(v_student_id) into v_ranges;

  assert jsonb_array_length(v_ranges) = 1, format('Expected 1 range interval, got %s', jsonb_array_length(v_ranges));
  assert (v_ranges->0->>'from')::int = 1, 'Expected range from = 1';
  assert (v_ranges->0->>'to')::int = 7, 'Expected range to = 7';

  raise notice 'Test 2 Passed: get_student_memorization_range returned valid JSON intervals.';
end $$;

-- ============================================================================
-- Test 3: Deleting a recitation recomputes student_progress
-- ============================================================================
do $$
declare
  v_student_id uuid := '22000000-0000-0000-0000-000000000001';
  v_memorized int;
begin
  delete from recitations where student_id = v_student_id;

  select memorized_ayahs into v_memorized
  from student_progress
  where student_id = v_student_id;

  assert v_memorized = 0, format('Expected 0 memorized ayahs after deletion, got %s', v_memorized);

  raise notice 'Test 3 Passed: Deleting recitation successfully recomputed student_progress back to 0.';
end $$;

-- ============================================================================
-- Test 4: Teacher CANNOT insert recitation with future date
-- ============================================================================
do $$
declare
  v_caught boolean := false;
  v_student_id uuid := '22000000-0000-0000-0000-000000000001';
begin
  begin
    insert into recitations (
      student_id,
      session_date,
      session,
      kind,
      from_ayah_id,
      to_ayah_id,
      grade_code
    ) values (
      v_student_id,
      public.school_today() + 1,
      1,
      'new',
      1,
      7,
      'excellent'
    );
  exception when others then
    v_caught := true;
  end;

  assert v_caught, 'Security violation: Teacher was able to insert recitation for a future date!';
  raise notice 'Test 4 Passed: Future date recitation was correctly blocked.';
end $$;

rollback;
