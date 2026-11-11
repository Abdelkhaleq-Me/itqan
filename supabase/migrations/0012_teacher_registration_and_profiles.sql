-- 0012_teacher_registration_and_profiles.sql
-- Enables teacher student self-registration into their assigned classes (status 'pending_approval'),
-- adds director approval/rejection RPC, and enhances user profiles with avatars and self-service editing.

-- ============================================================================
-- 1. Student Status Enum & Teacher Enrollment Policies
-- ============================================================================
alter type public.student_status add value if not exists 'pending_approval';

-- Update RLS policies on public.students
do $$ begin
  execute 'drop policy if exists "Students manageable by admins only" on public.students';
  execute 'drop policy if exists students_admin_all on public.students';
  execute 'drop policy if exists students_teacher_insert on public.students';
end $$;

-- Admins can perform all operations on students
create policy students_admin_all on public.students
  for all to authenticated
  using (public.is_admin())
  with check (public.is_admin());

-- Teachers can register new students into their own assigned classes with status 'pending_approval'
create policy students_teacher_insert on public.students
  for insert to authenticated
  with check (
    status = 'pending_approval'
    and class_id in (select public.my_class_ids())
  );

-- ============================================================================
-- 2. Director Approval RPC
-- ============================================================================
create or replace function public.approve_student_registration(
  p_student_id uuid,
  p_action text
) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_student public.students%rowtype;
  v_result jsonb;
begin
  -- Caller must be an active admin
  if not public.is_admin() then
    raise exception 'غير مصرح: هذه العملية خاصة بالمدير فقط';
  end if;

  -- Fetch student record
  select * into v_student from public.students where id = p_student_id;
  if not found then
    raise exception 'لم يتم العثور على التلميذ';
  end if;

  if v_student.status <> 'pending_approval' then
    raise exception 'حالة التلميذ ليست بانتظار الاعتماد';
  end if;

  if p_action = 'approve' then
    update public.students
    set status = 'active'
    where id = p_student_id;

    -- Ensure student_progress record exists
    insert into public.student_progress (student_id)
    values (p_student_id)
    on conflict (student_id) do nothing;

    -- Audit log
    insert into public.audit_log (actor_id, action, table_name, record_id, new_data)
    values (
      auth.uid(),
      'approve_student_registration',
      'students',
      p_student_id::text,
      jsonb_build_object('status', 'active', 'student_no', v_student.student_no, 'class_id', v_student.class_id)
    );

    v_result := jsonb_build_object('success', true, 'action', 'approved', 'student_id', p_student_id);

  elsif p_action = 'reject' then
    update public.students
    set status = 'left'
    where id = p_student_id;

    -- Audit log
    insert into public.audit_log (actor_id, action, table_name, record_id, new_data)
    values (
      auth.uid(),
      'reject_student_registration',
      'students',
      p_student_id::text,
      jsonb_build_object('status', 'left', 'student_no', v_student.student_no, 'class_id', v_student.class_id)
    );

    v_result := jsonb_build_object('success', true, 'action', 'rejected', 'student_id', p_student_id);

  else
    raise exception 'إجراء غير صالح: يجب أن يكون approve أو reject';
  end if;

  return v_result;
end $$;

revoke all on function public.approve_student_registration(uuid, text) from public, anon;
grant execute on function public.approve_student_registration(uuid, text) to authenticated;

-- ============================================================================
-- 3. Profiles Enhancement & Self-Service Guard Update
-- ============================================================================
alter table public.profiles
  add column if not exists avatar_url text,
  add column if not exists bio text,
  add column if not exists whatsapp text;

create or replace function public.guard_profile_update() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  -- auth.uid() is null for service_role / SQL editor / triggers
  if auth.uid() is not null and not public.is_admin() then
    -- Strictly prevent non-admins from changing id, role, or is_active
    if new.id is distinct from old.id
       or new.role is distinct from old.role
       or new.is_active is distinct from old.is_active then
      raise exception 'غير مصرح: لا يمكنك تعديل الدور أو حالة الحساب';
    end if;
  end if;
  return new;
end $$;

-- ============================================================================
-- 4. Storage Bucket Setup for Avatars
-- ============================================================================
insert into storage.buckets (id, name, public)
values ('avatars', 'avatars', true)
on conflict (id) do update set public = true;

do $$ begin
  execute 'drop policy if exists "Avatars are publicly viewable" on storage.objects';
  execute 'drop policy if exists "Users can upload their own avatar" on storage.objects';
  execute 'drop policy if exists "Users can update their own avatar" on storage.objects';
  execute 'drop policy if exists "Users can delete their own avatar" on storage.objects';
end $$;

create policy "Avatars are publicly viewable"
  on storage.objects for select
  using (bucket_id = 'avatars');

create policy "Users can upload their own avatar"
  on storage.objects for insert to authenticated
  with check (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

create policy "Users can update their own avatar"
  on storage.objects for update to authenticated
  using (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = auth.uid()::text
  )
  with check (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

create policy "Users can delete their own avatar"
  on storage.objects for delete to authenticated
  using (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = auth.uid()::text
  );
