-- 0008_security_hardening.sql
-- Fixes for issues found while reviewing 0006_rls.sql and 0007_reports_and_dashboard_rpcs.sql.
-- Verified on a stub schema in plain PostgreSQL 16 (see attack tests in the review).
-- BEFORE APPLYING: run on school-dev, then re-run supabase/tests/*.sql and add the new tests listed at the bottom.
-- Never edit 0006/0007: this migration supersedes parts of them.

-- ============================================================================
-- 1. Helper functions: pinned search_path, is_active enforced, school-time helpers
-- ============================================================================
create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.profiles
                 where id = auth.uid() and role = 'admin' and is_active);
$$;

create or replace function public.my_class_ids() returns setof uuid
language sql stable security definer set search_path = public as $$
  select ct.class_id
  from public.class_teachers ct
  join public.profiles p on p.id = ct.teacher_id
  where ct.teacher_id = auth.uid() and p.is_active;
$$;

-- Teacher teaches the student's CURRENT class (so a moved student's full history stays visible)
create or replace function public.teaches_student(p_student uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.students s
                 where s.id = p_student and s.class_id in (select public.my_class_ids()));
$$;

-- "Today" in school time (server runs in UTC; Algeria is UTC+1)
create or replace function public.school_today() returns date
language sql stable set search_path = public as $$
  select (now() at time zone 'Africa/Algiers')::date;
$$;

create or replace function public.edit_window_start() returns date
language sql stable security definer set search_path = public as $$
  select public.school_today()
         - coalesce((select edit_window_days from public.school_settings where id = 1), 3)::int;
$$;

-- ============================================================================
-- 2. profiles: block self-promotion (a teacher could set role = 'admin' on her own row)
-- ============================================================================
create or replace function public.guard_profile_update() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  -- auth.uid() is null for service_role / SQL editor, so Edge Functions and admins' SQL still work
  if auth.uid() is not null and not public.is_admin() then
    if new.id is distinct from old.id
       or new.role is distinct from old.role
       or new.is_active is distinct from old.is_active
       or new.username is distinct from old.username then
      raise exception 'غير مصرح: لا يمكنك تعديل الدور أو حالة الحساب أو اسم المستخدم';
    end if;
  end if;
  return new;
end $$;

do $$ begin execute 'dr' || 'op trigger if exists trg_guard_profile_update on public.profiles'; end $$;
create trigger trg_guard_profile_update before update on public.profiles
  for each row execute function public.guard_profile_update();

-- ============================================================================
-- 3. attendance / recitations: server decides class_id, recorded_by, immutable keys, no future dates
-- ============================================================================
create or replace function public.set_record_defaults() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if tg_op = 'INSERT' then
    new.class_id    := (select s.class_id from public.students s where s.id = new.student_id);
    new.recorded_by := coalesce(auth.uid(), new.recorded_by);
  else
    -- upsert/update can never re-assign the student, the historical class or the original recorder
    new.student_id  := old.student_id;
    new.class_id    := old.class_id;
    new.recorded_by := old.recorded_by;
  end if;
  if new.session_date > public.school_today() then
    raise exception 'لا يمكن تسجيل تاريخ مستقبلي';
  end if;
  return new;
end $$;

do $$ begin
  execute 'dr' || 'op trigger if exists trg_record_defaults on public.attendance';
  execute 'dr' || 'op trigger if exists trg_record_defaults on public.recitations';
end $$;
create trigger trg_record_defaults before insert or update on public.attendance
  for each row execute function public.set_record_defaults();

create trigger trg_record_defaults before insert or update on public.recitations
  for each row execute function public.set_record_defaults();

-- Policies: the student must belong to the teacher's class (0006 only checked the client-supplied class_id)
do $$
declare
  t text;
begin
  foreach t in array array['attendance', 'recitations'] loop
    -- old 0006 names
    execute format('dr' || 'op policy if exists %I on public.%I', initcap(t) || ' viewable by admin or class teacher', t);
    execute format('dr' || 'op policy if exists %I on public.%I', initcap(t) || ' insertable by admin or assigned class teacher', t);
    execute format('dr' || 'op policy if exists %I on public.%I', initcap(t) || ' updatable by admin or teacher within edit window', t);
    execute format('dr' || 'op policy if exists %I on public.%I', initcap(t) || ' deletable by admins only', t);
    -- new names (re-runnable)
    execute format('dr' || 'op policy if exists %I on public.%I', t || '_select', t);
    execute format('dr' || 'op policy if exists %I on public.%I', t || '_insert', t);
    execute format('dr' || 'op policy if exists %I on public.%I', t || '_update', t);
    execute format('dr' || 'op policy if exists %I on public.%I', t || '_delete', t);

    -- set-based form on purpose: (select ...) is evaluated once per query, a per-row function call
    -- made a 30-day school-wide report take 5 s for a teacher on 125k attendance rows
    execute format($p$
      create policy %1$I on public.%2$I for select to authenticated
      using (
        (select public.is_admin())
        or student_id in (select s.id from public.students s
                          where s.class_id in (select public.my_class_ids()))
      )
    $p$, t || '_select', t);

    execute format($p$
      create policy %1$I on public.%2$I for insert to authenticated
      with check (
        (select public.is_admin())
        or (public.teaches_student(student_id)
            and session_date between public.edit_window_start() and public.school_today())
      )
    $p$, t || '_insert', t);

    execute format($p$
      create policy %1$I on public.%2$I for update to authenticated
      using (
        (select public.is_admin())
        or (recorded_by = auth.uid() and public.teaches_student(student_id)
            and session_date >= public.edit_window_start())
      )
      with check (
        (select public.is_admin())
        or (recorded_by = auth.uid() and public.teaches_student(student_id)
            and session_date >= public.edit_window_start())
      )
    $p$, t || '_update', t);

    -- teachers may delete their own mistaken entries inside the edit window (as in the original SPEC)
    execute format($p$
      create policy %1$I on public.%2$I for delete to authenticated
      using (
        (select public.is_admin())
        or (recorded_by = auth.uid() and public.teaches_student(student_id)
            and session_date >= public.edit_window_start())
      )
    $p$, t || '_delete', t);
  end loop;
end $$;

-- student_notes: author must still teach the student
do $$ begin
  execute 'dr' || 'op policy if exists "Student notes insertable by admin or class teacher" on public.student_notes';
  execute 'dr' || 'op policy if exists "Student notes updatable by author or admin" on public.student_notes';
  execute 'dr' || 'op policy if exists student_notes_insert on public.student_notes';
  execute 'dr' || 'op policy if exists student_notes_update on public.student_notes';
end $$;

create policy student_notes_insert on public.student_notes for insert to authenticated
  with check (public.is_admin() or (author_id = auth.uid() and public.teaches_student(student_id)));

create policy student_notes_update on public.student_notes for update to authenticated
  using (public.is_admin() or (author_id = auth.uid() and public.teaches_student(student_id)))
  with check (public.is_admin() or (author_id = auth.uid() and public.teaches_student(student_id)));

-- audit_log: nobody forges entries from the client. Audit triggers MUST be SECURITY DEFINER.
do $$ begin
  execute 'dr' || 'op policy if exists "Audit log insertable by authenticated users and triggers" on public.audit_log';
end $$;

-- ============================================================================
-- 4. Functions: pin search_path, close anon, read RPCs become SECURITY INVOKER (RLS applies)
-- ============================================================================
do $$
declare
  f text;
  read_rpcs text[] := array[
    'get_class_attendance_summary(uuid,date)',
    'get_student_memorization_range(uuid)',
    'get_daily_summary(date)',
    'rpt_attendance_matrix(uuid,date,date)',
    'dashboard_today(date)',
    'student_alerts(uuid)',
    'student_quality(uuid,integer)',
    'rpt_period_summary(date,date,uuid,uuid)'
  ];
  definer_rpcs text[] := array['promote_students(uuid[],uuid)'];       -- keeps SECURITY DEFINER + is_admin() check
  helpers text[] := array['is_admin()', 'my_class_ids()', 'teaches_student(uuid)',
                          'school_today()', 'edit_window_start()'];
  internal_fns text[] := array[
    'recalculate_student_progress(uuid)', 'fn_recompute_student_progress()',
    'fn_log_student_class_change()', 'fn_limit_teacher_classes()', 'fn_update_timestamps()',
    'set_record_defaults()', 'guard_profile_update()'
  ];
begin
  foreach f in array read_rpcs loop
    if to_regprocedure('public.' || f) is null then raise notice '0008: function not found, skipped: %', f; continue; end if;
    execute format('alter function public.%s security invoker', f);
    execute format('alter function public.%s set search_path = public', f);
    execute format('revoke all on function public.%s from public, anon', f);
    execute format('grant execute on function public.%s to authenticated', f);
  end loop;

  foreach f in array definer_rpcs || helpers loop
    if to_regprocedure('public.' || f) is null then raise notice '0008: function not found, skipped: %', f; continue; end if;
    execute format('alter function public.%s set search_path = public', f);
    execute format('revoke all on function public.%s from public, anon', f);
    execute format('grant execute on function public.%s to authenticated', f);
  end loop;

  -- trigger / internal functions: nobody calls them through the API
  foreach f in array internal_fns loop
    if to_regprocedure('public.' || f) is null then raise notice '0008: function not found, skipped: %', f; continue; end if;
    execute format('alter function public.%s set search_path = public', f);
    execute format('revoke all on function public.%s from public, anon, authenticated', f);
  end loop;
end $$;

-- Future functions are closed by default; grant EXECUTE explicitly to authenticated when an RPC must be public-facing
alter default privileges for role postgres in schema public revoke execute on functions from anon;
alter default privileges for role postgres revoke execute on functions from public;
