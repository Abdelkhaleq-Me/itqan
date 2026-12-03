-- Migration 0026: Production Hardening, Security Tightening, and Report Accuracy
-- ============================================================================
-- 1. Restrict profiles UPDATE and avatars storage RLS to active users only (is_active_user)
-- 2. Ensure rpt_period_summary computes distinct new ayahs via generate_series range union
--    without duplicate counting for overlapping new recitations, preserving JSON contract
-- 3. Require is_active = true for teacher and classes in assign_teacher_classes RPC
-- 4. Restrict and bound p_limit (1..100) and p_offset (>= 0) in get_audit_logs RPC
-- ============================================================================

-- 1. Tighten RLS policies on profiles & avatars for active users only
drop policy if exists "Profiles updatable by admin or self" on public.profiles;
create policy "Profiles updatable by admin or self"
  on public.profiles for update
  to authenticated
  using ((select public.is_admin()) or (id = auth.uid() and (select public.is_active_user())))
  with check ((select public.is_admin()) or (id = auth.uid() and (select public.is_active_user())));

drop policy if exists "Users can upload their own avatar" on storage.objects;
create policy "Users can upload their own avatar"
  on storage.objects for insert to authenticated
  with check (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = auth.uid()::text
    and (select public.is_active_user())
  );

drop policy if exists "Users can update their own avatar" on storage.objects;
create policy "Users can update their own avatar"
  on storage.objects for update to authenticated
  using (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = auth.uid()::text
    and (select public.is_active_user())
  )
  with check (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = auth.uid()::text
    and (select public.is_active_user())
  );

drop policy if exists "Users can delete their own avatar" on storage.objects;
create policy "Users can delete their own avatar"
  on storage.objects for delete to authenticated
  using (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = auth.uid()::text
    and (select public.is_active_user())
  );

-- 2. Update rpt_period_summary to use range union of distinct new ayahs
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

  -- 2. Recitation totals: aggregate counts and distinct new ayahs via range union
  select count(r.id)::int,
         count(r.id) filter (where r.kind = 'new')::int,
         count(r.id) filter (where r.kind = 'near_review')::int,
         count(r.id) filter (where r.kind = 'far_review')::int,
         coalesce(round(avg(g.score), 1), 0),
         coalesce(sum(r.mistakes), 0)::int,
         coalesce(sum(r.hesitations), 0)::int
  into v_rec_total, v_rec_new, v_rec_near, v_rec_far, v_rec_avg, v_rec_mistakes, v_rec_hes
  from public.recitations r
  join public.grade_scale g on g.code = r.grade_code
  join public.students s on s.id = r.student_id
  where r.session_date between p_from_date and p_to_date
    and (p_class_id is null or r.class_id = p_class_id)
    and (p_student_id is null or r.student_id = p_student_id)
    and (p_student_id is not null or s.status = 'active')
    and (public.is_admin() or r.class_id in (select public.my_class_ids()));

  -- Union of distinct new ayahs across students in scope
  select coalesce(count(*), 0)::int
  into v_rec_ayahs
  from (
    select distinct r.student_id, a
    from public.recitations r
    join public.grade_scale g on g.code = r.grade_code
    join public.students s on s.id = r.student_id
    cross join generate_series(r.from_ayah_id::int, r.to_ayah_id::int) as a
    where r.kind = 'new' and g.is_passing = true
      and r.session_date between p_from_date and p_to_date
      and (p_class_id is null or r.class_id = p_class_id)
      and (p_student_id is null or r.student_id = p_student_id)
      and (p_student_id is not null or s.status = 'active')
      and (public.is_admin() or r.class_id in (select public.my_class_ids()))
  ) distinct_new_ayahs;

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
      coalesce((
        select count(distinct a)::int
        from public.recitations r2
        join public.grade_scale g2 on g2.code = r2.grade_code
        cross join generate_series(r2.from_ayah_id::int, r2.to_ayah_id::int) as a
        where r2.student_id = ss.id
          and r2.kind = 'new'
          and g2.is_passing = true
          and r2.session_date between p_from_date and p_to_date
          and (p_class_id is null or r2.class_id = p_class_id)
          and (public.is_admin() or r2.class_id in (select public.my_class_ids()))
      ), 0)::int as new_ayahs,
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
      'new_ayahs_count', v_rec_ayahs, 'avg_grade_score', v_rec_avg,
      'total_mistakes', v_rec_mistakes, 'total_hesitations', v_rec_hes
    ),
    'students', v_students
  );
end;
$$;

revoke all on function public.rpt_period_summary(date, date, uuid, uuid) from public, anon;
grant execute on function public.rpt_period_summary(date, date, uuid, uuid) to authenticated;

-- 3. Hardened Atomic assign_teacher_classes RPC with active status validation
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

  -- 2. Teacher existence, role, and active status validation
  if not exists (
    select 1 from public.profiles
    where id = p_teacher_id and role = 'teacher' and is_active = true
  ) then
    raise exception 'المعلم المحدد غير موجود أو غير نشط أو لا يملك صلاحية معلم';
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

  -- 5. Verify all requested classes exist and are active
  if v_input_distinct_count > 0 then
    select count(*)
    into v_found_count
    from public.classes
    where id = any(v_clean_ids) and is_active = true;

    if v_found_count < v_input_distinct_count then
      raise exception 'إحدى الحلقات المحددة غير موجودة أو معطلة في النظام';
    end if;
  end if;

  -- 6. Delete classes that are no longer assigned to this teacher
  delete from public.class_teachers
  where teacher_id = p_teacher_id
    and not (class_id = any(v_clean_ids));

  -- 7. Insert ONLY newly assigned classes that are not already present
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

-- 4. Hardened get_audit_logs with bounded limit and offset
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
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_effective_limit int;
  v_effective_offset int;
begin
  -- Caller must be an active admin
  if not public.is_admin() then
    raise exception 'غير مصرح: هذه العملية خاصة بالمدير فقط';
  end if;

  v_effective_limit := greatest(1, least(coalesce(p_limit, 20), 100));
  v_effective_offset := greatest(0, coalesce(p_offset, 0));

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
  limit v_effective_limit
  offset v_effective_offset;
end;
$$;

revoke all on function public.get_audit_logs(int, int, text, date, date) from public, anon;
grant execute on function public.get_audit_logs(int, int, text, date, date) to authenticated;
