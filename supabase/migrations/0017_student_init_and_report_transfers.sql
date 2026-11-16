-- 0017_student_init_and_report_transfers.sql
-- 1. Automatic initialization of student_progress and student_class_history on student creation
-- 2. Deduplication of audit_log in approve_student_registration
-- 3. Alignment of rpt_period_summary att/rec CTE joins for transferred students

-- ============================================================================
-- 1. Student Records Initialization Trigger
-- ============================================================================
create or replace function public.fn_init_student_records()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  -- Ensure student_progress record exists from day 1
  insert into public.student_progress (student_id)
  values (new.id)
  on conflict (student_id) do nothing;

  -- Record initial class assignment in history if assigned to a class
  if new.class_id is not null then
    insert into public.student_class_history (student_id, from_class_id, to_class_id, moved_by)
    values (new.id, null, new.class_id, auth.uid());
  end if;

  return new;
end;
$$;

revoke all on function public.fn_init_student_records() from public, anon, authenticated;

drop trigger if exists trg_init_student_records on public.students;
create trigger trg_init_student_records
  after insert on public.students
  for each row
  execute function public.fn_init_student_records();

-- ============================================================================
-- 2. Deduplicate audit_log in approve_student_registration
-- ============================================================================
create or replace function public.approve_student_registration(
  p_student_id uuid,
  p_action text -- 'approve' or 'reject'
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_student record;
  v_result jsonb;
begin
  if not public.is_admin() then
    raise exception 'غير مصرح: اعتماد تسجيل الطلبة محصور بالمدير فقط';
  end if;

  select * into v_student from public.students where id = p_student_id;
  if not found then
    raise exception 'الطالب غير موجود';
  end if;

  if v_student.status <> 'pending_approval' then
    raise exception 'حالة التلميذ ليست بانتظار الاعتماد';
  end if;

  if p_action = 'approve' then
    -- trg_audit_students logs this update automatically into audit_log
    update public.students
    set status = 'active'
    where id = p_student_id;

    -- Ensure student_progress record exists
    insert into public.student_progress (student_id)
    values (p_student_id)
    on conflict (student_id) do nothing;

    v_result := jsonb_build_object('success', true, 'action', 'approved', 'student_id', p_student_id);

  elsif p_action = 'reject' then
    -- trg_audit_students logs this update automatically into audit_log
    update public.students
    set status = 'left'
    where id = p_student_id;

    v_result := jsonb_build_object('success', true, 'action', 'rejected', 'student_id', p_student_id);

  else
    raise exception 'إجراء غير صالح: يجب أن يكون approve أو reject';
  end if;

  return v_result;
end;
$$;

revoke all on function public.approve_student_registration(uuid, text) from public, anon;
grant execute on function public.approve_student_registration(uuid, text) to authenticated;

-- ============================================================================
-- 3. Scope att & rec CTE joins to class_id in rpt_period_summary
-- ============================================================================
create or replace function public.rpt_period_summary(
  p_from_date date,
  p_to_date date,
  p_class_id uuid default null,
  p_student_id uuid default null
)
returns jsonb
language plpgsql
security invoker
set search_path = public
as $$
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

  -- 1. Attendance totals: scoped to teacher's classes when called by a teacher
  select count(a.id)::int,
         count(a.id) filter (where a.status = 'present')::int,
         count(a.id) filter (where a.status = 'absent')::int,
         count(a.id) filter (where a.status = 'late')::int,
         count(a.id) filter (where a.status = 'excused')::int
  into v_att_sessions, v_att_present, v_att_absent, v_att_late, v_att_excused
  from public.attendance a
  join public.students s on s.id = a.student_id
  where a.session_date between p_from_date and p_to_date
    and (p_class_id is null or a.class_id = p_class_id)
    and (p_student_id is null or a.student_id = p_student_id)
    and (p_student_id is not null or s.status = 'active')
    and (public.is_admin() or a.class_id in (select public.my_class_ids()));

  -- 2. Recitation totals: scoped to teacher's classes when called by a teacher
  select count(r.id)::int,
         count(r.id) filter (where r.kind = 'new')::int,
         count(r.id) filter (where r.kind = 'near_review')::int,
         count(r.id) filter (where r.kind = 'far_review')::int,
         coalesce(sum(r.to_ayah_id - r.from_ayah_id + 1) filter (where r.kind = 'new' and g.is_passing), 0)::int,
         coalesce(round(avg(g.score), 1), 0),
         coalesce(sum(r.mistakes), 0)::int,
         coalesce(sum(r.hesitations), 0)::int
  into v_rec_total, v_rec_new, v_rec_near, v_rec_far, v_rec_ayahs, v_rec_avg, v_rec_mistakes, v_rec_hes
  from public.recitations r
  join public.grade_scale g on g.code = r.grade_code
  join public.students s on s.id = r.student_id
  where r.session_date between p_from_date and p_to_date
    and (p_class_id is null or r.class_id = p_class_id)
    and (p_student_id is null or r.student_id = p_student_id)
    and (p_student_id is not null or s.status = 'active')
    and (public.is_admin() or r.class_id in (select public.my_class_ids()));

  -- 3. Student scope: scoped to teacher's classes when called by a teacher
  with student_scope as (
    select s.id, s.student_no, s.full_name, c.name as class_name
    from public.students s
    left join public.classes c on c.id = s.class_id
    where (p_class_id is null or s.class_id = p_class_id)
      and (p_student_id is null or s.id = p_student_id)
      and (p_student_id is not null or s.status = 'active')
      and (public.is_admin() or s.class_id in (select public.my_class_ids()))
  ),
  att as (
    select ss.id as student_id,
      count(a.id)::int as total_att,
      count(a.id) filter (where a.status = 'present')::int as present_only,
      count(a.id) filter (where a.status = 'late')::int    as late_att,
      count(a.id) filter (where a.status = 'absent')::int  as absent_att,
      count(a.id) filter (where a.status = 'excused')::int as excused_att
    from student_scope ss
    left join public.attendance a
      on a.student_id = ss.id
     and a.session_date between p_from_date and p_to_date
     and (p_class_id is null or a.class_id = p_class_id)
     and (public.is_admin() or a.class_id in (select public.my_class_ids()))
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
    left join public.recitations r
      on r.student_id = ss.id
     and r.session_date between p_from_date and p_to_date
     and (p_class_id is null or r.class_id = p_class_id)
     and (public.is_admin() or r.class_id in (select public.my_class_ids()))
    left join public.grade_scale g on g.code = r.grade_code
    group by ss.id
  )
  select coalesce(jsonb_agg(jsonb_build_object(
           'student_id', ss.id, 'student_no', ss.student_no, 'full_name', ss.full_name, 'class_name', ss.class_name,
           'total_attendance', att.total_att,
           'present_attendance', att.present_only + att.late_att,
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
      'new_ayahs', v_rec_ayahs, 'avg_score', v_rec_avg,
      'total_mistakes', v_rec_mistakes, 'total_hesitations', v_rec_hes
    ),
    'students', v_students
  );
end;
$$;

revoke all on function public.rpt_period_summary(date, date, uuid, uuid) from public, anon;
grant execute on function public.rpt_period_summary(date, date, uuid, uuid) to authenticated;
