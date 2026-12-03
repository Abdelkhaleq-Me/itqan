// Standard CORS headers for Supabase Edge Functions
// Security Architecture Note:
// 1. For Android/native clients (the primary platform in DECISIONS.md), ALLOWED_ORIGIN defaults to ''
//    which provides strict security by preventing unauthorized browser-based cross-origin requests.
// 2. If a web management dashboard or client is hosted in the future, configure the ALLOWED_ORIGIN secret
//    in the Supabase project dashboard (e.g. ALLOWED_ORIGIN=https://admin.itqan.school) to permit web clients.
const allowedOrigin = Deno.env.get('ALLOWED_ORIGIN')?.trim() || '';

export const corsHeaders = {
  'Access-Control-Allow-Origin': allowedOrigin,
  'Access-Control-Allow-Headers':
    'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'POST, GET, OPTIONS',
};
