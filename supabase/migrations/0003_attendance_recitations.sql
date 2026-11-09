-- 0003_attendance_recitations.sql
-- Attendance, recitations, releases, and audit log

-- 1. Attendance
create table attendance (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references students(id) on delete cascade,
  class_id uuid not null references classes(id),
  session_date date not null default current_date,
  session smallint not null default 1,
  status attendance_status not null,
  note text,
  recorded_by uuid references profiles(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (student_id, session_date, session)
);

-- 2. Recitations
create table recitations (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references students(id) on delete cascade,
  class_id uuid not null references classes(id),
  session_date date not null default current_date,
  session smallint not null default 1,
  kind recitation_kind not null,
  from_ayah_id smallint not null references quran_ayahs(ayah_id),
  to_ayah_id smallint not null references quran_ayahs(ayah_id),
  grade_code text not null references grade_scale(code),
  mistakes smallint not null default 0 check (mistakes >= 0),
  hesitations smallint not null default 0 check (hesitations >= 0),
  note text,
  recorded_by uuid references profiles(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (to_ayah_id >= from_ayah_id)
);

-- 3. Core indexes
create index idx_recitations_student_date on recitations (student_id, session_date desc);
create index idx_recitations_class_date on recitations (class_id, session_date);
create index idx_attendance_class_date on attendance (class_id, session_date);
create index idx_students_active_class on students (class_id) where status = 'active';

-- 4. Application releases (APK outside Google Play)
create table app_releases (
  id serial primary key,
  version_name text not null,
  build_number int not null unique,
  min_supported_build int not null default 1,
  apk_url text not null,
  notes text,
  created_at timestamptz not null default now()
);

-- 5. Audit log
create table audit_log (
  id bigint generated always as identity primary key,
  actor_id uuid references profiles(id),
  action text not null,
  table_name text not null,
  record_id text,
  old_data jsonb,
  new_data jsonb,
  at timestamptz not null default now()
);
