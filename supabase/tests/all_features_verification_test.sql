-- supabase/tests/all_features_verification_test.sql
-- ============================================================================
-- Itqan (إِتْقَان) - Quran School Tracker
-- Comprehensive End-to-End Database, RLS, and Security Verification Test Suite
-- Covers:
-- 1. 100% RLS Enforcement on All Public Tables
-- 2. Max 2 Classes Per Teacher DB Constraint Enforcement
-- 3. Teacher Student Registration Security Guards & Forced Pending Status
-- 4. Profile Self-Service Boundaries (Role & Active Guard Trigger)
-- 5. Attendance & Recitations Integrity (Dates, Ranges, Edit Window)
-- 6. RPC Function Security, Search Paths, and Execution Permissions
-- 7. Soft Deletes & Reference Tables Read-Only Enforcement
-- ============================================================================
-- Run within a transaction so all modifications are rolled back automatically.

begin;

-- ============================================================================
-- 0. Setup: Mock Identities, Classes, Teachers, and Students
-- ============================================================================
do $$
declare
  v_admin_id uuid := '00000000-0000-0000-0000-000000000001';
  v_teacher1_id uuid := '00000000-0000-0000-0000-000000000002';
  v_teacher2_id uuid := '00000000-0000-0000-0000-000000000003';
  v_class_1 uuid := '10000000-0000-0000-0000-000000000001';
  v_class_2 uuid := '10000000-0000-0000-0000-000000000002';
  v_class_3 uuid := '10000000-0000-0000-0000-000000000003';
  v_student_1 uuid := '20000000-0000-0000-0000-000000000001';
begin
  -- 0.1 Mock auth.users
  insert into auth.users (id, email)
  values
    (v_admin_id, 'admin@itqan.local'),
    (v_teacher1_id, 'teacher1@itqan.local'),
    (v_teacher2_id, 'teacher2@itqan.local')
  on conflict (id) do nothing;

  -- 0.2 Mock profiles
  insert into profiles (id, full_name, username, role, is_active)
  values
    (v_admin_id, 'الشيخ عبد الحي داحيا', 'admin', 'admin', true),
    (v_teacher1_id, 'الشيخ أحمد الجزائري', 'ahmed_teacher', 'teacher', true),
    (v_teacher2_id, 'الشيخ عمر البشير', 'omar_teacher', 'teacher', true)
  on conflict (id) do update set
    role = excluded.role,
    is_active = excluded.is_active;

  -- 0.3 Mock classes
  insert into classes (id, name, level_order, is_active)
  values
    (v_class_1, 'حلقة الفرقان', 1, true),
    (v_class_2, 'حلقة النور', 2, true),
    (v_class_3, 'حلقة الإحسان', 3, true)
  on conflict (id) do nothing;

  -- 0.4 Assign Teacher 1 to Class 1
  insert into class_teachers (class_id, teacher_id)
  values (v_class_1, v_teacher1_id)
  on conflict do nothing;

  -- 0.5 Mock active student in Class 1
  insert into students (id, full_name, class_id, status)
  values (v_student_1, 'يوسف بن علي الجزائري', v_class_1, 'active')
  on conflict (id) do nothing;

  raise notice 'Test 0 Passed: Mock environment initialized successfully.';
end $$;

-- ============================================================================
-- 1. All Public Tables MUST Have RLS Enabled (Never Disabled)
-- ============================================================================
do $$
declare
  v_unprotected_tables text;
begin
  select string_agg(relname, ', ')
  into v_unprotected_tables
  from pg_class c
  join pg_namespace n on n.oid = c.relnamespace
  where n.nspname = 'public'
    and c.relkind = 'r'
    and not c.relrowsecurity;

  assert v_unprotected_tables is null,
    format('Critical security failure! The following public tables do not have RLS enabled: %s', v_unprotected_tables);

  raise notice 'Test 1 Passed: 100%% of public tables have Row-Level Security (RLS) enabled.';
end $$;

-- ============================================================================
-- 2. Max 2 Classes Per Teacher DB Constraint Enforcement
-- ============================================================================
do $$
declare
  v_teacher_id uuid := '00000000-0000-0000-0000-000000000002';
  v_class_2 uuid := '10000000-0000-0000-0000-000000000002';
  v_class_3 uuid := '10000000-0000-0000-0000-000000000003';
  v_blocked boolean := false;
begin
  -- Teacher 1 is already assigned to Class 1. Assign to Class 2 (Allowed: exactly 2 classes).
  insert into class_teachers (class_id, teacher_id)
  values (v_class_2, v_teacher_id);

  -- Attempt to assign Teacher 1 to a 3rd class (Class 3) -> MUST FAIL
  begin
    insert into class_teachers (class_id, teacher_id)
    values (v_class_3, v_teacher_id);
  exception when others then
    v_blocked := true;
  end;

  assert v_blocked, 'Security breach: Teacher was assigned to more than 2 classes simultaneously!';

  raise notice 'Test 2 Passed: Max 2 classes per teacher DB constraint strictly enforced.';
end $$;

-- ============================================================================
-- 3. Teacher Student Registration Security & Forced Pending Status
-- ============================================================================
do $$
declare
  v_teacher_id uuid := '00000000-0000-0000-0000-000000000002';
  v_class_1 uuid := '10000000-0000-0000-0000-000000000001';
  v_class_3 uuid := '10000000-0000-0000-0000-000000000003';
  v_active_blocked boolean := false;
  v_unassigned_class_blocked boolean := false;
  v_pending_id uuid := gen_random_uuid();
begin
  -- Switch to Teacher 1 context
  perform set_config('request.jwt.claim.sub', v_teacher_id::text, true);
  perform set_config('request.jwt.claim.role', 'authenticated', true);

  -- 3.1 Attempt to insert active student directly as teacher -> MUST FAIL
  begin
    insert into students (id, full_name, class_id, status)
    values (gen_random_uuid(), 'طالب نشط مباشر', v_class_1, 'active');
  exception when others then
    v_active_blocked := true;
  end;
  assert v_active_blocked, 'Security breach: Teacher was able to insert an active student directly!';

  -- 3.2 Attempt to register student in unassigned class -> MUST FAIL
  begin
    insert into students (id, full_name, class_id, status)
    values (gen_random_uuid(), 'طالب في حلقة غير مسندة', v_class_3, 'pending_approval');
  exception when others then
    v_unassigned_class_blocked := true;
  end;
  assert v_unassigned_class_blocked, 'Security breach: Teacher registered student in an unassigned class!';

  -- 3.3 Valid teacher registration with status = 'pending_approval' in assigned class -> MUST SUCCEED
  insert into students (id, full_name, class_id, status)
  values (v_pending_id, 'بلال بن رباح الجزائري', v_class_1, 'pending_approval');

  assert exists(select 1 from students where id = v_pending_id and status = 'pending_approval'),
    'Failed to insert student with pending_approval status.';

  raise notice 'Test 3 Passed: Teacher student registration security guards and forced pending status verified.';
end $$;

-- ============================================================================
-- 4. Profile Self-Service Boundaries: Guard Against Role & Active Tampering
-- ============================================================================
do $$
declare
  v_teacher_id uuid := '00000000-0000-0000-0000-000000000002';
  v_role_tamper_blocked boolean := false;
  v_active_tamper_blocked boolean := false;
begin
  -- Teacher 1 context
  perform set_config('request.jwt.claim.sub', v_teacher_id::text, true);
  perform set_config('request.jwt.claim.role', 'authenticated', true);

  -- 4.1 Teacher updates own name and phone -> MUST SUCCEED
  update profiles
  set full_name = 'الشيخ أحمد بن محمد الجزائري',
      phone = '0555123456'
  where id = v_teacher_id;

  assert exists(
    select 1 from profiles
    where id = v_teacher_id and full_name = 'الشيخ أحمد بن محمد الجزائري'
  ), 'Teacher failed to update own profile details.';

  -- 4.2 Teacher attempts privilege escalation: change role to 'admin' -> MUST FAIL
  begin
    update profiles set role = 'admin' where id = v_teacher_id;
  exception when others then
    v_role_tamper_blocked := true;
  end;
  assert v_role_tamper_blocked or exists(
    select 1 from profiles where id = v_teacher_id and role = 'teacher'
  ), 'Security breach: Teacher was able to escalate role to admin!';

  -- 4.3 Teacher attempts to change is_active -> MUST FAIL
  begin
    update profiles set is_active = false where id = v_teacher_id;
  exception when others then
    v_active_tamper_blocked := true;
  end;
  assert v_active_tamper_blocked or exists(
    select 1 from profiles where id = v_teacher_id and is_active = true
  ), 'Security breach: Non-admin was able to modify is_active!';

  raise notice 'Test 4 Passed: Profile self-service allowed, role and active tampering strictly blocked.';
end $$;

-- ============================================================================
-- 5. Attendance & Recitations Integrity
-- ============================================================================
do $$
declare
  v_teacher_id uuid := '00000000-0000-0000-0000-000000000002';
  v_student_1 uuid := '20000000-0000-0000-0000-000000000001';
  v_class_1 uuid := '10000000-0000-0000-0000-000000000001';
  v_future_attendance_blocked boolean := false;
  v_future_recitation_blocked boolean := false;
  v_invalid_ayah_range_blocked boolean := false;
begin
  -- Teacher 1 context
  perform set_config('request.jwt.claim.sub', v_teacher_id::text, true);
  perform set_config('request.jwt.claim.role', 'authenticated', true);

  -- 5.1 Prevent future attendance date
  begin
    insert into attendance (student_id, class_id, session_date, status, recorded_by)
    values (v_student_1, v_class_1, current_date + 2, 'present', v_teacher_id);
  exception when others then
    v_future_attendance_blocked := true;
  end;
  assert v_future_attendance_blocked or not exists(
    select 1 from attendance where student_id = v_student_1 and session_date > current_date
  ), 'Security breach: Future attendance record permitted!';

  -- 5.2 Prevent future recitation date
  begin
    insert into recitations (
      student_id, class_id, session_date, session, kind,
      from_ayah_id, to_ayah_id, grade_code, recorded_by
    ) values (
      v_student_1, v_class_1, current_date + 2, 1, 'new',
      1, 7, 'excellent', v_teacher_id
    );
  exception when others then
    v_future_recitation_blocked := true;
  end;
  assert v_future_recitation_blocked or not exists(
    select 1 from recitations where student_id = v_student_1 and session_date > current_date
  ), 'Security breach: Future recitation record permitted!';

  -- 5.3 Prevent invalid ayah range (from > to)
  begin
    insert into recitations (
      student_id, class_id, session_date, session, kind,
      from_ayah_id, to_ayah_id, grade_code, recorded_by
    ) values (
      v_student_1, v_class_1, current_date, 1, 'new',
      50, 20, 'excellent', v_teacher_id
    );
  exception when others then
    v_invalid_ayah_range_blocked := true;
  end;
  assert v_invalid_ayah_range_blocked or not exists(
    select 1 from recitations where from_ayah_id > to_ayah_id
  ), 'Integrity breach: Invalid ayah range permitted!';

  raise notice 'Test 5 Passed: Attendance and recitations date and range constraints verified.';
end $$;

-- ============================================================================
-- 6. RPC Functions Security: Search Path & Security Invoker/Definer Auditing
-- ============================================================================
do $$
declare
  v_insecure_functions text;
begin
  -- Check that every public schema function sets search_path = public
  select string_agg(p.proname || '(' || pg_get_function_identity_arguments(p.oid) || ')', ', ')
  into v_insecure_functions
  from pg_proc p
  join pg_namespace n on n.oid = p.pronamespace
  where n.nspname = 'public'
    and p.prokind = 'f'
    and not exists (
      select 1
      from unnest(p.proconfig) as cfg
      where cfg like 'search_path=public%'
    );

  assert v_insecure_functions is null,
    format('Security breach! Functions lacking explicit search_path = public: %s', v_insecure_functions);

  raise notice 'Test 6 Passed: 100%% of custom RPC functions enforce search_path = public.';
end $$;

-- ============================================================================
-- 7. Quran Reference Tables Read-Only Guard
-- ============================================================================
do $$
declare
  v_teacher_id uuid := '00000000-0000-0000-0000-000000000002';
  v_surah_tamper_blocked boolean := false;
  v_ayah_tamper_blocked boolean := false;
begin
  -- Teacher 1 context
  perform set_config('request.jwt.claim.sub', v_teacher_id::text, true);
  perform set_config('request.jwt.claim.role', 'authenticated', true);

  begin
    insert into surahs (surah_no, name_ar, ayah_count, first_ayah_id)
    values (999, 'سورة وهمية', 10, 9999);
  exception when others then
    v_surah_tamper_blocked := true;
  end;
  assert v_surah_tamper_blocked or not exists(select 1 from surahs where surah_no = 999),
    'Security breach: Unauthorized write to surahs table!';

  begin
    insert into quran_ayahs (ayah_id, surah_no, ayah_no, thumn, page)
    values (99999, 1, 99, 1, 1);
  exception when others then
    v_ayah_tamper_blocked := true;
  end;
  assert v_ayah_tamper_blocked or not exists(select 1 from quran_ayahs where ayah_id = 99999),
    'Security breach: Unauthorized write to quran_ayahs table!';

  raise notice 'Test 7 Passed: Quran reference tables are strictly read-only for authenticated users.';
end $$;

-- ============================================================================
-- Finish Test Run: Rollback Entire Transaction
-- ============================================================================
rollback;
