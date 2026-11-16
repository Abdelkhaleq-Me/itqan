-- Migration 0019: Update default school settings and reset operational data
-- ============================================================================
-- 1. Update school_settings table column defaults
-- ============================================================================
alter table public.school_settings
  alter column school_name set default 'مدرسة الشيخ الحاج عبدالحي داحيا',
  alter column week_start set default 6,
  alter column school_days set default '{6,0,1,2,3}';

-- Update current singleton row
update public.school_settings
set school_name = 'مدرسة الشيخ الحاج عبدالحي داحيا',
    week_start = 6,
    school_days = '{6,0,1,2,3}'
where id = 1;

-- ============================================================================
-- 2. Maintenance helper procedure to purge demo operational data
-- ============================================================================
create or replace function public.reset_school_operational_data()
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  -- Clear all operational data tables
  delete from public.audit_log;
  delete from public.recitations;
  delete from public.attendance;
  delete from public.student_notes;
  delete from public.student_progress;
  delete from public.student_class_history;
  delete from public.students;
  delete from public.class_teachers;
  delete from public.classes;
  delete from public.holidays;

  -- Remove non-admin users
  delete from auth.users where email <> 'admin@school.local';
  delete from public.profiles where username <> 'admin';

  -- Update admin user credentials and state
  update auth.users
  set encrypted_password = extensions.crypt('admin123', extensions.gen_salt('bf')),
      raw_user_meta_data = jsonb_build_object('full_name', 'الشيخ الحاج عبدالحي داحيا', 'username', 'admin'),
      raw_app_meta_data = jsonb_build_object('provider', 'email', 'providers', array['email'], 'role', 'admin', 'must_change_password', false),
      email_confirmed_at = coalesce(email_confirmed_at, now())
  where email = 'admin@school.local';

  update public.profiles
  set full_name = 'الشيخ الحاج عبدالحي داحيا',
      role = 'admin',
      is_active = true,
      must_change_password = false,
      phone = null,
      avatar_url = null,
      bio = null
  where username = 'admin';
end;
$$;
