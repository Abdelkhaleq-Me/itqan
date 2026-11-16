-- Migration 0022: Class archive and teacher deactivation/reactivation lifecycle
-- ============================================================================
-- 1. Create teacher_suspended_classes table to preserve class assignments
--    when a teacher is deactivated, so they can be restored upon reactivation.
-- ============================================================================
create table if not exists public.teacher_suspended_classes (
  teacher_id uuid not null references public.profiles(id) on delete cascade,
  class_id uuid not null references public.classes(id) on delete cascade,
  suspended_at timestamptz not null default now(),
  primary key (teacher_id, class_id)
);

alter table public.teacher_suspended_classes enable row level security;

-- Admin-only access to suspended classes mapping
drop policy if exists "teacher_suspended_classes_admin" on public.teacher_suspended_classes;
create policy "teacher_suspended_classes_admin" on public.teacher_suspended_classes
  for all to authenticated
  using (public.is_admin())
  with check (public.is_admin());

-- ============================================================================
-- 2. Trigger on public.classes:
--    When a class is archived (is_active goes from true to false):
--    - Delete all assignments from class_teachers for this class (frees the teacher(s)).
--    - Delete this class from teacher_suspended_classes (so inactive teachers don't inherit an archived class).
-- ============================================================================
create or replace function public.fn_on_class_status_change()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if OLD.is_active = true and NEW.is_active = false then
    -- Free assigned teachers from this archived class
    delete from public.class_teachers
    where class_id = NEW.id;

    -- Drop from any suspended queue
    delete from public.teacher_suspended_classes
    where class_id = NEW.id;
  end if;
  return NEW;
end;
$$;

revoke all on function public.fn_on_class_status_change() from public, anon;
grant execute on function public.fn_on_class_status_change() to authenticated;

drop trigger if exists trg_on_class_status_change on public.classes;
create trigger trg_on_class_status_change
  after update of is_active on public.classes
  for each row
  when (OLD.is_active = true and NEW.is_active = false)
  execute function public.fn_on_class_status_change();

-- ============================================================================
-- 3. Trigger on public.profiles:
--    When a teacher is deactivated (is_active goes from true to false):
--    - Backup current assigned classes into teacher_suspended_classes.
--    - Delete assignments from class_teachers (frees the class/classes).
--    When a teacher is reactivated (is_active goes from false to true):
--    - Restore assigned classes from teacher_suspended_classes for classes that are STILL ACTIVE,
--      respecting the maximum 2 classes per teacher limit.
--    - Clean up restored records from teacher_suspended_classes.
-- ============================================================================
create or replace function public.fn_on_teacher_status_change()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_available_slots int;
begin
  if NEW.role <> 'teacher' then
    return NEW;
  end if;

  -- Case A: Teacher Deactivation
  if OLD.is_active = true and NEW.is_active = false then
    -- 1. Backup current active class assignments into teacher_suspended_classes
    insert into public.teacher_suspended_classes (teacher_id, class_id, suspended_at)
    select ct.teacher_id, ct.class_id, now()
    from public.class_teachers ct
    where ct.teacher_id = NEW.id
    on conflict (teacher_id, class_id)
    do update set suspended_at = excluded.suspended_at;

    -- 2. Free the class or classes from this teacher
    delete from public.class_teachers
    where teacher_id = NEW.id;

  -- Case B: Teacher Reactivation
  elsif OLD.is_active = false and NEW.is_active = true then
    -- Calculate available class slots (teacher can have at most 2 classes)
    v_available_slots := greatest(0, 2 - (
      select count(*) from public.class_teachers where teacher_id = NEW.id
    ));

    -- Restore classes that were previously assigned, only if they are active
    if v_available_slots > 0 then
      insert into public.class_teachers (teacher_id, class_id)
      select tsc.teacher_id, tsc.class_id
      from public.teacher_suspended_classes tsc
      join public.classes c on c.id = tsc.class_id and c.is_active = true
      where tsc.teacher_id = NEW.id
      order by tsc.suspended_at desc
      limit v_available_slots
      on conflict (class_id, teacher_id) do nothing;
    end if;

    -- Clean up suspended queue for this teacher
    delete from public.teacher_suspended_classes
    where teacher_id = NEW.id;
  end if;

  return NEW;
end;
$$;

revoke all on function public.fn_on_teacher_status_change() from public, anon;
grant execute on function public.fn_on_teacher_status_change() to authenticated;

drop trigger if exists trg_on_teacher_status_change on public.profiles;
create trigger trg_on_teacher_status_change
  after update of is_active on public.profiles
  for each row
  when (OLD.is_active is distinct from NEW.is_active)
  execute function public.fn_on_teacher_status_change();
