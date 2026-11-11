-- 0011_settings_and_audit_rpcs.sql
-- RPCs for teacher activity report, audit log inspection, and automatic audit triggers.

-- ============================================================================
-- 1. rpt_teachers_activity(p_from date, p_to date)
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
    raise exception 'Access denied';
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

-- ============================================================================
-- 2. get_audit_logs(p_limit, p_offset, p_table, p_from, p_to)
-- ============================================================================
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
    raise exception 'Access denied';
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

-- ============================================================================
-- 3. Automatic Audit Logging Triggers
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
    v_rec_id := old.id::text;
    v_old := to_jsonb(old);
  elsif tg_op = 'UPDATE' then
    v_rec_id := new.id::text;
    v_old := to_jsonb(old);
    v_new := to_jsonb(new);
  elsif tg_op = 'INSERT' then
    v_rec_id := new.id::text;
    v_new := to_jsonb(new);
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

-- Attach audit trigger on key tables for UPDATE and DELETE
do $$
declare
  tbl text;
  tables text[] := array['attendance', 'recitations', 'students', 'classes'];
begin
  foreach tbl in array tables loop
    execute format('drop trigger if exists trg_audit_%I on public.%I', tbl, tbl);
    execute format('create trigger trg_audit_%I after update or delete on public.%I for each row execute function public.fn_audit_log_change()', tbl, tbl);
  end loop;
end;
$$;
