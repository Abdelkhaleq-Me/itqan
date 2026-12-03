import { corsHeaders } from '../_shared/cors.ts';
import { verifyAdminCaller } from '../_shared/auth.ts';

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
    const isActive = body.is_active as boolean | undefined;

    if (!userId || typeof isActive !== 'boolean') {
      return new Response(
        JSON.stringify({
          error: 'معرف المستخدم (user_id) وحالة التفعيل (is_active) مطلوبة',
        }),
        {
          status: 400,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        }
      );
    }

    // Prevent admin from deactivating themselves
    if (userId === context!.userId && !isActive) {
      return new Response(
        JSON.stringify({ error: 'لا يمكن للمدير تعطيل حسابه الشخصي' }),
        {
          status: 400,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        }
      );
    }

    const adminClient = context!.adminClient;

    // 3. Update auth ban status via Supabase Auth Admin API
    const { error: authBanError } = await adminClient.auth.admin.updateUserById(
      userId,
      { ban_duration: isActive ? 'none' : '876000h' }
    );

    if (authBanError) {
      return new Response(
        JSON.stringify({
          error: 'فشل تحديث حالة المصادقة: ' + authBanError.message,
        }),
        {
          status: 500,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        }
      );
    }

    // 4. Update profiles table
    const { data: updatedProfile, error: updateError } = await adminClient
      .from('profiles')
      .update({ is_active: isActive })
      .eq('id', userId)
      .select('id, full_name, username, role, is_active')
      .single();

    if (updateError) {
      // Rollback auth ban if profiles update fails to keep state consistent
      await adminClient.auth.admin.updateUserById(userId, {
        ban_duration: isActive ? '876000h' : 'none',
      });

      return new Response(
        JSON.stringify({
          error: 'فشل تحديث حالة الحساب: ' + updateError.message,
        }),
        {
          status: 500,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        }
      );
    }

    return new Response(
      JSON.stringify({
        message: isActive ? 'تم تفعيل الحساب بنجاح' : 'تم تعطيل الحساب بنجاح',
        profile: updatedProfile,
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
