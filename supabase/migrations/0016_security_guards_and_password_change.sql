-- Migration 0016: Security Guards and Password Change
-- ============================================================================
-- 1. Updates guard_profile_update trigger on public.profiles:
--    - Strictly prevents direct updates to 'username' for ANY user (admin or teacher)
--      because username is tied to auth.users.email (username@school.local).
--    - Strictly prevents non-admins from changing id, role, or is_active.
--    - Strictly prevents non-admins from changing must_change_password directly,
--      unless authorized via the local transaction variable 'app.completing_password_change'.
-- 2. Creates complete_password_change() RPC:
--    - SECURITY DEFINER, executes within public search path.
--    - Enables app.completing_password_change locally for the transaction,
--      marks must_change_password = false for auth.uid(), clears local setting,
--      and returns the updated user profile as jsonb.
-- ============================================================================

create or replace function public.guard_profile_update()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if auth.uid() is not null then
    -- Strictly prevent updating username directly because it is tied to auth.users.email
    if new.username is distinct from old.username then
      raise exception 'غير مصرح: لا يمكن تغيير اسم المستخدم المرتبط ببيانات الدخول';
    end if;

    if not public.is_admin() then
      -- Strictly prevent non-admins from modifying identity, role, or active status
      if new.id is distinct from old.id
         or new.role is distinct from old.role
         or new.is_active is distinct from old.is_active then
        raise exception 'غير مصرح: لا يمكنك تعديل الدور أو حالة الحساب';
      end if;

      -- Strictly prevent bypassing forced password change directly via PostgREST
      if new.must_change_password is distinct from old.must_change_password
         and coalesce(current_setting('app.completing_password_change', true), '') <> 'true' then
        raise exception 'غير مصرح: لا يمكن تعديل حالة كلمة السر مباشرة';
      end if;
    end if;
  end if;
  return new;
end;
$$;

create or replace function public.complete_password_change()
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_profile public.profiles;
begin
  if auth.uid() is null then
    raise exception 'غير مصرح: يلزم تسجيل الدخول';
  end if;

  -- Enable local bypass flag within the current transaction only
  perform set_config('app.completing_password_change', 'true', true);

  update public.profiles
  set must_change_password = false
  where id = auth.uid()
  returning * into v_profile;

  perform set_config('app.completing_password_change', 'false', true);

  -- Also update auth.users raw_app_meta_data so it stays in sync
  update auth.users
  set raw_app_meta_data = coalesce(raw_app_meta_data, '{}'::jsonb) || jsonb_build_object('must_change_password', false)
  where id = auth.uid();

  return to_jsonb(v_profile);
end;
$$;

revoke all on function public.complete_password_change() from public, anon;
grant execute on function public.complete_password_change() to authenticated;
