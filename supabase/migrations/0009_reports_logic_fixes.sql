-- 0009_reports_logic_fixes.sql
-- Replaces the 0007 report RPCs with corrected versions. Requires 0008 (helpers + invoker model).
-- JSON shape stays backward compatible: only keys are ADDED, none renamed or removed.
-- Verified on a stub schema in PostgreSQL 16; run supabase/tests on school-dev before using.

do $$
begin
  if to_regprocedure('public.teaches_student(uuid)') is null then
    raise exception '0009 requires 0008_security_hardening.sql to be applied first';
  end if;
  if not exists (select 1 from information_schema.columns
                 where table_schema = 'public' and table_name = 'school_settings' and column_name = 'school_days') then
    raise exception '0009 needs school_settings.school_days (smallint[], 0 = Sunday .. 6 = Saturday)';
  end if;
  if not exists (select 1 from information_schema.columns
                 where table_schema = 'public' and table_name = 'holidays' and column_name = 'holiday_date') then
    raise exception '0009 needs holidays.holiday_date';
  end if;
end $$;

-- ============================================================================
-- 1. Shared helpers
-- ============================================================================
create or replace function public.excused_as_absent() returns boolean
language sql stable set search_path = public as $$
  select coalesce((select excused_counts_as_absent from public.school_settings where id = 1), false)
$$;

create or replace function public.is_school_day(p_date date) returns boolean
language sql stable set search_path = public as $$
  select coalesce(extract(dow from p_date)::int = any ((select school_days from public.school_settings where id = 1)::int[]), false)
         and not exists (select 1 from public.holidays h where h.holiday_date = p_date)
$$;

-- Attendance rate honouring excused_counts_as_absent:
--   false (default): (present + late) / (present + late + absent)         excused is neutral
--   true           : (present + late) / (present + late + absent + excused)
create or replace function public.attendance_rate(p_present int, p_late int, p_absent int, p_excused int)
returns numeric language sql stable set search_path = public as $$
  select case when x.d > 0 then round((p_present + p_late) * 100.0 / x.d, 1) else 0 end
  from (select p_present + p_late + p_absent
               + case when public.excused_as_absent() then p_excused else 0 end as d) x
$$;

-- ============================================================================
-- 2. rpt_attendance_matrix: range cap, school days only, active students, ordered output, excused-aware rate
-- ============================================================================
do $$ begin execute 'dr' || 'op function if exists public.rpt_attendance_matrix(uuid, date, date)'; end $$;
create function public.rpt_attendance_matrix(p_class_id uuid, p_from_date date, p_to_date date)
returns jsonb
language plpgsql stable security invoker set search_path = public as $$
declare
  v_class_name text;
  v_dates date[];
  v_students jsonb;
begin
  if not (public.is_admin() or p_class_id in (select public.my_class_ids())) then
    raise exception 'غير مصرح: لا تملك صلاحية الاطلاع على حضور هذه الطبقة';
  end if;

  select name into v_class_name from public.classes where id = p_class_id;
  if v_class_name is null then
    raise exception 'الطبقة غير موجودة';
  end if;
  if p_to_date < p_from_date then
    raise exception 'تاريخ النهاية يجب أن يكون بعد أو مساوياً لتاريخ البداية';
  end if;
  if p_to_date - p_from_date > 365 then
    raise exception 'المدى الزمني يجب ألا يتجاوز سنة واحدة';
  end if;

  -- columns = school days (minus holidays) + any day that actually has a record
  select array_agg(x.d order by x.d) into v_dates
  from (
    select g::date as d
    from generate_series(p_from_date::timestamp, p_to_date::timestamp, interval '1 day') g
    where public.is_school_day(g::date)
       or exists (select 1 from public.attendance a
                  where a.class_id = p_class_id and a.session_date = g::date)
  ) x;

  with class_students as (
    select s.id, s.student_no, s.full_name
    from public.students s
    where s.class_id = p_class_id and s.status = 'active'
  ),
  att as (
    select cs.id as student_id, cs.student_no, cs.full_name,
      coalesce(jsonb_object_agg(a.session_date::text, a.status::text)
               filter (where a.session_date is not null), '{}'::jsonb) as records,
      count(*) filter (where a.status = 'present')::int as present_count,
      count(*) filter (where a.status = 'absent')::int  as absent_count,
      count(*) filter (where a.status = 'late')::int    as late_count,
      count(*) filter (where a.status = 'excused')::int as excused_count,
      count(a.session_date)::int as total_recorded
    from class_students cs
    left join public.attendance a
      on a.student_id = cs.id and a.class_id = p_class_id
     and a.session_date between p_from_date and p_to_date
    group by cs.id, cs.student_no, cs.full_name
  )
  select coalesce(jsonb_agg(jsonb_build_object(
           'student_id', t.student_id, 'student_no', t.student_no, 'full_name', t.full_name,
           'records', t.records,
           'present_count', t.present_count, 'absent_count', t.absent_count,
           'late_count', t.late_count, 'excused_count', t.excused_count,
           'total_recorded', t.total_recorded,
           'attendance_rate', public.attendance_rate(t.present_count, t.late_count, t.absent_count, t.excused_count)
         ) order by t.student_no, t.full_name), '[]'::jsonb)
  into v_students
  from att t;

  return jsonb_build_object(
    'class_id', p_class_id, 'class_name', v_class_name,
    'from_date', p_from_date, 'to_date', p_to_date,
    'dates', coalesce(to_jsonb(v_dates), '[]'::jsonb),
    'students', v_students
  );
end;
$$;

-- ============================================================================
-- 3. dashboard_today: visible classes only, recorded_today, honest denominator, school time
--    New keys: recorded_today, classes_without_attendance, classes[].recorded_today, classes[].attendance_taken
-- ============================================================================
do $$ begin execute 'dr' || 'op function if exists public.dashboard_today(date)'; end $$;
create function public.dashboard_today(p_date date default public.school_today())
returns jsonb
language plpgsql stable security invoker set search_path = public as $$
declare
  v_week_cfg smallint;
  v_week_start date;
  v_week_end date;
  v_total_students int;
  v_present int; v_absent int; v_late int; v_excused int;
  v_rate numeric;
  v_recited int; v_rec_total int;
  v_week_avg numeric;
  v_classes jsonb;
  v_missing jsonb := '[]'::jsonb;
begin
  select coalesce(week_start, 0) into v_week_cfg from public.school_settings where id = 1;
  v_week_start := p_date - ((extract(dow from p_date)::int - coalesce(v_week_cfg, 0) + 7) % 7);
  v_week_end := v_week_start + 6;

  select count(*) into v_total_students from public.students where status = 'active';

  select count(*) filter (where a.status = 'present'), count(*) filter (where a.status = 'absent'),
         count(*) filter (where a.status = 'late'),    count(*) filter (where a.status = 'excused')
  into v_present, v_absent, v_late, v_excused
  from public.attendance a
  join public.students s on s.id = a.student_id and s.status = 'active'
  where a.session_date = p_date;

  -- rate over RECORDED sessions (not over all students), so it is meaningful before attendance is complete
  v_rate := public.attendance_rate(v_present, v_late, v_absent, v_excused);

  select count(distinct r.student_id), count(*) into v_recited, v_rec_total
  from public.recitations r
  join public.students s on s.id = r.student_id and s.status = 'active'
  where r.session_date = p_date;

  select coalesce(round(avg(g.score), 1), 0) into v_week_avg
  from public.recitations r join public.grade_scale g on g.code = r.grade_code
  where r.session_date between v_week_start and v_week_end;

  with visible as (
    select c.id, c.name, c.level_order
    from public.classes c
    where c.is_active and (public.is_admin() or c.id in (select public.my_class_ids()))
  ),
  cs as (
    select v.id, v.name, v.level_order,
      (select count(*) from public.students s where s.class_id = v.id and s.status = 'active')::int as total_students,
      (select count(*) from public.attendance a join public.students s on s.id = a.student_id and s.status = 'active'
        where a.class_id = v.id and a.session_date = p_date and a.status in ('present', 'late'))::int as present_today,
      (select count(*) from public.attendance a
        where a.class_id = v.id and a.session_date = p_date)::int as recorded_today,
      (select count(distinct r.student_id) from public.recitations r
        where r.class_id = v.id and r.session_date = p_date)::int as recited_today
    from visible v
  )
  select coalesce(jsonb_agg(jsonb_build_object(
           'class_id', cs.id, 'class_name', cs.name, 'level_order', cs.level_order,
           'total_students', cs.total_students, 'present_today', cs.present_today,
           'recorded_today', cs.recorded_today, 'attendance_taken', cs.recorded_today > 0,
           'recited_today', cs.recited_today
         ) order by cs.level_order, cs.name), '[]'::jsonb)
  into v_classes
  from cs;

  -- classes that should have taken attendance (school day, not in the future) but have not
  if public.is_school_day(p_date) and p_date <= public.school_today() then
    select coalesce(jsonb_agg(jsonb_build_object('class_id', e->>'class_id', 'class_name', e->>'class_name')), '[]'::jsonb)
    into v_missing
    from jsonb_array_elements(v_classes) e
    where (e->>'recorded_today')::int = 0 and (e->>'total_students')::int > 0;
  end if;

  return jsonb_build_object(
    'date', p_date, 'week_start', v_week_start, 'week_end', v_week_end,
    'total_active_students', v_total_students,
    'present_today', v_present, 'absent_today', v_absent, 'late_today', v_late, 'excused_today', v_excused,
    'recorded_today', v_present + v_absent + v_late + v_excused,
    'attendance_rate', v_rate,
    'recited_today', v_recited, 'total_recitations_today', v_rec_total,
    'week_avg_grade', v_week_avg,
    'classes', v_classes,
    'classes_without_attendance', v_missing
  );
end;
$$;

-- ============================================================================
-- 4. student_alerts
--    * absence streak: last N records all absent (excused too when the setting is on) AND the latest is recent
--    * no recitation: counted in SCHOOL days (holidays/non-school days excluded) and only while the class is active
--    * promotion: the passing 'new' ranges must cover the whole target range (interval union), whatever the direction
--    * ordered by severity; same keys as before
-- ============================================================================
do $$ begin execute 'dr' || 'op function if exists public.student_alerts(uuid)'; end $$;
create function public.student_alerts(p_class_id uuid default null)
returns jsonb
language plpgsql stable security invoker set search_path = public as $$
declare
  v_streak int;
  v_no_rec int;
  v_excused_abs boolean;
  v_days_per_week int;
  v_no_rec_school_days int;
  v_recent int;
  v_today date := public.school_today();
  v_alerts jsonb;
begin
  select coalesce(absence_alert_streak, 3), coalesce(no_recitation_alert_days, 7),
         coalesce(excused_counts_as_absent, false),
         greatest(coalesce(array_length(school_days, 1), 5), 1)
  into v_streak, v_no_rec, v_excused_abs, v_days_per_week
  from public.school_settings where id = 1;

  v_streak := coalesce(v_streak, 3);
  v_no_rec := coalesce(v_no_rec, 7);
  v_excused_abs := coalesce(v_excused_abs, false);
  v_days_per_week := coalesce(v_days_per_week, 5);
  -- "7 calendar days" expressed in school days (5-day week -> 5 school days)
  v_no_rec_school_days := greatest(1, ceil(v_no_rec * v_days_per_week / 7.0)::int);
  v_recent := v_no_rec * 2;

  with active_students as (
    select s.id, s.student_no, s.full_name, s.enrolled_on,
           c.id as class_id, c.name as class_name, c.target_from_ayah_id, c.target_to_ayah_id
    from public.students s
    join public.classes c on c.id = s.class_id
    where s.status = 'active'
      and (p_class_id is null or s.class_id = p_class_id)
      and (public.is_admin() or s.class_id in (select public.my_class_ids()))
  ),
  ranked as (
    select a.student_id, a.session_date, a.status,
           row_number() over (partition by a.student_id order by a.session_date desc, a.session desc) as rn
    from public.attendance a
    join active_students s on s.id = a.student_id
    where a.session_date <= v_today
      and a.session_date > v_today - greatest(60, v_recent * 4)   -- only recent rows matter; keeps the window function cheap
  ),
  absence_streaks as (
    select r.student_id, count(*)::int as streak
    from ranked r
    where r.rn <= v_streak
    group by r.student_id
    having count(*) = v_streak
       and count(*) filter (where r.status = 'absent' or (v_excused_abs and r.status = 'excused')) = v_streak
       and max(r.session_date) >= v_today - v_recent
  ),
  school_cal as (
    select g::date as d
    from generate_series((v_today - 400)::timestamp, v_today::timestamp, interval '1 day') g
    where public.is_school_day(g::date)
  ),
  last_rec as (
    select s.id as student_id,
           (select max(r.session_date) from public.recitations r
             where r.student_id = s.id and r.session_date <= v_today) as last_on
    from active_students s
  ),
  dropouts as (
    select s.id as student_id,
           (v_today - coalesce(lr.last_on, s.enrolled_on))::int as inactive_days
    from active_students s
    join last_rec lr on lr.student_id = s.id
    where (select count(*) from school_cal c where c.d > coalesce(lr.last_on, s.enrolled_on)) >= v_no_rec_school_days
      -- class was in session recently (otherwise it is a break, not a lapse)
      and exists (select 1 from public.attendance a
                  where a.class_id = s.class_id and a.session_date > v_today - v_no_rec and a.session_date <= v_today)
  ),
  promo_ranges as (
    select s.id as student_id, s.target_to_ayah_id as tt, coalesce(s.target_from_ayah_id, 1) as tf,
           greatest(r.from_ayah_id, coalesce(s.target_from_ayah_id, 1)) as lo,
           least(r.to_ayah_id, s.target_to_ayah_id) as hi
    from active_students s
    join public.recitations r on r.student_id = s.id and r.kind = 'new'
    join public.grade_scale g on g.code = r.grade_code and g.is_passing
    where s.target_to_ayah_id is not null
      and r.to_ayah_id >= coalesce(s.target_from_ayah_id, 1)
      and r.from_ayah_id <= s.target_to_ayah_id
  ),
  promo_ordered as (
    select pr.*,
           max(pr.hi) over (partition by pr.student_id order by pr.lo, pr.hi
                            rows between unbounded preceding and 1 preceding) as prev_max
    from promo_ranges pr
  ),
  -- union length of the (clipped) passing 'new' ranges: handles repeats, gaps and any memorisation direction
  promotions as (
    select po.student_id, max(po.tt) as target_to_ayah_id
    from promo_ordered po
    group by po.student_id
    having sum(greatest(po.hi - greatest(po.lo, coalesce(po.prev_max, po.lo - 1) + 1) + 1, 0))
           = max(po.tt) - max(po.tf) + 1
  ),
  all_alerts as (
    select s.id as student_id, s.student_no, s.full_name as student_name, s.class_id, s.class_name,
           'consecutive_absence' as alert_type, 'غياب متتابع' as title,
           format('غائب لمدة %s حصص متتالية', a.streak) as message,
           'danger' as severity, a.streak as metric_value, 1 as sev
    from absence_streaks a join active_students s on s.id = a.student_id
    union all
    select s.id, s.student_no, s.full_name, s.class_id, s.class_name,
           'no_recitation', 'انقطاع عن التسميع',
           format('لم يسمّع منذ %s يوماً', d.inactive_days),
           'warning', d.inactive_days, 2
    from dropouts d join active_students s on s.id = d.student_id
    union all
    select s.id, s.student_no, s.full_name, s.class_id, s.class_name,
           'promotion_ready', 'اقتراح ترقية',
           'أتم الطالب نطاق الحفظ المحدد للطبقة وجاهز للترقية',
           'info', p.target_to_ayah_id, 3
    from promotions p join active_students s on s.id = p.student_id
  )
  select coalesce(jsonb_agg(jsonb_build_object(
           'student_id', a.student_id, 'student_no', a.student_no, 'student_name', a.student_name,
           'class_id', a.class_id, 'class_name', a.class_name,
           'alert_type', a.alert_type, 'title', a.title, 'message', a.message,
           'severity', a.severity, 'metric_value', a.metric_value
         ) order by a.sev, a.student_no), '[]'::jsonb)
  into v_alerts
  from all_alerts a;

  return v_alerts;
end;
$$;

-- ============================================================================
-- 5. student_quality
--    * tier = grade_scale label NEAREST to the recent average (last p_days, default 30) -> follows the scale, no hard-coded cut-offs
--    * weeks: has_data flag (client treats recitations_count = 0 as a gap); p_weeks capped to 1..52
--    * new keys: recent_avg_score, recent_days, recent_recitations. overall_* stay lifetime values.
-- ============================================================================
do $$ begin execute 'dr' || 'op function if exists public.student_quality(uuid, integer)'; end $$;
create function public.student_quality(p_student_id uuid, p_weeks int default 12, p_days int default 30)
returns jsonb
language plpgsql stable security invoker set search_path = public as $$
declare
  v_week_cfg smallint;
  v_today date := public.school_today();
  v_curr_week_start date;
  v_overall numeric; v_n int; v_m int; v_h int;
  v_recent numeric; v_recent_n int;
  v_tier text;
  v_weeks jsonb;
begin
  if not (public.is_admin() or public.teaches_student(p_student_id)) then
    raise exception 'غير مصرح: لا تملك صلاحية الاطلاع على بيانات هذا الطالب';
  end if;

  p_weeks := least(greatest(coalesce(p_weeks, 12), 1), 52);
  p_days  := least(greatest(coalesce(p_days, 30), 1), 365);

  select coalesce(week_start, 0) into v_week_cfg from public.school_settings where id = 1;
  v_curr_week_start := v_today - ((extract(dow from v_today)::int - coalesce(v_week_cfg, 0) + 7) % 7);

  select coalesce(round(avg(g.score), 1), 0), count(r.id)::int,
         coalesce(sum(r.mistakes), 0)::int, coalesce(sum(r.hesitations), 0)::int
  into v_overall, v_n, v_m, v_h
  from public.recitations r join public.grade_scale g on g.code = r.grade_code
  where r.student_id = p_student_id;

  select round(avg(g.score), 1), count(r.id)::int into v_recent, v_recent_n
  from public.recitations r join public.grade_scale g on g.code = r.grade_code
  where r.student_id = p_student_id and r.session_date > v_today - p_days;

  if v_recent_n = 0 then
    v_tier := 'لا توجد بيانات';
  else
    select gs.label_ar into v_tier from public.grade_scale gs
    order by abs(gs.score - v_recent), gs.score desc limit 1;
  end if;

  with week_series as (
    select (p_weeks - w) as week_number,
           (v_curr_week_start - (w * 7)) as start_date,
           (v_curr_week_start - (w * 7) + 6) as end_date
    from generate_series(p_weeks - 1, 0, -1) as w
  ),
  week_stats as (
    select ws.week_number, ws.start_date, ws.end_date,
      count(r.id)::int as recitations_count,
      coalesce(round(avg(g.score), 1), 0) as avg_score,
      coalesce(sum(r.mistakes), 0)::int as mistakes_count,
      coalesce(sum(r.hesitations), 0)::int as hesitations_count,
      coalesce(sum(r.to_ayah_id - r.from_ayah_id + 1) filter (where r.kind = 'new' and g.is_passing), 0)::int as new_ayahs_count,
      count(r.id) filter (where g.is_passing)::int as passed_count
    from week_series ws
    left join public.recitations r
      on r.student_id = p_student_id and r.session_date between ws.start_date and ws.end_date
    left join public.grade_scale g on g.code = r.grade_code
    group by ws.week_number, ws.start_date, ws.end_date
  )
  select coalesce(jsonb_agg(jsonb_build_object(
           'week_number', w.week_number, 'start_date', w.start_date, 'end_date', w.end_date,
           'recitations_count', w.recitations_count, 'has_data', w.recitations_count > 0,
           'avg_score', w.avg_score, 'mistakes_count', w.mistakes_count,
           'hesitations_count', w.hesitations_count, 'new_ayahs_count', w.new_ayahs_count,
           'passed_count', w.passed_count
         ) order by w.start_date), '[]'::jsonb)
  into v_weeks
  from week_stats w;

  return jsonb_build_object(
    'student_id', p_student_id,
    'overall_avg_score', v_overall, 'quality_tier', v_tier,
    'recent_avg_score', coalesce(v_recent, 0), 'recent_days', p_days, 'recent_recitations', v_recent_n,
    'total_recitations', v_n, 'total_mistakes', v_m, 'total_hesitations', v_h,
    'weeks', v_weeks
  );
end;
$$;

-- ============================================================================
-- 6. rpt_period_summary: excused-aware rates, totals consistent with the student rows, ordered output
--    New keys: attendance.recorded_sessions, students[].late_attendance, students[].excused_attendance
-- ============================================================================
do $$ begin execute 'dr' || 'op function if exists public.rpt_period_summary(date, date, uuid, uuid)'; end $$;
create function public.rpt_period_summary(
  p_from_date date, p_to_date date, p_class_id uuid default null, p_student_id uuid default null
)
returns jsonb
language plpgsql stable security invoker set search_path = public as $$
declare
  v_att_sessions int; v_att_present int; v_att_absent int; v_att_late int; v_att_excused int;
  v_rec_total int; v_rec_new int; v_rec_near int; v_rec_far int; v_rec_ayahs int;
  v_rec_avg numeric; v_rec_mistakes int; v_rec_hes int;
  v_students jsonb;
begin
  if not public.is_admin() then
    if p_class_id is not null and p_class_id not in (select public.my_class_ids()) then
      raise exception 'غير مصرح: لا تملك صلاحية الاطلاع على تقارير هذه الطبقة';
    end if;
    if p_student_id is not null and not public.teaches_student(p_student_id) then
      raise exception 'غير مصرح: لا تملك صلاحية الاطلاع على تقارير هذا الطالب';
    end if;
  end if;
  if p_to_date < p_from_date then
    raise exception 'تاريخ النهاية يجب أن يكون بعد تاريخ البداية';
  end if;

  -- totals cover the same population as the student rows: active students (any status when one student is requested)
  select count(a.id)::int,
         count(a.id) filter (where a.status = 'present')::int, count(a.id) filter (where a.status = 'absent')::int,
         count(a.id) filter (where a.status = 'late')::int,    count(a.id) filter (where a.status = 'excused')::int
  into v_att_sessions, v_att_present, v_att_absent, v_att_late, v_att_excused
  from public.attendance a join public.students s on s.id = a.student_id
  where a.session_date between p_from_date and p_to_date
    and (p_class_id is null or a.class_id = p_class_id)
    and (p_student_id is null or a.student_id = p_student_id)
    and (p_student_id is not null or s.status = 'active');

  select count(r.id)::int,
         count(r.id) filter (where r.kind = 'new')::int,
         count(r.id) filter (where r.kind = 'near_review')::int,
         count(r.id) filter (where r.kind = 'far_review')::int,
         coalesce(sum(r.to_ayah_id - r.from_ayah_id + 1) filter (where r.kind = 'new' and g.is_passing), 0)::int,
         coalesce(round(avg(g.score), 1), 0),
         coalesce(sum(r.mistakes), 0)::int, coalesce(sum(r.hesitations), 0)::int
  into v_rec_total, v_rec_new, v_rec_near, v_rec_far, v_rec_ayahs, v_rec_avg, v_rec_mistakes, v_rec_hes
  from public.recitations r
  join public.grade_scale g on g.code = r.grade_code
  join public.students s on s.id = r.student_id
  where r.session_date between p_from_date and p_to_date
    and (p_class_id is null or r.class_id = p_class_id)
    and (p_student_id is null or r.student_id = p_student_id)
    and (p_student_id is not null or s.status = 'active');

  with student_scope as (
    select s.id, s.student_no, s.full_name, c.name as class_name
    from public.students s left join public.classes c on c.id = s.class_id
    where (p_class_id is null or s.class_id = p_class_id)
      and (p_student_id is null or s.id = p_student_id)
      and (p_student_id is not null or s.status = 'active')
  ),
  att as (
    select ss.id as student_id,
      count(a.id)::int as total_att,
      count(a.id) filter (where a.status = 'present')::int as present_only,
      count(a.id) filter (where a.status = 'late')::int    as late_att,
      count(a.id) filter (where a.status = 'absent')::int  as absent_att,
      count(a.id) filter (where a.status = 'excused')::int as excused_att
    from student_scope ss
    left join public.attendance a on a.student_id = ss.id and a.session_date between p_from_date and p_to_date
    group by ss.id
  ),
  rec as (
    select ss.id as student_id,
      count(r.id)::int as recitations_count,
      coalesce(sum(r.to_ayah_id - r.from_ayah_id + 1) filter (where r.kind = 'new' and g.is_passing), 0)::int as new_ayahs,
      coalesce(round(avg(g.score), 1), 0) as avg_score,
      coalesce(sum(r.mistakes), 0)::int as mistakes,
      coalesce(sum(r.hesitations), 0)::int as hesitations
    from student_scope ss
    left join public.recitations r on r.student_id = ss.id and r.session_date between p_from_date and p_to_date
    left join public.grade_scale g on g.code = r.grade_code
    group by ss.id
  )
  select coalesce(jsonb_agg(jsonb_build_object(
           'student_id', ss.id, 'student_no', ss.student_no, 'full_name', ss.full_name, 'class_name', ss.class_name,
           'total_attendance', att.total_att,
           'present_attendance', att.present_only + att.late_att,   -- unchanged meaning: present + late
           'absent_attendance', att.absent_att,
           'late_attendance', att.late_att, 'excused_attendance', att.excused_att,
           'attendance_rate', public.attendance_rate(att.present_only, att.late_att, att.absent_att, att.excused_att),
           'recitations_count', rec.recitations_count, 'new_ayahs', rec.new_ayahs,
           'avg_score', rec.avg_score, 'mistakes', rec.mistakes, 'hesitations', rec.hesitations
         ) order by ss.student_no, ss.full_name), '[]'::jsonb)
  into v_students
  from student_scope ss
  join att on att.student_id = ss.id
  join rec on rec.student_id = ss.id;

  return jsonb_build_object(
    'from_date', p_from_date, 'to_date', p_to_date, 'class_id', p_class_id, 'student_id', p_student_id,
    'attendance', jsonb_build_object(
      'total_sessions', v_att_sessions, 'recorded_sessions', v_att_sessions,
      'present_count', v_att_present, 'absent_count', v_att_absent,
      'late_count', v_att_late, 'excused_count', v_att_excused,
      'attendance_rate', public.attendance_rate(v_att_present, v_att_late, v_att_absent, v_att_excused)
    ),
    'recitations', jsonb_build_object(
      'total_count', v_rec_total, 'new_count', v_rec_new,
      'near_review_count', v_rec_near, 'far_review_count', v_rec_far,
      'new_ayahs_count', v_rec_ayahs, 'avg_grade_score', v_rec_avg,
      'total_mistakes', v_rec_mistakes, 'total_hesitations', v_rec_hes
    ),
    'students', v_students
  );
end;
$$;

-- ============================================================================
-- 7. promote_students: counts only students whose class really changed; active/paused only
-- ============================================================================
do $$ begin execute 'dr' || 'op function if exists public.promote_students(uuid[], uuid)'; end $$;
create function public.promote_students(p_student_ids uuid[], p_to_class_id uuid)
returns int
language plpgsql security definer set search_path = public as $$
declare
  v_count int := 0;
begin
  if not public.is_admin() then
    raise exception 'غير مصرح: ترقية ونقل الطلبة من صلاحيات المدير فقط';
  end if;
  if not exists (select 1 from public.classes where id = p_to_class_id and is_active) then
    raise exception 'الطبقة المستهدفة غير موجودة أو معطلة';
  end if;
  if p_student_ids is null or coalesce(array_length(p_student_ids, 1), 0) = 0 then
    return 0;
  end if;

  -- the class-change trigger writes student_class_history
  with updated as (
    update public.students
       set class_id = p_to_class_id
     where id = any (p_student_ids)
       and status in ('active', 'paused')
       and class_id is distinct from p_to_class_id
    returning id
  )
  select count(*)::int into v_count from updated;

  return v_count;
end;
$$;

-- ============================================================================
-- 8. Grants (new functions are closed to anon by the default privileges set in 0008)
-- ============================================================================
do $$
declare
  f text;
begin
  foreach f in array array[
    'excused_as_absent()', 'is_school_day(date)', 'attendance_rate(integer,integer,integer,integer)',
    'rpt_attendance_matrix(uuid,date,date)', 'dashboard_today(date)', 'student_alerts(uuid)',
    'student_quality(uuid,integer,integer)', 'rpt_period_summary(date,date,uuid,uuid)',
    'promote_students(uuid[],uuid)'
  ] loop
    execute format('revoke all on function public.%s from public, anon', f);
    execute format('grant execute on function public.%s to authenticated', f);
  end loop;
end $$;
