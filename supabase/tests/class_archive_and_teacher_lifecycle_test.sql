-- supabase/tests/class_archive_and_teacher_lifecycle_test.sql
-- Verification test suite for Migration 0022:
-- 1. When a class is archived (is_active = false), assigned teachers are freed from it.
-- 2. When a teacher is deactivated (is_active = false), their classes are freed and saved.
-- 3. When a teacher is reactivated (is_active = true), their active classes are restored.
-- 4. If a class was archived while the teacher was deactivated, it is NOT restored upon reactivation.

begin;

-- ============================================================================
-- 0. Fixtures Setup
-- ============================================================================
do $$
declare
  v_teacher_id uuid := '00000000-0000-0000-0000-000000000088';
  v_class_1 uuid := '12000000-0000-0000-0000-000000000001';
  v_class_2 uuid := '12000000-0000-0000-0000-000000000002';
begin
  insert into auth.users (id, email)
  values (v_teacher_id, 'lifecycle_teacher@school.local')
  on conflict (id) do nothing;

  insert into profiles (id, full_name, username, role, is_active)
  values (v_teacher_id, 'معلم دورة الحياة', 'teacher_lifecycle', 'teacher', true)
  on conflict (id) do update set is_active = true;

  insert into classes (id, name, level_order, is_active)
  values
    (v_class_1, 'حلقة دورة الحياة 1', 1, true),
    (v_class_2, 'حلقة دورة الحياة 2', 2, true)
  on conflict (id) do update set is_active = true;

  -- Assign both classes to teacher
  delete from class_teachers where teacher_id = v_teacher_id;
  insert into class_teachers (teacher_id, class_id)
  values
    (v_teacher_id, v_class_1),
    (v_teacher_id, v_class_2);
end $$;

-- ============================================================================
-- Test 1: Archiving a class frees the assigned teacher
-- ============================================================================
do $$
declare
  v_teacher_id uuid := '00000000-0000-0000-0000-000000000088';
  v_class_1 uuid := '12000000-0000-0000-0000-000000000001';
  v_assigned_count int;
begin
  -- Archive Class 1
  update public.classes
  set is_active = false
  where id = v_class_1;

  -- Verify Class 1 is no longer assigned to teacher
  select count(*) into v_assigned_count
  from public.class_teachers
  where class_id = v_class_1;

  assert v_assigned_count = 0, format('Expected Class 1 to have 0 teachers after archive, got %s', v_assigned_count);

  -- Teacher should still have Class 2
  select count(*) into v_assigned_count
  from public.class_teachers
  where teacher_id = v_teacher_id;

  assert v_assigned_count = 1, format('Expected teacher to have 1 class remaining, got %s', v_assigned_count);

  raise notice 'Test 1 Passed: Archiving a class frees its assigned teacher.';
end $$;

-- ============================================================================
-- Test 2: Deactivating a teacher frees their classes and stores them in suspended
-- ============================================================================
do $$
declare
  v_teacher_id uuid := '00000000-0000-0000-0000-000000000088';
  v_class_2 uuid := '12000000-0000-0000-0000-000000000002';
  v_assigned_count int;
  v_suspended_count int;
begin
  -- Deactivate Teacher
  update public.profiles
  set is_active = false
  where id = v_teacher_id;

  -- Verify teacher has 0 assigned classes in class_teachers
  select count(*) into v_assigned_count
  from public.class_teachers
  where teacher_id = v_teacher_id;

  assert v_assigned_count = 0, format('Expected deactivated teacher to have 0 active classes, got %s', v_assigned_count);

  -- Verify Class 2 has 0 teachers
  select count(*) into v_assigned_count
  from public.class_teachers
  where class_id = v_class_2;

  assert v_assigned_count = 0, format('Expected Class 2 to be freed from deactivated teacher, got %s', v_assigned_count);

  -- Verify Class 2 is preserved in teacher_suspended_classes
  select count(*) into v_suspended_count
  from public.teacher_suspended_classes
  where teacher_id = v_teacher_id and class_id = v_class_2;

  assert v_suspended_count = 1, format('Expected 1 class preserved in suspended, got %s', v_suspended_count);

  raise notice 'Test 2 Passed: Deactivating teacher frees classes and backs them up.';
end $$;

-- ============================================================================
-- Test 3: Reactivating teacher restores their active classes
-- ============================================================================
do $$
declare
  v_teacher_id uuid := '00000000-0000-0000-0000-000000000088';
  v_class_2 uuid := '12000000-0000-0000-0000-000000000002';
  v_assigned_count int;
  v_suspended_count int;
begin
  -- Reactivate Teacher
  update public.profiles
  set is_active = true
  where id = v_teacher_id;

  -- Verify Class 2 is restored to teacher
  select count(*) into v_assigned_count
  from public.class_teachers
  where teacher_id = v_teacher_id and class_id = v_class_2;

  assert v_assigned_count = 1, format('Expected Class 2 to be restored to teacher, got %s', v_assigned_count);

  -- Verify suspended table is cleaned up for this teacher
  select count(*) into v_suspended_count
  from public.teacher_suspended_classes
  where teacher_id = v_teacher_id;

  assert v_suspended_count = 0, format('Expected suspended queue to be cleared, got %s', v_suspended_count);

  raise notice 'Test 3 Passed: Reactivating teacher restores their assigned classes.';
end $$;

-- ============================================================================
-- Test 4: Classes archived while teacher was inactive are NOT restored
-- ============================================================================
do $$
declare
  v_teacher_id uuid := '00000000-0000-0000-0000-000000000088';
  v_class_2 uuid := '12000000-0000-0000-0000-000000000002';
  v_assigned_count int;
begin
  -- Deactivate teacher again
  update public.profiles
  set is_active = false
  where id = v_teacher_id;

  -- While teacher is inactive, Class 2 gets archived
  update public.classes
  set is_active = false
  where id = v_class_2;

  -- Reactivate teacher
  update public.profiles
  set is_active = true
  where id = v_teacher_id;

  -- Class 2 must NOT be restored because it is archived!
  select count(*) into v_assigned_count
  from public.class_teachers
  where teacher_id = v_teacher_id;

  assert v_assigned_count = 0, format('Expected 0 classes restored since Class 2 was archived, got %s', v_assigned_count);

  raise notice 'Test 4 Passed: Archived classes are not restored upon teacher reactivation.';
end $$;

rollback;
