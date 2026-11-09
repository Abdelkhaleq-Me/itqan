-- 0005_functions.sql
-- PostgreSQL functions for summaries, reports, and memorization ranges

-- 1. Class attendance summary for a specific date
create or replace function get_class_attendance_summary(p_class_id uuid, p_date date)
returns jsonb as $$
declare
  v_total int;
  v_present int;
  v_absent int;
  v_late int;
  v_excused int;
begin
  select count(*) into v_total
  from students
  where class_id = p_class_id and status = 'active';

  select
    coalesce(count(*) filter (where a.status = 'present'), 0),
    coalesce(count(*) filter (where a.status = 'absent'), 0),
    coalesce(count(*) filter (where a.status = 'late'), 0),
    coalesce(count(*) filter (where a.status = 'excused'), 0)
  into v_present, v_absent, v_late, v_excused
  from attendance a
  where a.class_id = p_class_id and a.session_date = p_date;

  return jsonb_build_object(
    'total', v_total,
    'present', v_present,
    'absent', v_absent,
    'late', v_late,
    'excused', v_excused
  );
end;
$$ language plpgsql security definer stable;

-- 2. Student memorization ranges (contiguous ayah intervals for heatmap)
create or replace function get_student_memorization_range(p_student_id uuid)
returns jsonb as $$
declare
  v_ranges jsonb;
begin
  with passing_ayahs as (
    select distinct a as ayah_id
    from recitations r
    join grade_scale g on r.grade_code = g.code
    cross join generate_series(r.from_ayah_id, r.to_ayah_id) as a
    where r.student_id = p_student_id
      and r.kind = 'new'
      and g.is_passing = true
  ),
  grouped as (
    select
      ayah_id,
      ayah_id - row_number() over (order by ayah_id) as grp
    from passing_ayahs
  ),
  ranges as (
    select min(ayah_id) as from_ayah_id, max(ayah_id) as to_ayah_id
    from grouped
    group by grp
    order by from_ayah_id
  )
  select coalesce(jsonb_agg(jsonb_build_object('from', from_ayah_id, 'to', to_ayah_id)), '[]'::jsonb)
  into v_ranges
  from ranges;

  return v_ranges;
end;
$$ language plpgsql security definer stable;

-- 3. Daily school-wide summary
create or replace function get_daily_summary(p_date date)
returns jsonb as $$
declare
  v_total_students int;
  v_present_count int;
  v_recited_count int;
  v_avg_grade_score numeric;
begin
  -- Total active students
  select count(*) into v_total_students
  from students
  where status = 'active';

  -- Present attendance on date
  select count(*) into v_present_count
  from attendance
  where session_date = p_date and status = 'present';

  -- Distinct students who recited on date
  select count(distinct student_id) into v_recited_count
  from recitations
  where session_date = p_date;

  -- Average grade score from recitations on date
  select round(avg(g.score), 1) into v_avg_grade_score
  from recitations r
  join grade_scale g on r.grade_code = g.code
  where r.session_date = p_date;

  return jsonb_build_object(
    'total_students', v_total_students,
    'present_count', v_present_count,
    'recited_count', v_recited_count,
    'avg_grade_score', coalesce(v_avg_grade_score, 0)
  );
end;
$$ language plpgsql security definer stable;
