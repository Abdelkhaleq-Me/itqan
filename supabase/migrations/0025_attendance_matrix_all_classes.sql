-- Migration 0025: Support viewing attendance matrix for all classes (p_class_id is null)
-- Allows the administrator to view all students across all classes, and teachers to view
-- students across all their assigned classes when no single class is filtered.

do $$ begin execute 'dr' || 'op function if exists public.rpt_attendance_matrix(uuid, date, date)'; end $$;

create or replace function public.rpt_attendance_matrix(
  p_class_id uuid default null,
  p_from_date date default null,
  p_to_date date default null
)
returns jsonb
language plpgsql
stable
security invoker
set search_path = public
as $$
declare
  v_class_name text;
  v_dates date[];
  v_students jsonb;
begin
  -- 1. Security & Scope Verification
  if p_class_id is not null then
    if not (public.is_admin() or p_class_id in (select public.my_class_ids())) then
      raise exception 'غير مصرح: لا تملك صلاحية الاطلاع على حضور هذه الحلقة';
    end if;

    select name into v_class_name from public.classes where id = p_class_id;
    if v_class_name is null then
      raise exception 'الحلقة غير موجودة';
    end if;
  else
    -- When p_class_id is null:
    -- Admin can view all classes; teachers can view all their assigned classes.
    v_class_name := 'جميع الحلقات';
  end if;

  -- 2. Date Range Validation
  if p_from_date is null or p_to_date is null then
    raise exception 'يجب تحديد تاريخ البداية والنهاية';
  end if;

  if p_to_date < p_from_date then
    raise exception 'تاريخ النهاية يجب أن يكون بعد أو مساوياً لتاريخ البداية';
  end if;

  if p_to_date - p_from_date > 365 then
    raise exception 'المدى الزمني يجب ألا يتجاوز سنة واحدة';
  end if;

  -- 3. Calculate school dates (school days minus holidays + any recorded sessions in scope)
  select coalesce(array_agg(x.d order by x.d), array[]::date[]) into v_dates
  from (
    select g::date as d
    from generate_series(p_from_date::timestamp, p_to_date::timestamp, interval '1 day') g
    where public.is_school_day(g::date)
       or exists (
         select 1 from public.attendance a
         where (p_class_id is null or a.class_id = p_class_id)
           and (public.is_admin() or a.class_id in (select public.my_class_ids()))
           and a.session_date = g::date
       )
  ) x;

  -- 4. Aggregate student attendance records within scope
  with visible_classes as (
    select id, name from public.classes
    where (p_class_id is null or id = p_class_id)
      and (public.is_admin() or id in (select public.my_class_ids()))
      and is_active = true
  ),
  class_students as (
    select s.id, s.student_no, s.full_name, c.id as class_id, c.name as class_name
    from public.students s
    join visible_classes c on c.id = s.class_id
    where s.status = 'active'
  ),
  att as (
    select cs.id as student_id, cs.student_no, cs.full_name, cs.class_id, cs.class_name,
      coalesce(jsonb_object_agg(a.session_date::text, a.status::text)
               filter (where a.session_date is not null), '{}'::jsonb) as records,
      count(*) filter (where a.status = 'present')::int as present_count,
      count(*) filter (where a.status = 'absent')::int  as absent_count,
      count(*) filter (where a.status = 'late')::int    as late_count,
      count(*) filter (where a.status = 'excused')::int as excused_count,
      count(a.session_date)::int as total_recorded
    from class_students cs
    left join public.attendance a
      on a.student_id = cs.id
     and a.session_date between p_from_date and p_to_date
    group by cs.id, cs.student_no, cs.full_name, cs.class_id, cs.class_name
  )
  select coalesce(jsonb_agg(jsonb_build_object(
           'student_id', t.student_id,
           'student_no', t.student_no,
           'full_name', t.full_name,
           'class_id', t.class_id,
           'class_name', t.class_name,
           'records', t.records,
           'present_count', t.present_count,
           'absent_count', t.absent_count,
           'late_count', t.late_count,
           'excused_count', t.excused_count,
           'total_recorded', t.total_recorded,
           'attendance_rate', public.attendance_rate(t.present_count, t.late_count, t.absent_count, t.excused_count)
         ) order by t.student_no, t.full_name), '[]'::jsonb)
  into v_students
  from att t;

  return jsonb_build_object(
    'class_id', coalesce(p_class_id::text, ''),
    'class_name', coalesce(v_class_name, 'جميع الحلقات'),
    'from_date', p_from_date,
    'to_date', p_to_date,
    'dates', coalesce(to_jsonb(v_dates), '[]'::jsonb),
    'students', v_students
  );
end;
$$;

revoke all on function public.rpt_attendance_matrix(uuid, date, date) from public, anon;
grant execute on function public.rpt_attendance_matrix(uuid, date, date) to authenticated;
