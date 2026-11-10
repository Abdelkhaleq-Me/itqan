-- 0007_reports_and_dashboard_rpcs.sql
-- Missing RPCs for reports, dynamic dashboard, student alerts, quality tracking, and promotion.

-- ============================================================================
-- 1. rpt_attendance_matrix: Attendance matrix for a class over a date range
-- ============================================================================
create or replace function rpt_attendance_matrix(
  p_class_id uuid,
  p_from_date date,
  p_to_date date
)
returns jsonb as $$
declare
  v_class_name text;
  v_dates date[];
  v_students jsonb;
begin
  -- Authorization check: admin or assigned teacher
  if not (is_admin() or p_class_id in (select my_class_ids())) then
    raise exception 'غير مصرح: لا تملك صلاحية الاطلاع على حضور هذه الطبقة';
  end if;

  select name into v_class_name from classes where id = p_class_id;
  if v_class_name is null then
    raise exception 'الطبقة غير موجودة';
  end if;

  if p_to_date < p_from_date then
    raise exception 'تاريخ النهاية يجب أن يكون بعد أو مساوياً لتاريخ البداية';
  end if;

  -- Generate array of all dates in the range
  select array_agg(d::date order by d)
  into v_dates
  from generate_series(p_from_date, p_to_date, interval '1 day') as d;

  -- Build per-student attendance map and totals
  with class_students as (
    select id, student_no, full_name
    from students
    where class_id = p_class_id
    order by student_no asc, full_name asc
  ),
  att_records as (
    select
      a.student_id,
      a.session_date,
      a.status
    from attendance a
    where a.class_id = p_class_id
      and a.session_date between p_from_date and p_to_date
  ),
  student_att as (
    select
      cs.id as student_id,
      cs.student_no,
      cs.full_name,
      coalesce(
        jsonb_object_agg(
          ar.session_date::text,
          ar.status::text
        ) filter (where ar.session_date is not null),
        '{}'::jsonb
      ) as records,
      count(*) filter (where ar.status = 'present')::int as present_count,
      count(*) filter (where ar.status = 'absent')::int as absent_count,
      count(*) filter (where ar.status = 'late')::int as late_count,
      count(*) filter (where ar.status = 'excused')::int as excused_count,
      count(ar.session_date)::int as total_recorded
    from class_students cs
    left join att_records ar on cs.id = ar.student_id
    group by cs.id, cs.student_no, cs.full_name
    order by cs.student_no asc, cs.full_name asc
  )
  select coalesce(
    jsonb_agg(
      jsonb_build_object(
        'student_id', sa.student_id,
        'student_no', sa.student_no,
        'full_name', sa.full_name,
        'records', sa.records,
        'present_count', sa.present_count,
        'absent_count', sa.absent_count,
        'late_count', sa.late_count,
        'excused_count', sa.excused_count,
        'total_recorded', sa.total_recorded,
        'attendance_rate', case
          when sa.total_recorded > 0 then
            round(((sa.present_count + sa.late_count)::numeric / sa.total_recorded::numeric) * 100, 1)
          else 0
        end
      )
    ),
    '[]'::jsonb
  )
  into v_students
  from student_att sa;

  return jsonb_build_object(
    'class_id', p_class_id,
    'class_name', v_class_name,
    'from_date', p_from_date,
    'to_date', p_to_date,
    'dates', coalesce(to_jsonb(v_dates), '[]'::jsonb),
    'students', v_students
  );
end;
$$ language plpgsql security definer stable;

-- ============================================================================
-- 2. dashboard_today: School-wide and class-level KPIs for today
-- ============================================================================
create or replace function dashboard_today(p_date date default current_date)
returns jsonb as $$
declare
  v_week_start_cfg smallint;
  v_week_start date;
  v_week_end date;
  v_total_students int := 0;
  v_present_today int := 0;
  v_absent_today int := 0;
  v_late_today int := 0;
  v_excused_today int := 0;
  v_attendance_rate numeric := 0;
  v_recited_today int := 0;
  v_total_recitations_today int := 0;
  v_week_avg_grade numeric := 0;
  v_classes jsonb;
begin
  -- 1. Read week_start configuration (0 = Sunday, 1 = Monday, ..., 6 = Saturday)
  select coalesce(week_start, 0) into v_week_start_cfg
  from school_settings
  where id = 1;

  -- 2. Calculate week boundary for p_date
  v_week_start := p_date - ((extract(dow from p_date)::int - v_week_start_cfg + 7) % 7);
  v_week_end := v_week_start + 6;

  -- 3. Total active students
  select count(*) into v_total_students
  from students
  where status = 'active';

  -- 4. Attendance counts today
  select
    coalesce(count(*) filter (where status = 'present'), 0),
    coalesce(count(*) filter (where status = 'absent'), 0),
    coalesce(count(*) filter (where status = 'late'), 0),
    coalesce(count(*) filter (where status = 'excused'), 0)
  into v_present_today, v_absent_today, v_late_today, v_excused_today
  from attendance
  where session_date = p_date;

  if v_total_students > 0 then
    v_attendance_rate := round(((v_present_today + v_late_today)::numeric / v_total_students::numeric) * 100, 1);
  end if;

  -- 5. Recitations counts today
  select
    count(distinct student_id),
    count(*)
  into v_recited_today, v_total_recitations_today
  from recitations
  where session_date = p_date;

  -- 6. Week average grade score
  select round(avg(g.score), 1)
  into v_week_avg_grade
  from recitations r
  join grade_scale g on r.grade_code = g.code
  where r.session_date between v_week_start and v_week_end;

  -- 7. Class-by-class status
  with class_stats as (
    select
      c.id,
      c.name,
      c.level_order,
      count(s.id) filter (where s.status = 'active')::int as total_students,
      coalesce((
        select count(*)
        from attendance a
        where a.class_id = c.id
          and a.session_date = p_date
          and a.status in ('present', 'late')
      ), 0)::int as present_today,
      coalesce((
        select count(distinct r.student_id)
        from recitations r
        where r.class_id = c.id
          and r.session_date = p_date
      ), 0)::int as recited_today
    from classes c
    left join students s on c.id = s.class_id
    where c.is_active = true
    group by c.id, c.name, c.level_order
    order by c.level_order asc, c.name asc
  )
  select coalesce(
    jsonb_agg(
      jsonb_build_object(
        'class_id', cs.id,
        'class_name', cs.name,
        'level_order', cs.level_order,
        'total_students', cs.total_students,
        'present_today', cs.present_today,
        'recited_today', cs.recited_today
      )
    ),
    '[]'::jsonb
  )
  into v_classes
  from class_stats cs;

  return jsonb_build_object(
    'date', p_date,
    'week_start', v_week_start,
    'week_end', v_week_end,
    'total_active_students', v_total_students,
    'present_today', v_present_today,
    'absent_today', v_absent_today,
    'late_today', v_late_today,
    'excused_today', v_excused_today,
    'attendance_rate', v_attendance_rate,
    'recited_today', v_recited_today,
    'total_recitations_today', v_total_recitations_today,
    'week_avg_grade', coalesce(v_week_avg_grade, 0),
    'classes', v_classes
  );
end;
$$ language plpgsql security definer stable;

-- ============================================================================
-- 3. student_alerts: Consecutive absence, recitation dropouts, and promotion
-- ============================================================================
create or replace function student_alerts(p_class_id uuid default null)
returns jsonb as $$
declare
  v_absence_streak smallint;
  v_no_recitation_days smallint;
  v_alerts jsonb := '[]'::jsonb;
begin
  select
    coalesce(absence_alert_streak, 3),
    coalesce(no_recitation_alert_days, 7)
  into v_absence_streak, v_no_recitation_days
  from school_settings
  where id = 1;

  with active_students as (
    select
      s.id,
      s.student_no,
      s.full_name,
      s.enrolled_on,
      c.id as class_id,
      c.name as class_name,
      c.target_to_ayah_id
    from students s
    join classes c on s.class_id = c.id
    where s.status = 'active'
      and (p_class_id is null or s.class_id = p_class_id)
      and (is_admin() or s.class_id in (select my_class_ids()))
  ),
  -- 1. Check consecutive absences
  recent_attendance as (
    select
      a.student_id,
      a.session_date,
      a.status,
      row_number() over (partition by a.student_id order by a.session_date desc, a.session desc) as rn
    from attendance a
    join active_students ast on a.student_id = ast.id
  ),
  absence_streaks as (
    select
      student_id,
      count(*) filter (where status = 'absent' and rn <= v_absence_streak)::int as absent_streak
    from recent_attendance
    where rn <= v_absence_streak
    group by student_id
    having count(*) = v_absence_streak
       and count(*) filter (where status = 'absent') = v_absence_streak
  ),
  -- 2. Check no recitation in last M days
  last_recitations as (
    select
      ast.id as student_id,
      max(r.session_date) as last_recited_on
    from active_students ast
    left join recitations r on ast.id = r.student_id
    group by ast.id
  ),
  recitation_dropouts as (
    select
      lr.student_id,
      lr.last_recited_on,
      case
        when lr.last_recited_on is null then (current_date - ast.enrolled_on)::int
        else (current_date - lr.last_recited_on)::int
      end as inactive_days
    from last_recitations lr
    join active_students ast on lr.student_id = ast.id
    where (
      (lr.last_recited_on is null and (current_date - ast.enrolled_on) >= v_no_recitation_days)
      or
      (lr.last_recited_on is not null and (current_date - lr.last_recited_on) >= v_no_recitation_days)
    )
  ),
  -- 3. Check promotion candidates
  promotions as (
    select
      ast.id as student_id,
      sp.last_new_ayah_id,
      ast.target_to_ayah_id
    from active_students ast
    join student_progress sp on ast.id = sp.student_id
    where ast.target_to_ayah_id is not null
      and sp.last_new_ayah_id is not null
      and sp.last_new_ayah_id >= ast.target_to_ayah_id
  ),
  -- Union all alerts
  all_alerts as (
    select
      ast.id as student_id,
      ast.student_no,
      ast.full_name as student_name,
      ast.class_id,
      ast.class_name,
      'consecutive_absence' as alert_type,
      'غياب متتابع' as title,
      format('غائب لمدة %s حصص متتالية', abs_s.absent_streak) as message,
      'danger' as severity,
      abs_s.absent_streak as metric_value
    from absence_streaks abs_s
    join active_students ast on abs_s.student_id = ast.id

    union all

    select
      ast.id as student_id,
      ast.student_no,
      ast.full_name as student_name,
      ast.class_id,
      ast.class_name,
      'no_recitation' as alert_type,
      'انقطاع عن التسميع' as title,
      format('لم يسمّع منذ %s يوماً', rd.inactive_days) as message,
      'warning' as severity,
      rd.inactive_days as metric_value
    from recitation_dropouts rd
    join active_students ast on rd.student_id = ast.id

    union all

    select
      ast.id as student_id,
      ast.student_no,
      ast.full_name as student_name,
      ast.class_id,
      ast.class_name,
      'promotion_ready' as alert_type,
      'اقتراح ترقية' as title,
      'أتم الطالب نطاق الحفظ المحدد للطبقة وجاهز للترقية' as message,
      'info' as severity,
      p.last_new_ayah_id as metric_value
    from promotions p
    join active_students ast on p.student_id = ast.id
  )
  select coalesce(
    jsonb_agg(
      jsonb_build_object(
        'student_id', a.student_id,
        'student_no', a.student_no,
        'student_name', a.student_name,
        'class_id', a.class_id,
        'class_name', a.class_name,
        'alert_type', a.alert_type,
        'title', a.title,
        'message', a.message,
        'severity', a.severity,
        'metric_value', a.metric_value
      )
    ),
    '[]'::jsonb
  )
  into v_alerts
  from all_alerts a;

  return v_alerts;
end;
$$ language plpgsql security definer stable;

-- ============================================================================
-- 4. student_quality: 12-week quality score breakdown and overall metrics
-- ============================================================================
create or replace function student_quality(
  p_student_id uuid,
  p_weeks int default 12
)
returns jsonb as $$
declare
  v_week_start_cfg smallint;
  v_curr_week_start date;
  v_overall_avg numeric;
  v_lifetime_recitations int;
  v_lifetime_mistakes int;
  v_lifetime_hesitations int;
  v_quality_tier text;
  v_weeks_data jsonb;
begin
  -- Validate caller has access to this student
  if not (
    is_admin() or
    exists(
      select 1 from students
      where id = p_student_id
        and class_id in (select my_class_ids())
    )
  ) then
    raise exception 'غير مصرح: لا تملك صلاحية الاطلاع على بيانات هذا الطالب';
  end if;

  select coalesce(week_start, 0) into v_week_start_cfg
  from school_settings
  where id = 1;

  -- Current week's start date
  v_curr_week_start := current_date - ((extract(dow from current_date)::int - v_week_start_cfg + 7) % 7);

  -- Lifetime stats for this student
  select
    coalesce(round(avg(g.score), 1), 0),
    count(r.id)::int,
    coalesce(sum(r.mistakes), 0)::int,
    coalesce(sum(r.hesitations), 0)::int
  into v_overall_avg, v_lifetime_recitations, v_lifetime_mistakes, v_lifetime_hesitations
  from recitations r
  join grade_scale g on r.grade_code = g.code
  where r.student_id = p_student_id;

  -- Determine quality tier
  if v_overall_avg >= 90 then
    v_quality_tier := 'ممتاز';
  elsif v_overall_avg >= 80 then
    v_quality_tier := 'جيد جداً';
  elsif v_overall_avg >= 70 then
    v_quality_tier := 'جيد';
  elsif v_overall_avg >= 60 then
    v_quality_tier := 'مقبول';
  else
    v_quality_tier := 'ضعيف';
  end if;

  -- Weekly progression over p_weeks (ordered chronologically from oldest to current)
  with week_series as (
    select
      w as week_offset,
      (p_weeks - w) as week_number,
      (v_curr_week_start - (w * 7 * interval '1 day'))::date as start_date,
      (v_curr_week_start - (w * 7 * interval '1 day') + interval '6 days')::date as end_date
    from generate_series(p_weeks - 1, 0, -1) as w
  ),
  week_stats as (
    select
      ws.week_number,
      ws.start_date,
      ws.end_date,
      count(r.id)::int as recitations_count,
      coalesce(round(avg(g.score), 1), 0) as avg_score,
      coalesce(sum(r.mistakes), 0)::int as mistakes_count,
      coalesce(sum(r.hesitations), 0)::int as hesitations_count,
      coalesce(sum(r.to_ayah_id - r.from_ayah_id + 1) filter (where r.kind = 'new' and g.is_passing = true), 0)::int as new_ayahs_count,
      count(r.id) filter (where g.is_passing = true)::int as passed_count
    from week_series ws
    left join recitations r on r.student_id = p_student_id
      and r.session_date between ws.start_date and ws.end_date
    left join grade_scale g on r.grade_code = g.code
    group by ws.week_number, ws.start_date, ws.end_date
    order by ws.start_date asc
  )
  select coalesce(
    jsonb_agg(
      jsonb_build_object(
        'week_number', ws.week_number,
        'start_date', ws.start_date,
        'end_date', ws.end_date,
        'recitations_count', ws.recitations_count,
        'avg_score', ws.avg_score,
        'mistakes_count', ws.mistakes_count,
        'hesitations_count', ws.hesitations_count,
        'new_ayahs_count', ws.new_ayahs_count,
        'passed_count', ws.passed_count
      )
    ),
    '[]'::jsonb
  )
  into v_weeks_data
  from week_stats ws;

  return jsonb_build_object(
    'student_id', p_student_id,
    'overall_avg_score', v_overall_avg,
    'quality_tier', v_quality_tier,
    'total_recitations', v_lifetime_recitations,
    'total_mistakes', v_lifetime_mistakes,
    'total_hesitations', v_lifetime_hesitations,
    'weeks', v_weeks_data
  );
end;
$$ language plpgsql security definer stable;

-- ============================================================================
-- 5. promote_students: Bulk or single class promotion for students
-- ============================================================================
create or replace function promote_students(
  p_student_ids uuid[],
  p_to_class_id uuid
)
returns int as $$
declare
  v_updated_count int := 0;
begin
  -- Only admin can promote students
  if not is_admin() then
    raise exception 'غير مصرح: ترقية ونقل الطلبة من صلاحيات المدير فقط';
  end if;

  if not exists(select 1 from classes where id = p_to_class_id and is_active = true) then
    raise exception 'الطبقة المستهدفة غير موجودة أو معطلة';
  end if;

  if p_student_ids is null or array_length(p_student_ids, 1) = 0 then
    return 0;
  end if;

  -- Update class_id on students.
  -- trg_log_student_class_change trigger will automatically insert student_class_history records!
  with updated as (
    update students
    set class_id = p_to_class_id
    where id = any(p_student_ids)
    returning id
  )
  select count(*) into v_updated_count from updated;

  return v_updated_count;
end;
$$ language plpgsql security definer;

-- ============================================================================
-- 6. rpt_period_summary: Aggregated summary for Day, Week, Month, and Custom reports
-- ============================================================================
create or replace function rpt_period_summary(
  p_from_date date,
  p_to_date date,
  p_class_id uuid default null,
  p_student_id uuid default null
)
returns jsonb as $$
declare
  v_att_sessions int := 0;
  v_att_present int := 0;
  v_att_absent int := 0;
  v_att_late int := 0;
  v_att_excused int := 0;
  v_attendance_rate numeric := 0;

  v_rec_total int := 0;
  v_rec_new int := 0;
  v_rec_near int := 0;
  v_rec_far int := 0;
  v_rec_ayahs int := 0;
  v_rec_avg_grade numeric := 0;
  v_rec_mistakes int := 0;
  v_rec_hesitations int := 0;

  v_students_data jsonb;
begin
  -- Authorization: If teacher, restrict scope
  if not is_admin() then
    if p_class_id is not null and p_class_id not in (select my_class_ids()) then
      raise exception 'غير مصرح: لا تملك صلاحية الاطلاع على تقارير هذه الطبقة';
    end if;
    if p_student_id is not null and not exists(
      select 1 from students where id = p_student_id and class_id in (select my_class_ids())
    ) then
      raise exception 'غير مصرح: لا تملك صلاحية الاطلاع على تقارير هذا الطالب';
    end if;
  end if;

  if p_to_date < p_from_date then
    raise exception 'تاريخ النهاية يجب أن يكون بعد تاريخ البداية';
  end if;

  -- 1. Attendance aggregation in period
  select
    count(a.id)::int,
    count(a.id) filter (where a.status = 'present')::int,
    count(a.id) filter (where a.status = 'absent')::int,
    count(a.id) filter (where a.status = 'late')::int,
    count(a.id) filter (where a.status = 'excused')::int
  into v_att_sessions, v_att_present, v_att_absent, v_att_late, v_att_excused
  from attendance a
  join students s on a.student_id = s.id
  where a.session_date between p_from_date and p_to_date
    and (p_class_id is null or a.class_id = p_class_id)
    and (p_student_id is null or a.student_id = p_student_id)
    and (is_admin() or a.class_id in (select my_class_ids()));

  if v_att_sessions > 0 then
    v_attendance_rate := round(((v_att_present + v_att_late)::numeric / v_att_sessions::numeric) * 100, 1);
  end if;

  -- 2. Recitation aggregation in period
  select
    count(r.id)::int,
    count(r.id) filter (where r.kind = 'new')::int,
    count(r.id) filter (where r.kind = 'near_review')::int,
    count(r.id) filter (where r.kind = 'far_review')::int,
    coalesce(sum(r.to_ayah_id - r.from_ayah_id + 1) filter (where r.kind = 'new' and g.is_passing = true), 0)::int,
    coalesce(round(avg(g.score), 1), 0),
    coalesce(sum(r.mistakes), 0)::int,
    coalesce(sum(r.hesitations), 0)::int
  into v_rec_total, v_rec_new, v_rec_near, v_rec_far, v_rec_ayahs, v_rec_avg_grade, v_rec_mistakes, v_rec_hesitations
  from recitations r
  join grade_scale g on r.grade_code = g.code
  where r.session_date between p_from_date and p_to_date
    and (p_class_id is null or r.class_id = p_class_id)
    and (p_student_id is null or r.student_id = p_student_id)
    and (is_admin() or r.class_id in (select my_class_ids()));

  -- 3. Individual students breakdown
  with student_scope as (
    select s.id, s.student_no, s.full_name, c.name as class_name
    from students s
    left join classes c on s.class_id = c.id
    where (p_class_id is null or s.class_id = p_class_id)
      and (p_student_id is null or s.id = p_student_id)
      and (is_admin() or s.class_id in (select my_class_ids()))
      and s.status = 'active'
    order by s.student_no asc, s.full_name asc
  ),
  student_att_breakdown as (
    select
      ss.id as student_id,
      ss.student_no,
      ss.full_name,
      ss.class_name,
      count(a.id)::int as total_att,
      count(a.id) filter (where a.status in ('present', 'late'))::int as present_att,
      count(a.id) filter (where a.status = 'absent')::int as absent_att
    from student_scope ss
    left join attendance a on ss.id = a.student_id
      and a.session_date between p_from_date and p_to_date
    group by ss.id, ss.student_no, ss.full_name, ss.class_name
  ),
  student_rec_breakdown as (
    select
      ss.id as student_id,
      count(r.id)::int as recitations_count,
      coalesce(sum(r.to_ayah_id - r.from_ayah_id + 1) filter (where r.kind = 'new' and g.is_passing = true), 0)::int as new_ayahs,
      coalesce(round(avg(g.score), 1), 0) as avg_score,
      coalesce(sum(r.mistakes), 0)::int as mistakes,
      coalesce(sum(r.hesitations), 0)::int as hesitations
    from student_scope ss
    left join recitations r on ss.id = r.student_id
      and r.session_date between p_from_date and p_to_date
    left join grade_scale g on r.grade_code = g.code
    group by ss.id
  )
  select coalesce(
    jsonb_agg(
      jsonb_build_object(
        'student_id', sab.student_id,
        'student_no', sab.student_no,
        'full_name', sab.full_name,
        'class_name', sab.class_name,
        'total_attendance', sab.total_att,
        'present_attendance', sab.present_att,
        'absent_attendance', sab.absent_att,
        'attendance_rate', case
          when sab.total_att > 0 then round((sab.present_att::numeric / sab.total_att::numeric) * 100, 1)
          else 0
        end,
        'recitations_count', srb.recitations_count,
        'new_ayahs', srb.new_ayahs,
        'avg_score', srb.avg_score,
        'mistakes', srb.mistakes,
        'hesitations', srb.hesitations
      )
    ),
    '[]'::jsonb
  )
  into v_students_data
  from student_att_breakdown sab
  join student_rec_breakdown srb on sab.student_id = srb.student_id;

  return jsonb_build_object(
    'from_date', p_from_date,
    'to_date', p_to_date,
    'class_id', p_class_id,
    'student_id', p_student_id,
    'attendance', jsonb_build_object(
      'total_sessions', v_att_sessions,
      'present_count', v_att_present,
      'absent_count', v_att_absent,
      'late_count', v_att_late,
      'excused_count', v_att_excused,
      'attendance_rate', v_attendance_rate
    ),
    'recitations', jsonb_build_object(
      'total_count', v_rec_total,
      'new_count', v_rec_new,
      'near_review_count', v_rec_near,
      'far_review_count', v_rec_far,
      'new_ayahs_count', v_rec_ayahs,
      'avg_grade_score', v_rec_avg_grade,
      'total_mistakes', v_rec_mistakes,
      'total_hesitations', v_rec_hesitations
    ),
    'students', v_students_data
  );
end;
$$ language plpgsql security definer stable;
