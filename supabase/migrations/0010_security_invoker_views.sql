-- 0010_security_invoker_views.sql
-- Set views to SECURITY INVOKER = true to comply with Supabase and Postgres 15+ best practices.

alter view public.v_thumn_sizes set (security_invoker = true);
alter view public.v_rub_sizes set (security_invoker = true);
alter view public.v_hizb_sizes set (security_invoker = true);
