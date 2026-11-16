-- 0020_fix_class_assignments_resave_and_validation.sql
-- 1. Upgrades fn_limit_teacher_classes trigger function so that re-inserting or updating
--    an already assigned class does not count against the 2-class limit.
-- 2. Hardens public.assign_teacher_classes RPC:
--    - Verifies teacher exists and has 'teacher' role with clear Arabic error.
--    - Verifies all requested class IDs exist in the classes table.
--    - Inserts only classes that are NOT ALREADY assigned, preserving assigned_at
--      and preventing spurious BEFORE INSERT trigger firings on existing assignments.
--    - Gracefully handles empty array (unassigning all classes).

-- ============================================================================
-- 1. Upgrade fn_limit_teacher_classes Trigger Function
-- ============================================================================
create or replace function public.fn_limit_teacher_classes() returns trigger as $$
begin
  -- Exclude the current class_id so re-saving or idempotently inserting the same class
  -- does not count itself against the 2-class limit.
  if (select count(*) from public.class_teachers
      where teacher_id = NEW.teacher_id
        and class_id != NEW.class_id) >= 2 then
    raise exception 'لا يمكن للمعلم أن يتولى أكثر من طبقتين في نفس الوقت';
  end if;
  return NEW;
end;
$$ language plpgsql;

-- ============================================================================
-- 2. Hardened Atomic assign_teacher_classes RPC
-- ============================================================================
create or replace function public.assign_teacher_classes(
  p_teacher_id uuid,
  p_class_ids uuid[]
)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_clean_ids uuid[];
  v_input_distinct_count int;
  v_found_count int;
begin
  -- 1. Authorization: admin only
  if not public.is_admin() then
    raise exception 'غير مصرح: تعيين الحلقات للمعلمين من صلاحيات المدير فقط';
  end if;

  -- 2. Teacher existence and role validation
  if not exists (
    select 1 from public.profiles
    where id = p_teacher_id and role = 'teacher'
  ) then
    raise exception 'المعلم المحدد غير موجود أو لا يملك صلاحية معلم';
  end if;

  -- 3. Extract and deduplicate non-null class IDs
  select coalesce(array_agg(distinct cid), '{}'::uuid[])
  into v_clean_ids
  from unnest(coalesce(p_class_ids, '{}'::uuid[])) as cid
  where cid is not null;

  v_input_distinct_count := coalesce(array_length(v_clean_ids, 1), 0);

  -- 4. Verify max 2 classes limit
  if v_input_distinct_count > 2 then
    raise exception 'لا يمكن للمعلم أن يتولى أكثر من طبقتين في نفس الوقت';
  end if;

  -- 5. Verify all requested classes exist in classes table
  if v_input_distinct_count > 0 then
    select count(*)
    into v_found_count
    from public.classes
    where id = any(v_clean_ids);

    if v_found_count < v_input_distinct_count then
      raise exception 'إحدى الحلقات المحددة غير موجودة في النظام';
    end if;
  end if;

  -- 6. Delete classes that are no longer assigned to this teacher
  delete from public.class_teachers
  where teacher_id = p_teacher_id
    and not (class_id = any(v_clean_ids));

  -- 7. Insert ONLY newly assigned classes that are not already present.
  -- This preserves the original assigned_at timestamp for continuing classes
  -- and avoids invoking the BEFORE INSERT trigger on already assigned rows.
  if v_input_distinct_count > 0 then
    insert into public.class_teachers (teacher_id, class_id)
    select p_teacher_id, cid
    from unnest(v_clean_ids) as cid
    where not exists (
      select 1 from public.class_teachers ct
      where ct.teacher_id = p_teacher_id and ct.class_id = cid
    );
  end if;
end;
$$;

revoke all on function public.assign_teacher_classes(uuid, uuid[]) from public, anon;
grant execute on function public.assign_teacher_classes(uuid, uuid[]) to authenticated;
