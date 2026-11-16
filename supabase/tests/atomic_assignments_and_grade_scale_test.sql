-- supabase/tests/atomic_assignments_and_grade_scale_test.sql
-- Verification test suite for Migration 0014:
-- 1. Admin can update grade_scale and changes are audited.
-- 2. Non-admin cannot update grade_scale.
-- 3. assign_teacher_classes performs atomic assignment, deduplicates IDs, preserves assigned_at,
--    enforces max 2 classes rule, and blocks non-admins.

begin;

-- ============================================================================
-- 0. Setup Fixtures
-- ============================================================================
do $$
declare
  v_admin_id uuid := '00000000-0000-0000-0000-000000000001';
  v_teacher_id uuid := '00000000-0000-0000-0000-000000000002';
  v_class_1 uuid := '11000000-0000-0000-0000-000000000001';
  v_class_2 uuid := '11000000-0000-0000-0000-000000000002';
  v_class_3 uuid := '11000000-0000-0000-0000-000000000003';
begin
  insert into auth.users (id, email)
  values
    (v_admin_id, 'admin@school.local'),
    (v_teacher_id, 'teacher@school.local')
  on conflict (id) do nothing;

  insert into profiles (id, full_name, username, role, is_active)
  values
    (v_admin_id, 'المدير العام', 'admin', 'admin', true),
    (v_teacher_id, 'الأستاذ أحمد', 'teacher', 'teacher', true)
  on conflict (id) do update set role = excluded.role, is_active = true;

  insert into classes (id, name, level_order)
  values
    (v_class_1, 'حلقة 1', 1),
    (v_class_2, 'حلقة 2', 2),
    (v_class_3, 'حلقة 3', 3)
  on conflict (id) do nothing;
end $$;

-- ============================================================================
-- Test 1: Admin can update grade_scale and audit trigger records it
-- ============================================================================
set local "request.jwt.claims" = '{"sub": "00000000-0000-0000-0000-000000000001", "role": "authenticated"}';

do $$
declare
  v_updated int;
  v_audit_count int;
begin
  update public.grade_scale
  set score = 96
  where code = 'excellent';
  get diagnostics v_updated = row_count;

  assert v_updated = 1, 'Admin should have updated 1 row in grade_scale';

  select count(*) into v_audit_count
  from public.audit_log
  where table_name = 'grade_scale'
    and record_id = 'excellent'
    and action = 'UPDATE';

  assert v_audit_count >= 1, 'Audit log should record the grade_scale update';

  raise notice 'Test 1 Passed: Admin can update grade_scale and audit trigger works.';
end $$;

-- ============================================================================
-- Test 2: Teacher cannot update grade_scale
-- ============================================================================
set local "request.jwt.claims" = '{"sub": "00000000-0000-0000-0000-000000000002", "role": "authenticated"}';

do $$
declare
  v_updated int;
begin
  update public.grade_scale
  set score = 50
  where code = 'excellent';
  get diagnostics v_updated = row_count;

  assert v_updated = 0, 'Teacher update on grade_scale should affect 0 rows under RLS';

  raise notice 'Test 2 Passed: Teacher cannot update grade_scale.';
end $$;

-- ============================================================================
-- Test 3: assign_teacher_classes atomic behavior & assigned_at preservation
-- ============================================================================
set local "request.jwt.claims" = '{"sub": "00000000-0000-0000-0000-000000000001", "role": "authenticated"}';

do $$
declare
  v_teacher_id uuid := '00000000-0000-0000-0000-000000000002';
  v_class_1 uuid := '11000000-0000-0000-0000-000000000001';
  v_class_2 uuid := '11000000-0000-0000-0000-000000000002';
  v_assigned_at_orig timestamptz;
  v_assigned_at_after timestamptz;
  v_count int;
begin
  -- 1. Initial assignment of class 1
  perform public.assign_teacher_classes(v_teacher_id, array[v_class_1]);

  select assigned_at into v_assigned_at_orig
  from public.class_teachers
  where teacher_id = v_teacher_id and class_id = v_class_1;

  assert v_assigned_at_orig is not null, 'Class 1 should be assigned';

  -- 2. Second assignment adding class 2 and repeating class 1 (with duplicate in array)
  perform pg_sleep(0.05);
  perform public.assign_teacher_classes(v_teacher_id, array[v_class_1, v_class_2, v_class_1]);

  select count(*) into v_count
  from public.class_teachers
  where teacher_id = v_teacher_id;

  assert v_count = 2, 'Teacher should have exactly 2 distinct classes assigned';

  select assigned_at into v_assigned_at_after
  from public.class_teachers
  where teacher_id = v_teacher_id and class_id = v_class_1;

  assert v_assigned_at_orig = v_assigned_at_after, 'assigned_at for class 1 must be preserved';

  -- 3. Third assignment: re-saving with the exact same 2 classes must succeed without trigger error
  perform public.assign_teacher_classes(v_teacher_id, array[v_class_1, v_class_2]);

  select count(*) into v_count
  from public.class_teachers
  where teacher_id = v_teacher_id;
  assert v_count = 2, 'Re-saving exact same 2 classes must succeed';

  -- 4. Fourth assignment: swapping class 2 with class 3 in reverse array order
  perform public.assign_teacher_classes(v_teacher_id, array[v_class_3, v_class_1]);

  select count(*) into v_count
  from public.class_teachers
  where teacher_id = v_teacher_id;
  assert v_count = 2, 'Swapping class when at max capacity must succeed';

  assert exists(select 1 from public.class_teachers where teacher_id = v_teacher_id and class_id = v_class_3), 'Class 3 must be assigned';
  assert not exists(select 1 from public.class_teachers where teacher_id = v_teacher_id and class_id = v_class_2), 'Class 2 must be removed';

  -- 5. Fifth assignment: unassigning all classes (empty array)
  perform public.assign_teacher_classes(v_teacher_id, '{}'::uuid[]);
  select count(*) into v_count
  from public.class_teachers
  where teacher_id = v_teacher_id;
  assert v_count = 0, 'Unassigning all classes must succeed';

  raise notice 'Test 3 Passed: assign_teacher_classes dedupes, preserves assigned_at, supports re-saving & swapping.';
end $$;

-- ============================================================================
-- Test 4: assign_teacher_classes rejects more than 2 classes
-- ============================================================================
do $$
declare
  v_teacher_id uuid := '00000000-0000-0000-0000-000000000002';
  v_class_1 uuid := '11000000-0000-0000-0000-000000000001';
  v_class_2 uuid := '11000000-0000-0000-0000-000000000002';
  v_class_3 uuid := '11000000-0000-0000-0000-000000000003';
  v_caught boolean := false;
begin
  begin
    perform public.assign_teacher_classes(v_teacher_id, array[v_class_1, v_class_2, v_class_3]);
  exception when others then
    v_caught := true;
  end;

  assert v_caught, 'Should reject assignment of more than 2 classes';
  raise notice 'Test 4 Passed: assign_teacher_classes rejects > 2 classes.';
end $$;

-- ============================================================================
-- Test 5: Teacher cannot call assign_teacher_classes
-- ============================================================================
set local "request.jwt.claims" = '{"sub": "00000000-0000-0000-0000-000000000002", "role": "authenticated"}';

do $$
declare
  v_teacher_id uuid := '00000000-0000-0000-0000-000000000002';
  v_class_1 uuid := '11000000-0000-0000-0000-000000000001';
  v_caught boolean := false;
begin
  begin
    perform public.assign_teacher_classes(v_teacher_id, array[v_class_1]);
  exception when others then
    v_caught := true;
  end;

  assert v_caught, 'Teacher must be blocked from assign_teacher_classes';
  raise notice 'Test 5 Passed: Teacher is blocked from assign_teacher_classes.';
end $$;

-- ============================================================================
-- Test 6: Rejects assignment to non-teacher profile or non-existent profile
-- ============================================================================
set local "request.jwt.claims" = '{"sub": "00000000-0000-0000-0000-000000000001", "role": "authenticated"}';

do $$
declare
  v_admin_id uuid := '00000000-0000-0000-0000-000000000001';
  v_class_1 uuid := '11000000-0000-0000-0000-000000000001';
  v_caught boolean := false;
  v_msg text;
begin
  begin
    perform public.assign_teacher_classes(v_admin_id, array[v_class_1]);
  exception when others then
    v_caught := true;
    v_msg := sqlerrm;
  end;

  assert v_caught and v_msg like '%لا يملك صلاحية معلم%', 'Should reject assignment to non-teacher';
  raise notice 'Test 6 Passed: assign_teacher_classes rejects non-teacher profile.';
end $$;

-- ============================================================================
-- Test 7: Rejects non-existent class UUID
-- ============================================================================
do $$
declare
  v_teacher_id uuid := '00000000-0000-0000-0000-000000000002';
  v_bogus_class uuid := '99999999-9999-9999-9999-999999999999';
  v_caught boolean := false;
  v_msg text;
begin
  begin
    perform public.assign_teacher_classes(v_teacher_id, array[v_bogus_class]);
  exception when others then
    v_caught := true;
    v_msg := sqlerrm;
  end;

  assert v_caught and v_msg like '%غير موجودة في النظام%', 'Should reject non-existent class UUID';
  raise notice 'Test 7 Passed: assign_teacher_classes rejects non-existent class.';
end $$;

rollback;
