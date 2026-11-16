-- 0013_fix_recitation_progress_generate_series.sql
-- Fix Postgres 17 function generate_series(smallint, smallint) ambiguity error when saving recitations
-- and extend progress recomputation trigger to handle deletions.

-- ============================================================================
-- 1. recalculate_student_progress: explicit cast to integer for generate_series
-- ============================================================================
create or replace function public.recalculate_student_progress(p_student_id uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_memorized_ayahs int := 0;
  v_memorized_thumns smallint := 0;
  v_memorized_rubs smallint := 0;
  v_memorized_hizbs smallint := 0;
  v_pages_touched smallint := 0;
  v_last_ayah_id smallint := null;
  v_last_date date := null;
begin
  -- Identify all ayahs from passing 'new' recitations
  with passing_new as (
    select r.from_ayah_id, r.to_ayah_id, r.session_date, r.created_at
    from public.recitations r
    join public.grade_scale g on r.grade_code = g.code
    where r.student_id = p_student_id
      and r.kind = 'new'
      and g.is_passing = true
  ),
  distinct_ayahs as (
    select distinct a as ayah_id
    from passing_new,
    generate_series(from_ayah_id::int, to_ayah_id::int) as a
  ),
  last_new as (
    select to_ayah_id, session_date
    from passing_new
    order by session_date desc, created_at desc
    limit 1
  )
  select
    coalesce((select count(*) from distinct_ayahs), 0),
    coalesce((
      select count(*)::smallint
      from (
        select qa.thumn
        from public.quran_ayahs qa
        where qa.ayah_id in (select ayah_id from distinct_ayahs)
        group by qa.thumn
        having count(*) = (select n from public.v_thumn_sizes v where v.thumn = qa.thumn)
      ) t
    ), 0::smallint),
    coalesce((
      select count(*)::smallint
      from (
        select qa.rub
        from public.quran_ayahs qa
        where qa.ayah_id in (select ayah_id from distinct_ayahs)
        group by qa.rub
        having count(*) = (select n from public.v_rub_sizes v where v.rub = qa.rub)
      ) r
    ), 0::smallint),
    coalesce((
      select count(*)::smallint
      from (
        select qa.hizb
        from public.quran_ayahs qa
        where qa.ayah_id in (select ayah_id from distinct_ayahs)
        group by qa.hizb
        having count(*) = (select n from public.v_hizb_sizes v where v.hizb = qa.hizb)
      ) h
    ), 0::smallint),
    coalesce((
      select count(distinct qa.page)::smallint
      from public.quran_ayahs qa
      where qa.ayah_id in (select ayah_id from distinct_ayahs)
    ), 0::smallint),
    (select to_ayah_id from last_new),
    (select session_date from last_new)
  into
    v_memorized_ayahs,
    v_memorized_thumns,
    v_memorized_rubs,
    v_memorized_hizbs,
    v_pages_touched,
    v_last_ayah_id,
    v_last_date;

  insert into public.student_progress (
    student_id,
    memorized_ayahs,
    memorized_thumns,
    memorized_rubs,
    memorized_hizbs,
    pages_touched,
    last_new_ayah_id,
    last_new_date,
    updated_at
  ) values (
    p_student_id,
    v_memorized_ayahs,
    v_memorized_thumns,
    v_memorized_rubs,
    v_memorized_hizbs,
    v_pages_touched,
    v_last_ayah_id,
    v_last_date,
    now()
  )
  on conflict (student_id) do update set
    memorized_ayahs = excluded.memorized_ayahs,
    memorized_thumns = excluded.memorized_thumns,
    memorized_rubs = excluded.memorized_rubs,
    memorized_hizbs = excluded.memorized_hizbs,
    pages_touched = excluded.pages_touched,
    last_new_ayah_id = excluded.last_new_ayah_id,
    last_new_date = excluded.last_new_date,
    updated_at = now();
end;
$$;

revoke all on function public.recalculate_student_progress(uuid) from public, anon, authenticated;

-- ============================================================================
-- 2. get_student_memorization_range: explicit cast to integer for generate_series
-- ============================================================================
create or replace function public.get_student_memorization_range(p_student_id uuid)
returns jsonb
language plpgsql
stable
security invoker
set search_path = public
as $$
declare
  v_ranges jsonb;
begin
  with passing_ayahs as (
    select distinct a as ayah_id
    from public.recitations r
    join public.grade_scale g on r.grade_code = g.code
    cross join generate_series(r.from_ayah_id::int, r.to_ayah_id::int) as a
    where r.student_id = p_student_id
      and r.kind = 'new'
      and g.is_passing = true
  ),
  grouped as (
    select
      ayah_id,
      ayah_id - row_number() over (order by ayah_id) as grp
    from passing_ayahs
  ),
  ranges as (
    select min(ayah_id) as from_ayah_id, max(ayah_id) as to_ayah_id
    from grouped
    group by grp
    order by from_ayah_id
  )
  select coalesce(jsonb_agg(jsonb_build_object('from', from_ayah_id, 'to', to_ayah_id)), '[]'::jsonb)
  into v_ranges
  from ranges;

  return v_ranges;
end;
$$;

revoke all on function public.get_student_memorization_range(uuid) from public, anon;
grant execute on function public.get_student_memorization_range(uuid) to authenticated;

-- ============================================================================
-- 3. fn_recompute_student_progress: support INSERT, UPDATE, and DELETE
-- ============================================================================
create or replace function public.fn_recompute_student_progress()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  perform public.recalculate_student_progress(coalesce(NEW.student_id, OLD.student_id));
  return coalesce(NEW, OLD);
end;
$$;

revoke all on function public.fn_recompute_student_progress() from public, anon, authenticated;

create or replace trigger trg_recompute_student_progress
  after insert or update or delete on public.recitations
  for each row
  execute function public.fn_recompute_student_progress();
