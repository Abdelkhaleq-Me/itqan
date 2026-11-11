-- Bootstrap Primary Admin in auth.users, public.profiles, and auth.identities
do $$
declare
  v_admin_id uuid := gen_random_uuid();
  v_encrypted_pw text := extensions.crypt('admin123', extensions.gen_salt('bf'));
begin
  -- 1. Create auth user if not exists (username: admin -> admin@school.local)
  if not exists (select 1 from auth.users where email = 'admin@school.local') then
    insert into auth.users (
      id,
      instance_id,
      email,
      encrypted_password,
      email_confirmed_at,
      raw_app_meta_data,
      raw_user_meta_data,
      created_at,
      updated_at,
      role,
      aud,
      is_sso_user,
      is_anonymous,
      confirmation_token,
      recovery_token,
      email_change_token_new,
      email_change
    ) values (
      v_admin_id,
      '00000000-0000-0000-0000-000000000000',
      'admin@school.local',
      v_encrypted_pw,
      now(),
      '{"provider":"email","providers":["email"]}',
      '{"full_name":"الشيخ","username":"admin"}',
      now(),
      now(),
      'authenticated',
      'authenticated',
      false,
      false,
      '',
      '',
      '',
      ''
    );

    -- 2. Insert into public.profiles
    insert into public.profiles (
      id,
      full_name,
      username,
      role,
      phone,
      is_active,
      must_change_password
    ) values (
      v_admin_id,
      'الشيخ',
      'admin',
      'admin',
      null,
      true,
      false -- Can log in directly without forced password change
    ) on conflict (id) do update set
      role = 'admin',
      is_active = true;

    -- 3. Insert into auth.identities for GoTrue password authentication
    insert into auth.identities (
      id,
      user_id,
      identity_data,
      provider,
      provider_id,
      last_sign_in_at,
      created_at,
      updated_at
    ) values (
      v_admin_id,
      v_admin_id,
      format('{"sub":"%s","email":"%s"}', v_admin_id::text, 'admin@school.local')::jsonb,
      'email',
      v_admin_id::text,
      now(),
      now(),
      now()
    ) on conflict (provider_id, provider) do nothing;

    raise notice 'Admin account created successfully: username=admin, password=ItqanAdmin2026!';
  else
    -- If already exists, ensure admin role and active status
    update public.profiles
    set role = 'admin', is_active = true
    where username = 'admin';
    raise notice 'Admin account already exists. Updated role to admin.';
  end if;
end $$;
