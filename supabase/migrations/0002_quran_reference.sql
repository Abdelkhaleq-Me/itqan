-- 0002_quran_reference.sql
-- Warsh Quran Reference Tables (6214 ayahs, 480 thumns, 604 pages) and student progress

-- 1. Surahs reference table
create table surahs (
  surah_no smallint primary key,
  name_ar text not null,
  ayah_count smallint not null,
  first_ayah_id smallint not null
);

-- 2. Quran ayahs reference table (Warsh narration - Madani al-Akhir count)
create table quran_ayahs (
  ayah_id smallint primary key,          -- ترتيب الآية لورش (1..6214)
  surah_no smallint not null references surahs(surah_no),
  ayah_no smallint not null,
  thumn smallint not null check (thumn between 1 and 480),
  page smallint not null check (page between 1 and 604),
  rub smallint generated always as (((thumn + 1) / 2)::smallint) stored,
  hizb smallint generated always as (((thumn + 7) / 8)::smallint) stored,
  juz  smallint generated always as (((thumn + 15) / 16)::smallint) stored,
  unique (surah_no, ayah_no)
);

create index idx_quran_ayahs_thumn on quran_ayahs (thumn);
create index idx_quran_ayahs_rub on quran_ayahs (rub);
create index idx_quran_ayahs_hizb on quran_ayahs (hizb);
create index idx_quran_ayahs_page on quran_ayahs (page);

-- 3. Division size views
create view v_thumn_sizes as select thumn, count(*)::int as n from quran_ayahs group by thumn;
create view v_rub_sizes   as select rub,   count(*)::int as n from quran_ayahs group by rub;
create view v_hizb_sizes  as select hizb,  count(*)::int as n from quran_ayahs group by hizb;

-- 4. Connect classes target ayahs to quran_ayahs
alter table classes
  add foreign key (target_from_ayah_id) references quran_ayahs(ayah_id),
  add foreign key (target_to_ayah_id) references quran_ayahs(ayah_id);

-- 5. Student progress
create table student_progress (
  student_id uuid primary key references students(id) on delete cascade,
  memorized_ayahs int not null default 0,
  memorized_thumns smallint not null default 0,  -- أثمان مكتملة لورش (من 480)
  memorized_rubs smallint not null default 0,    -- أرباع مكتملة (من 240)
  memorized_hizbs smallint not null default 0,   -- أحزاب مكتملة (من 60)
  pages_touched smallint not null default 0,
  last_new_ayah_id smallint references quran_ayahs(ayah_id),
  last_new_date date,
  updated_at timestamptz not null default now()
);
