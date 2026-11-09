-- 0004_triggers.sql
-- Database triggers and business rules enforcement

-- 1. Teacher class limit (maximum 2 classes per teacher)
create or replace function fn_limit_teacher_classes() returns trigger as $$
begin
  if (select count(*) from class_teachers where teacher_id = NEW.teacher_id) >= 2 then
    raise exception 'لا يمكن للمعلم أن يتولى أكثر من طبقتين في نفس الوقت';
  end if;
  return NEW;
end;
$$ language plpgsql;

create trigger trg_limit_teacher_classes
  before insert on class_teachers
  for each row
  execute function fn_limit_teacher_classes();

-- 2. Audit student class changes
create or replace function fn_log_student_class_change() returns trigger as $$
begin
  if OLD.class_id is distinct from NEW.class_id then
    insert into student_class_history (student_id, from_class_id, to_class_id, moved_at, moved_by)
    values (NEW.id, OLD.class_id, NEW.class_id, now(), auth.uid());
  end if;
  return NEW;
end;
$$ language plpgsql security definer;

create trigger trg_log_student_class_change
  before update on students
  for each row
  execute function fn_log_student_class_change();

-- 3. Automatic updated_at timestamps
create or replace function fn_update_timestamps() returns trigger as $$
begin
  NEW.updated_at = now();
  return NEW;
end;
$$ language plpgsql;

create trigger trg_update_attendance_timestamp
  before update on attendance
  for each row
  execute function fn_update_timestamps();

create trigger trg_update_recitations_timestamp
  before update on recitations
  for each row
  execute function fn_update_timestamps();

-- 4. Recompute student progress after new recitations
create or replace function recalculate_student_progress(p_student_id uuid) returns void as $$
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
    from recitations r
    join grade_scale g on r.grade_code = g.code
    where r.student_id = p_student_id
      and r.kind = 'new'
      and g.is_passing = true
  ),
  distinct_ayahs as (
    select distinct a as ayah_id
    from passing_new,
    generate_series(from_ayah_id, to_ayah_id) as a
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
        from quran_ayahs qa
        where qa.ayah_id in (select ayah_id from distinct_ayahs)
        group by qa.thumn
        having count(*) = (select n from v_thumn_sizes v where v.thumn = qa.thumn)
      ) t
    ), 0::smallint),
    coalesce((
      select count(*)::smallint
      from (
        select qa.rub
        from quran_ayahs qa
        where qa.ayah_id in (select ayah_id from distinct_ayahs)
        group by qa.rub
        having count(*) = (select n from v_rub_sizes v where v.rub = qa.rub)
      ) r
    ), 0::smallint),
    coalesce((
      select count(*)::smallint
      from (
        select qa.hizb
        from quran_ayahs qa
        where qa.ayah_id in (select ayah_id from distinct_ayahs)
        group by qa.hizb
        having count(*) = (select n from v_hizb_sizes v where v.hizb = qa.hizb)
      ) h
    ), 0::smallint),
    coalesce((
      select count(distinct qa.page)::smallint
      from quran_ayahs qa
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

  insert into student_progress (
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
$$ language plpgsql security definer;

create or replace function fn_recompute_student_progress() returns trigger as $$
begin
  perform recalculate_student_progress(NEW.student_id);
  return NEW;
end;
$$ language plpgsql security definer;

create trigger trg_recompute_student_progress
  after insert or update on recitations
  for each row
  execute function fn_recompute_student_progress();
