import { createClient, SupabaseClient } from 'npm:@supabase/supabase-js@2';
import { corsHeaders } from './cors.ts';

export interface AdminCallerContext {
  userId: string;
  adminClient: SupabaseClient;
  profile: {
    id: string;
    full_name: string;
    username: string;
    role: string;
    is_active: boolean;
  };
}

export async function verifyAdminCaller(
  req: Request
): Promise<{ context?: AdminCallerContext; errorResponse?: Response }> {
  const authHeader = req.headers.get('Authorization');
  if (!authHeader) {
    return {
      errorResponse: new Response(
        JSON.stringify({ error: 'Missing Authorization header' }),
        {
          status: 401,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        }
      ),
    };
  }

  const supabaseUrl = Deno.env.get('SUPABASE_URL');
  const supabaseAnonKey = Deno.env.get('SUPABASE_ANON_KEY');
  const supabaseServiceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY');

  if (!supabaseUrl || !supabaseAnonKey || !supabaseServiceRoleKey) {
    return {
      errorResponse: new Response(
        JSON.stringify({
          error:
            'Server misconfiguration: missing required Supabase environment variables',
        }),
        {
          status: 500,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        }
      ),
    };
  }

  // Validate user JWT with userClient
  const userClient = createClient(supabaseUrl, supabaseAnonKey, {
    global: { headers: { Authorization: authHeader } },
  });

  const {
    data: { user },
    error: authError,
  } = await userClient.auth.getUser();

  if (authError || !user) {
    return {
      errorResponse: new Response(
        JSON.stringify({ error: 'Unauthorized: Invalid or expired token' }),
        {
          status: 401,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        }
      ),
    };
  }

  // Use service role to check caller profile
  const adminClient = createClient(supabaseUrl, supabaseServiceRoleKey);
  const { data: profile, error: profileError } = await adminClient
    .from('profiles')
    .select('id, full_name, username, role, is_active')
    .eq('id', user.id)
    .single();

  if (profileError || !profile) {
    return {
      errorResponse: new Response(
        JSON.stringify({ error: 'Forbidden: Profile not found' }),
        {
          status: 403,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        }
      ),
    };
  }

  if (profile.role !== 'admin' || !profile.is_active) {
    return {
      errorResponse: new Response(
        JSON.stringify({
          error: 'Forbidden: Admin access required or account is inactive',
        }),
        {
          status: 403,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        }
      ),
    };
  }

  return {
    context: {
      userId: user.id,
      adminClient,
      profile,
    },
  };
}
