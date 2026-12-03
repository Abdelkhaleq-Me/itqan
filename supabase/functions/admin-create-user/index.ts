import { corsHeaders } from '../_shared/cors.ts';
import { verifyAdminCaller } from '../_shared/auth.ts';

function generateRandomPassword(length = 10): string {
  const chars =
    'abcdefghjkmnpqrstuvwxyzABCDEFGHJKMNPQRSTUVWXYZ23456789!@#$%';
  const randomBytes = new Uint32Array(length);
  crypto.getRandomValues(randomBytes);
  let result = '';
  for (let i = 0; i < length; i++) {
    result += chars[randomBytes[i] % chars.length];
  }
  return result;
}

Deno.serve(async (req) => {
  // Handle CORS preflight
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  try {
    // 1. Verify caller is an active admin
    const { context, errorResponse } = await verifyAdminCaller(req);
    if (errorResponse) return errorResponse;

    // 2. Parse request body
    const body = await req.json();
    const rawUsername = body.username as string | undefined;
    const rawFullName = body.full_name as string | undefined;
    const rawRole = (body.role as string | undefined) || 'teacher';
    const rawPhone = body.phone as string | undefined;
    const rawTempPassword = body.temp_password as string | undefined;

    if (!rawUsername || !rawFullName) {
      return new Response(
        JSON.stringify({ error: 'اسم المستخدم والاسم الكامل حقول إجبارية' }),
        {
          status: 400,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        }
      );
    }

    const cleanUsername = rawUsername.trim().toLowerCase();
    const cleanFullName = rawFullName.trim();
    const cleanRole = rawRole.trim().toLowerCase();

    // Validate username format (lowercase alphanumeric and underscore, 3-30 chars)
    const usernameRegex = /^[a-z0-9_]{3,30}$/;
    if (!usernameRegex.test(cleanUsername)) {
      return new Response(
        JSON.stringify({
          error:
            'اسم المستخدم يجب أن يتكون من 3 إلى 30 حرفاً (أحرف إنجليزية، أرقام، أو شرطة سفلية فقط)',
        }),
        {
          status: 400,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        }
      );
    }

    if (!['teacher', 'admin'].includes(cleanRole)) {
      return new Response(
        JSON.stringify({ error: 'الدور المحدد غير صالح (يجب أن يكون teacher أو admin)' }),
        {
          status: 400,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        }
      );
    }

    if (
      rawTempPassword &&
      rawTempPassword.length > 0 &&
      rawTempPassword.length < 8
    ) {
      return new Response(
        JSON.stringify({ error: 'كلمة السر المؤقتة يجب ألا تقل عن 8 أحرف' }),
        {
          status: 400,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        }
      );
    }

    const tempPassword = rawTempPassword || generateRandomPassword(10);

    const email = `${cleanUsername}@school.local`;

    const adminClient = context!.adminClient;

    // 3. Check if username already exists in profiles
    const { data: existingProfile } = await adminClient
      .from('profiles')
      .select('id')
      .eq('username', cleanUsername)
      .maybeSingle();

    if (existingProfile) {
      return new Response(
        JSON.stringify({ error: 'اسم المستخدم مسجل مسبقاً' }),
        {
          status: 409,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        }
      );
    }

    // 4. Create user in Supabase Auth via admin API
    const { data: authData, error: authError } =
      await adminClient.auth.admin.createUser({
        email,
        password: tempPassword,
        email_confirm: true,
        app_metadata: {
          role: cleanRole,
        },
        user_metadata: {
          full_name: cleanFullName,
          username: cleanUsername,
        },
      });

    if (authError || !authData.user) {
      return new Response(
        JSON.stringify({
          error: authError?.message || 'فشل إنشاء حساب المستخدم في النظام',
        }),
        {
          status: 400,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        }
      );
    }

    const userId = authData.user.id;

    // 5. Insert row into profiles table
    const { data: profileData, error: profileInsertError } = await adminClient
      .from('profiles')
      .insert({
        id: userId,
        full_name: cleanFullName,
        username: cleanUsername,
        role: cleanRole,
        phone: rawPhone?.trim() || null,
        is_active: true,
        must_change_password: true,
      })
      .select()
      .single();

    if (profileInsertError) {
      // Rollback: delete the auth user if profile insertion failed
      await adminClient.auth.admin.deleteUser(userId);

      return new Response(
        JSON.stringify({
          error: 'فشل حفظ الملف الشخصي: ' + profileInsertError.message,
        }),
        {
          status: 500,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        }
      );
    }

    return new Response(
      JSON.stringify({
        message: 'تم إنشاء المستخدم بنجاح',
        profile: profileData,
        temp_password: tempPassword,
      }),
      {
        status: 201,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      }
    );
  } catch (err) {
    return new Response(
      JSON.stringify({
        error: err instanceof Error ? err.message : 'حدث خطأ غير متوقع',
      }),
      {
        status: 500,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      }
    );
  }
});
