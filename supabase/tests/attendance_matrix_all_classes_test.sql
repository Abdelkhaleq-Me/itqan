-- Test for Migration 0025: rpt_attendance_matrix all classes support
begin;

do $$
declare
  v_admin_id uuid := '00000000-0000-0000-0000-000000000001';
  v_class1_id uuid := '11000000-0000-0000-0000-000000000001';
  v_res jsonb;
  v_dates_count int;
  v_students_count int;
begin
  -- Run as admin
  perform set_config('request.jwt.claims', json_build_object('sub', v_admin_id, 'role', 'authenticated')::text, true);

  -- Test 1: Query single class (specific class_id)
  v_res := rpt_attendance_matrix(
    p_class_id := v_class1_id,
    p_from_date := '2026-11-08'::date,
    p_to_date := '2026-11-10'::date
  );

  assert (v_res->>'class_id') = v_class1_id::text, 'Test 1 Failed: incorrect class_id';
  assert (v_res->>'class_name') is not null and (v_res->>'class_name') != '', 'Test 1 Failed: empty class_name';
  raise notice 'Test 1 Passed: specific class matrix returned successfully.';

  -- Test 2: Query all classes (p_class_id is null)
  v_res := rpt_attendance_matrix(
    p_class_id := null,
    p_from_date := '2026-11-08'::date,
    p_to_date := '2026-11-10'::date
  );

  assert (v_res->>'class_id') = '', 'Test 2 Failed: expected empty class_id for all classes';
  assert (v_res->>'class_name') = 'جميع الحلقات', 'Test 2 Failed: expected class_name to be جميع الحلقات';
  assert jsonb_typeof(v_res->'students') = 'array', 'Test 2 Failed: students should be an array';
  raise notice 'Test 2 Passed: all classes matrix returned successfully.';

end;
$$;

rollback;
