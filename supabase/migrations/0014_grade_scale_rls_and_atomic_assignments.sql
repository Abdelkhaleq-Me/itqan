-- 0014_grade_scale_rls_and_atomic_assignments.sql
-- 1. Adds admin UPDATE policy on grade_scale table with InitPlan optimization.
-- 2. Upgrades fn_audit_log_change to safely extract record identifiers from jsonb (id or code)
--    and attaches audit trigger to public.grade_scale.
-- 3. Adds atomic assign_teacher_classes RPC with deduplication, max 2 classes check,
--    and conflict-safe insertion preserving historical assigned_at.
-- 4. Standardizes error messages in rpt_teachers_activity and get_audit_logs to Arabic.

-- ============================================================================
-- 1. Admin UPDATE Policy on grade_scale
-- ============================================================================
do $$ begin
  execute 'drop policy if exists grade_scale_update_admin on public.grade_scale';
end $$;

create policy grade_scale_update_admin
  on public.grade_scale for update
  to authenticated
  using ((select public.is_admin()))
  with check ((select public.is_admin()));

-- ============================================================================
-- 2. Safe Record Identifier Extraction in fn_audit_log_change & grade_scale Audit Trigger
-- ============================================================================
create or replace function public.fn_audit_log_change()
returns trigger
language plpgsql security definer set search_path = public as $$
declare
  v_rec_id text;
  v_old jsonb := null;
  v_new jsonb := null;
begin
  if tg_op = 'DELETE' then
    v_old := to_jsonb(old);
    v_rec_id := coalesce(v_old->>'id', v_old->>'code', 'unknown');
  elsif tg_op = 'UPDATE' then
    v_old := to_jsonb(old);
    v_new := to_jsonb(new);
    v_rec_id := coalesce(v_new->>'id', v_new->>'code', 'unknown');
  elsif tg_op = 'INSERT' then
    v_new := to_jsonb(new);
    v_rec_id := coalesce(v_new->>'id', v_new->>'code', 'unknown');
  end if;

  insert into public.audit_log (
    actor_id,
    action,
    table_name,
    record_id,
    old_data,
    new_data,
    at
  ) values (
    auth.uid(),
    tg_op,
    tg_table_name,
    v_rec_id,
    v_old,
    v_new,
    now()
  );

  return coalesce(new, old);
end;
$$;

revoke all on function public.fn_audit_log_change() from public, anon, authenticated;

drop trigger if exists trg_audit_grade_scale on public.grade_scale;
create trigger trg_audit_grade_scale
  after update or delete on public.grade_scale
  for each row execute function public.fn_audit_log_change();

-- ============================================================================
-- 3. Atomic assign_teacher_classes RPC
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
begin
  if not public.is_admin() then
    raise exception 'غير مصرح: تعيين الحلقات للمعلمين من صلاحيات المدير فقط';
  end if;

  select coalesce(array_agg(distinct cid), '{}'::uuid[])
  into v_clean_ids
  from unnest(coalesce(p_class_ids, '{}'::uuid[])) as cid
  where cid is not null;

  if coalesce(array_length(v_clean_ids, 1), 0) > 2 then
    raise exception 'لا يمكن للمعلم أن يتولى أكثر من طبقتين في نفس الوقت';
  end if;

  -- Delete classes that are no longer assigned to this teacher
  delete from public.class_teachers
  where teacher_id = p_teacher_id
    and not (class_id = any(v_clean_ids));

  -- Insert newly assigned classes preserving assigned_at for already assigned ones
  if coalesce(array_length(v_clean_ids, 1), 0) > 0 then
    insert into public.class_teachers (teacher_id, class_id)
    select p_teacher_id, unnest(v_clean_ids)
    on conflict (class_id, teacher_id) do nothing;
  end if;
end;
$$;

revoke all on function public.assign_teacher_classes(uuid, uuid[]) from public, anon;
grant execute on function public.assign_teacher_classes(uuid, uuid[]) to authenticated;

-- ============================================================================
-- 4. Standardize RPC Error Messages to Arabic
-- ============================================================================
create or replace function public.rpt_teachers_activity(p_from date, p_to date)
returns table (
  teacher_id uuid,
  full_name text,
  assigned_classes text[],
  days_attendance_recorded int,
  recitations_recorded int,
  last_active_date date
)
language plpgsql stable security definer set search_path = public as $$
begin
  -- Caller must be an active admin
  if not public.is_admin() then
    raise exception 'غير مصرح: هذه العملية خاصة بالمدير فقط';
  end if;

  return query
  with teacher_profiles as (
    select p.id, p.full_name
    from public.profiles p
    where p.role = 'teacher' and p.is_active = true
  ),
  teacher_classes as (
    select
      ct.teacher_id,
      coalesce(array_agg(c.name order by c.level_order), '{}'::text[]) as classes_list
    from public.class_teachers ct
    join public.classes c on c.id = ct.class_id
    group by ct.teacher_id
  ),
  attendance_agg as (
    select
      a.recorded_by as teacher_id,
      count(distinct a.session_date)::int as days_recorded,
      max(a.session_date) as max_date
    from public.attendance a
    where a.session_date between p_from and p_to
      and a.recorded_by is not null
    group by a.recorded_by
  ),
  recitations_agg as (
    select
      r.recorded_by as teacher_id,
      count(*)::int as total_recitations,
      max(r.session_date) as max_date
    from public.recitations r
    where r.session_date between p_from and p_to
      and r.recorded_by is not null
    group by r.recorded_by
  )
  select
    tp.id as teacher_id,
    tp.full_name,
    coalesce(tc.classes_list, '{}'::text[]) as assigned_classes,
    coalesce(att.days_recorded, 0)::int as days_attendance_recorded,
    coalesce(rec.total_recitations, 0)::int as recitations_recorded,
    case
      when att.max_date is null then rec.max_date
      when rec.max_date is null then att.max_date
      else greatest(att.max_date, rec.max_date)
    end as last_active_date
  from teacher_profiles tp
  left join teacher_classes tc on tc.teacher_id = tp.id
  left join attendance_agg att on att.teacher_id = tp.id
  left join recitations_agg rec on rec.teacher_id = tp.id
  order by tp.full_name asc;
end;
$$;

revoke all on function public.rpt_teachers_activity(date, date) from public, anon;
grant execute on function public.rpt_teachers_activity(date, date) to authenticated;

create or replace function public.get_audit_logs(
  p_limit int default 20,
  p_offset int default 0,
  p_table text default null,
  p_from date default null,
  p_to date default null
)
returns table (
  id bigint,
  actor_id uuid,
  actor_name text,
  action text,
  table_name text,
  record_id text,
  old_data jsonb,
  new_data jsonb,
  at timestamptz
)
language plpgsql stable security definer set search_path = public as $$
begin
  -- Caller must be an active admin
  if not public.is_admin() then
    raise exception 'غير مصرح: هذه العملية خاصة بالمدير فقط';
  end if;

  return query
  select
    al.id,
    al.actor_id,
    coalesce(p.full_name, 'النظام / غير محدد') as actor_name,
    al.action,
    al.table_name,
    al.record_id,
    al.old_data,
    al.new_data,
    al.at
  from public.audit_log al
  left join public.profiles p on p.id = al.actor_id
  where (p_table is null or al.table_name = p_table)
    and (p_from is null or (al.at at time zone 'Africa/Algiers')::date >= p_from)
    and (p_to is null or (al.at at time zone 'Africa/Algiers')::date <= p_to)
  order by al.at desc
  limit coalesce(p_limit, 20)
  offset coalesce(p_offset, 0);
end;
$$;

revoke all on function public.get_audit_logs(int, int, text, date, date) from public, anon;
grant execute on function public.get_audit_logs(int, int, text, date, date) to authenticated;
