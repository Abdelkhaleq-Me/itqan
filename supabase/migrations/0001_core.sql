-- 0001_core.sql
-- Core schemas: enums, school settings, profiles, classes, students, notes

-- 1. Enum types
create type user_role as enum ('admin', 'teacher');
create type student_status as enum ('active', 'paused', 'graduated', 'left');
create type attendance_status as enum ('present', 'absent', 'late', 'excused');
create type recitation_kind as enum ('new', 'near_review', 'far_review');

-- 2. Profiles (linked to auth.users)
create table profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  username text not null unique,
  role user_role not null default 'teacher',
  phone text,
  is_active boolean not null default true,
  must_change_password boolean not null default true,
  created_at timestamptz not null default now()
);

-- 3. School settings singleton
create table school_settings (
  id smallint primary key default 1 check (id = 1),
  school_name text not null default 'المدرسة القرآنية',
  school_days smallint[] not null default '{0,1,2,3,4}', -- الأحد إلى الخميس
  week_start smallint not null default 0,                -- الأحد
  sessions_per_day smallint not null default 1,
  edit_window_days smallint not null default 3,
  absence_alert_streak smallint not null default 3,
  no_recitation_alert_days smallint not null default 7,
  excused_counts_as_absent boolean not null default false
);

insert into school_settings default values;

-- 4. Holidays
create table holidays (
  holiday_date date primary key,
  label text not null
);

-- 5. Grade scale
create table grade_scale (
  code text primary key,
  label_ar text not null,
  score smallint not null check (score between 0 and 100),
  is_passing boolean not null,
  sort_order smallint not null
);

insert into grade_scale (code, label_ar, score, is_passing, sort_order) values
  ('excellent', 'ممتاز', 95, true, 1),
  ('very_good', 'جيد جداً', 85, true, 2),
  ('good', 'جيد', 75, true, 3),
  ('acceptable', 'مقبول', 60, true, 4),
  ('weak', 'ضعيف', 40, false, 5);

-- 6. Classes
create table classes (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  level_order smallint not null,
  description text,
  target_from_ayah_id smallint,
  target_to_ayah_id smallint,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

-- 7. Class teachers mapping
create table class_teachers (
  class_id uuid not null references classes(id) on delete cascade,
  teacher_id uuid not null references profiles(id) on delete cascade,
  assigned_at timestamptz not null default now(),
  primary key (class_id, teacher_id)
);

-- 8. Students
create table students (
  id uuid primary key default gen_random_uuid(),
  student_no int generated always as identity unique,
  full_name text not null,
  birth_date date,
  guardian_name text,
  guardian_phone text,
  class_id uuid references classes(id),
  status student_status not null default 'active',
  enrolled_on date not null default current_date,
  notes text,
  created_at timestamptz not null default now()
);

-- 9. Student class history
create table student_class_history (
  id bigint generated always as identity primary key,
  student_id uuid not null references students(id) on delete cascade,
  from_class_id uuid references classes(id),
  to_class_id uuid references classes(id),
  moved_at timestamptz not null default now(),
  moved_by uuid references profiles(id)
);

-- 10. Student notes
create table student_notes (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references students(id) on delete cascade,
  author_id uuid not null references profiles(id),
  body text not null,
  created_at timestamptz not null default now()
);
