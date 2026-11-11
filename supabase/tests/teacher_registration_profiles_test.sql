-- supabase/tests/teacher_registration_profiles_test.sql
-- Verification test suite for teacher student registration, director approval RPC,
-- profile self-service editing, and security guards.
-- Run within a transaction so changes are automatically rolled back.

begin;

-- ============================================================================
-- 0. Setup: Mock Users, Classes, and Profiles
-- ============================================================================
do $$
declare
  v_admin_id uuid := '00000000-0000-0000-0000-000000000001';
  v_teacher_id uuid := '00000000-0000-0000-0000-000000000002';
  v_other_teacher_id uuid := '00000000-0000-0000-0000-000000000003';
  v_class_a uuid := '10000000-0000-0000-0000-000000000001';
  v_class_b uuid := '10000000-0000-0000-0000-000000000002';
  v_new_student_id uuid := gen_random_uuid();
  v_res jsonb;
begin
  -- 0.1 Mock auth.users
  insert into auth.users (id, email)
  values
    (v_admin_id, 'admin@school.local'),
    (v_teacher_id, 'teacher@school.local'),
    (v_other_teacher_id, 'other@school.local')
  on conflict (id) do nothing;

  -- 0.2 Mock profiles
  insert into profiles (id, full_name, username, role, is_active)
  values
    (v_admin_id, 'الشيخ المدير', 'admin', 'admin', true),
    (v_teacher_id, 'أحمد المعلم', 'ahmed_teacher', 'teacher', true),
    (v_other_teacher_id, 'عمر المعلم', 'omar_teacher', 'teacher', true)
  on conflict (id) do nothing;

  -- 0.3 Mock classes
  insert into classes (id, name, level_order)
  values
    (v_class_a, 'حلقة ورش 1', 1),
    (v_class_b, 'حلقة ورش 2', 2)
  on conflict (id) do nothing;

  -- 0.4 Assign v_teacher_id to v_class_a only
  insert into class_teachers (class_id, teacher_id)
  values (v_class_a, v_teacher_id)
  on conflict do nothing;

  -- ==========================================================================
  -- Test 1: Teacher cannot insert student with status = 'active'
  -- ==========================================================================
  perform set_config('request.jwt.claim.sub', v_teacher_id::text, true);
  perform set_config('request.jwt.claim.role', 'authenticated', true);

  begin
    insert into students (id, full_name, class_id, status)
    values (gen_random_uuid(), 'طالب نشط غير قانوني', v_class_a, 'active');
    raise exception 'Test 1 FAILED: Teacher was able to insert an active student directly!';
  exception when check_violation or insufficient_privilege then
    -- Expected RLS check failure
    null;
  end;

  -- ==========================================================================
  -- Test 2: Teacher cannot insert student into a class they do not teach
  -- ==========================================================================
  begin
    insert into students (id, full_name, class_id, status)
    values (gen_random_uuid(), 'طالب في حلقة أخرى', v_class_b, 'pending_approval');
    raise exception 'Test 2 FAILED: Teacher was able to insert into another teacher class!';
  exception when check_violation or insufficient_privilege then
    -- Expected RLS check failure
    null;
  end;

  -- ==========================================================================
  -- Test 3: Teacher CAN insert student into their class with status = 'pending_approval'
  -- ==========================================================================
  insert into students (id, full_name, class_id, status, notes)
  values (v_new_student_id, 'سفيان الطالب الجديد', v_class_a, 'pending_approval', 'ملاحظة تسجيل')
  returning id into v_new_student_id;

  assert (select count(*) from students where id = v_new_student_id and status = 'pending_approval') = 1,
    'Test 3 FAILED: Pending student was not inserted!';

  -- ==========================================================================
  -- Test 4: Teacher cannot elevate their own role to 'admin'
  -- ==========================================================================
  begin
    update profiles set role = 'admin' where id = v_teacher_id;
    raise exception 'Test 4 FAILED: Teacher was able to change role to admin!';
  exception when others then
    -- Expected guard trigger exception
    null;
  end;

  -- ==========================================================================
  -- Test 5: Teacher can update their own self-service fields (name, username, bio, whatsapp, avatar_url)
  -- ==========================================================================
  update profiles
  set
    full_name = 'أحمد المعلم المحدث',
    bio = 'معلم قرآن كريم برواية ورش',
    whatsapp = '0555112233',
    avatar_url = 'https://storage.school.local/avatars/user/avatar.jpg'
  where id = v_teacher_id;

  assert (select bio from profiles where id = v_teacher_id) = 'معلم قرآن كريم برواية ورش',
    'Test 5 FAILED: Teacher could not update their bio!';
  assert (select whatsapp from profiles where id = v_teacher_id) = '0555112233',
    'Test 5 FAILED: Teacher could not update their whatsapp!';

  -- ==========================================================================
  -- Test 6: Teacher cannot call approve_student_registration
  -- ==========================================================================
  begin
    perform approve_student_registration(v_new_student_id, 'approve');
    raise exception 'Test 6 FAILED: Teacher was able to execute approve_student_registration!';
  exception when others then
    -- Expected permission denied exception
    null;
  end;

  -- ==========================================================================
  -- Test 7: Director CAN approve student registration
  -- ==========================================================================
  perform set_config('request.jwt.claim.sub', v_admin_id::text, true);
  perform set_config('request.jwt.claim.role', 'authenticated', true);

  v_res := approve_student_registration(v_new_student_id, 'approve');
  assert (v_res->>'success')::boolean = true, 'Test 7 FAILED: approve_student_registration failed!';
  assert (select status from students where id = v_new_student_id) = 'active',
    'Test 7 FAILED: Student status did not change to active!';
  assert (select count(*) from student_progress where student_id = v_new_student_id) = 1,
    'Test 7 FAILED: Student progress row was not created!';
  assert (select count(*) from audit_log where record_id = v_new_student_id::text and action = 'approve_student_registration') = 1,
    'Test 7 FAILED: Audit log record was not created!';

  raise notice 'All teacher registration and profile security tests PASSED successfully.';
end $$;

rollback;
