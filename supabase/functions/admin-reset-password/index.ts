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
    const userId = body.user_id as string | undefined;
    const rawTempPassword = body.new_temp_password as string | undefined;

    if (!userId) {
      return new Response(
        JSON.stringify({ error: 'معرف المستخدم (user_id) مطلوب' }),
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

    const adminClient = context!.adminClient;

    // 3. Verify target profile exists in profiles table
    const { data: targetProfile, error: profileLookupError } = await adminClient
      .from('profiles')
      .select('id, full_name, username')
      .eq('id', userId)
      .maybeSingle();

    if (profileLookupError || !targetProfile) {
      return new Response(
        JSON.stringify({
          error: 'المستخدم المطلوب غير موجود في سجلات المدرسة',
        }),
        {
          status: 404,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        }
      );
    }

    // 4. Update password in Supabase Auth via Admin API
    const { error: authUpdateError } =
      await adminClient.auth.admin.updateUserById(userId, {
        password: tempPassword,
      });

    if (authUpdateError) {
      return new Response(
        JSON.stringify({
          error:
            authUpdateError.message || 'فشل تحديث كلمة السر في نظام المصادقة',
        }),
        {
          status: 400,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        }
      );
    }

    // 5. Set must_change_password = true in profiles table
    const { data: updatedProfile, error: profileUpdateError } = await adminClient
      .from('profiles')
      .update({ must_change_password: true })
      .eq('id', userId)
      .select('id')
      .single();

    if (profileUpdateError || !updatedProfile) {
      return new Response(
        JSON.stringify({
          error:
            'فشل تحديث حالة الملف الشخصي: ' +
            (profileUpdateError?.message || 'لم يتم العثور على السجل'),
        }),
        {
          status: 500,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        }
      );
    }

    return new Response(
      JSON.stringify({
        message: 'تمت إعادة تعيين كلمة السر بنجاح',
        user_id: userId,
        temp_password: tempPassword,
      }),
      {
        status: 200,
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
