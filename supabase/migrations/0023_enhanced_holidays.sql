-- Migration 0023: Enhanced holidays support for multi-day and annual recurring holidays
-- ============================================================================
-- 1. Upgrade holidays table structure
-- ============================================================================

alter table public.holidays
  add column if not exists id uuid default gen_random_uuid(),
  add column if not exists start_date date,
  add column if not exists end_date date,
  add column if not exists is_annual boolean not null default false,
  add column if not exists created_at timestamptz not null default now();

-- Backfill any existing records
update public.holidays
set start_date = coalesce(start_date, holiday_date),
    end_date = coalesce(end_date, holiday_date),
    id = coalesce(id, gen_random_uuid())
where start_date is null or end_date is null;

-- Set NOT NULL and constraints
alter table public.holidays
  alter column start_date set not null,
  alter column end_date set not null;

alter table public.holidays
  drop constraint if exists holidays_date_range_check;

alter table public.holidays
  add constraint holidays_date_range_check check (end_date >= start_date);

-- Migrate primary key from holiday_date to id
alter table public.holidays drop constraint if exists holidays_pkey;
alter table public.holidays add primary key (id);
alter table public.holidays alter column holiday_date drop not null;

-- Synchronize legacy holiday_date column with start_date
create or replace function public.sync_holiday_date()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  new.holiday_date := new.start_date;
  return new;
end;
$$;

revoke all on function public.sync_holiday_date() from public, anon;
grant execute on function public.sync_holiday_date() to authenticated;

drop trigger if exists trg_sync_holiday_date on public.holidays;
create trigger trg_sync_holiday_date
before insert or update on public.holidays
for each row
execute function public.sync_holiday_date();

-- ============================================================================
-- 2. Update is_school_day function to support multi-day and annual holidays
-- ============================================================================

create or replace function public.is_school_day(p_date date) returns boolean
language sql stable set search_path = public as $$
  select coalesce(extract(dow from p_date)::int = any ((select school_days from public.school_settings where id = 1)::int[]), false)
         and not exists (
           select 1 from public.holidays h
           where (
             -- Non-annual: specific date range
             (not h.is_annual and p_date between h.start_date and h.end_date)
             or
             -- Annual recurring: compare month and day
             (h.is_annual and (
               case
                 when to_char(h.start_date, 'MM-DD') <= to_char(h.end_date, 'MM-DD') then
                   to_char(p_date, 'MM-DD') between to_char(h.start_date, 'MM-DD') and to_char(h.end_date, 'MM-DD')
                 else
                   to_char(p_date, 'MM-DD') >= to_char(h.start_date, 'MM-DD') or
                   to_char(p_date, 'MM-DD') <= to_char(h.end_date, 'MM-DD')
               end
             ))
           )
         )
$$;

revoke all on function public.is_school_day(date) from public, anon;
grant execute on function public.is_school_day(date) to authenticated;
