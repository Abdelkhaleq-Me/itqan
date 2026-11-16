-- Migration 0021: Fix attendance update & delete RLS and future date boundary enforcement
-- ============================================================================
-- 1. attendance_update policy:
-- Allow teachers to update attendance for students they teach within the edit window,
-- regardless of who originally recorded the row (e.g. admin, substitute teacher, or seed).
-- Admins can update any row at any time (as per SPEC).
-- ============================================================================
drop policy if exists attendance_update on public.attendance;
create policy attendance_update on public.attendance for update to authenticated
using (
  (select public.is_admin())
  or (public.teaches_student(student_id)
      and session_date between public.edit_window_start() and public.school_today())
)
with check (
  (select public.is_admin())
  or (public.teaches_student(student_id)
      and session_date between public.edit_window_start() and public.school_today())
);

-- ============================================================================
-- 2. attendance_delete policy:
-- Allow teachers to delete attendance entries for students they teach within the edit window.
-- ============================================================================
drop policy if exists attendance_delete on public.attendance;
create policy attendance_delete on public.attendance for delete to authenticated
using (
  (select public.is_admin())
  or (public.teaches_student(student_id)
      and session_date between public.edit_window_start() and public.school_today())
);

-- ============================================================================
-- 3. Update trg_record_defaults function on public.attendance and public.recitations:
-- Ensure recorded_by is preserved if set, or set to auth.uid() if previously null.
-- Ensure session_date can never be in the future.
-- ============================================================================
create or replace function public.set_record_defaults() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if tg_op = 'INSERT' then
    new.class_id    := (select s.class_id from public.students s where s.id = new.student_id);
    new.recorded_by := coalesce(auth.uid(), new.recorded_by);
  else
    -- upsert/update can never re-assign the student or the historical class
    new.student_id  := old.student_id;
    new.class_id    := old.class_id;
    new.recorded_by := coalesce(old.recorded_by, auth.uid());
  end if;
  if new.session_date > public.school_today() then
    raise exception 'لا يمكن تسجيل تاريخ مستقبلي';
  end if;
  return new;
end $$;

-- ============================================================================
-- 4. Clean up legacy attendance rows with null recorded_by
-- ============================================================================
update public.attendance a
set recorded_by = coalesce(
  (select ct.teacher_id from public.class_teachers ct where ct.class_id = a.class_id limit 1),
  (select p.id from public.profiles p where p.role = 'admin' and p.is_active limit 1)
)
where a.recorded_by is null;
