-- 0006_rls.sql
-- Row Level Security (RLS) policies for all tables

-- 1. Helper functions
create or replace function is_admin() returns boolean as $$
  select exists(select 1 from profiles where id = auth.uid() and role = 'admin');
$$ language sql security definer stable;

create or replace function my_class_ids() returns setof uuid as $$
  select class_id from class_teachers where teacher_id = auth.uid();
$$ language sql security definer stable;

-- 2. profiles
alter table profiles enable row level security;

create policy "Profiles are viewable by authenticated users"
  on profiles for select
  to authenticated
  using (true);

create policy "Profiles insertable by admins only"
  on profiles for insert
  to authenticated
  with check (is_admin());

create policy "Profiles updatable by admin or self"
  on profiles for update
  to authenticated
  using (is_admin() or id = auth.uid())
  with check (is_admin() or id = auth.uid());

create policy "Profiles deletable by admins only"
  on profiles for delete
  to authenticated
  using (is_admin());

-- 3. school_settings
alter table school_settings enable row level security;

create policy "School settings viewable by authenticated users"
  on school_settings for select
  to authenticated
  using (true);

create policy "School settings editable by admins only"
  on school_settings for all
  to authenticated
  using (is_admin())
  with check (is_admin());

-- 4. holidays
alter table holidays enable row level security;

create policy "Holidays viewable by authenticated users"
  on holidays for select
  to authenticated
  using (true);

create policy "Holidays manageable by admins only"
  on holidays for all
  to authenticated
  using (is_admin())
  with check (is_admin());

-- 5. grade_scale (reference data: read-only)
alter table grade_scale enable row level security;

create policy "Grade scale viewable by authenticated users"
  on grade_scale for select
  to authenticated
  using (true);

-- 6. classes
alter table classes enable row level security;

create policy "Classes viewable by authenticated users"
  on classes for select
  to authenticated
  using (true);

create policy "Classes manageable by admins only"
  on classes for all
  to authenticated
  using (is_admin())
  with check (is_admin());

-- 7. class_teachers
alter table class_teachers enable row level security;

create policy "Class teachers viewable by authenticated users"
  on class_teachers for select
  to authenticated
  using (true);

create policy "Class teachers manageable by admins only"
  on class_teachers for all
  to authenticated
  using (is_admin())
  with check (is_admin());

-- 8. students
alter table students enable row level security;

create policy "Students viewable by admin or class teacher"
  on students for select
  to authenticated
  using (is_admin() or class_id in (select my_class_ids()));

create policy "Students manageable by admins only"
  on students for all
  to authenticated
  using (is_admin())
  with check (is_admin());

-- 9. student_progress
alter table student_progress enable row level security;

create policy "Student progress viewable by admin or class teacher"
  on student_progress for select
  to authenticated
  using (
    is_admin() or
    student_id in (select id from students where class_id in (select my_class_ids()))
  );

create policy "Student progress manageable by admins only"
  on student_progress for all
  to authenticated
  using (is_admin())
  with check (is_admin());

-- 10. attendance
alter table attendance enable row level security;

create policy "Attendance viewable by admin or class teacher"
  on attendance for select
  to authenticated
  using (is_admin() or class_id in (select my_class_ids()));

create policy "Attendance insertable by admin or assigned class teacher"
  on attendance for insert
  to authenticated
  with check (
    is_admin() or
    (class_id in (select my_class_ids()) and recorded_by = auth.uid())
  );

create policy "Attendance updatable by admin or teacher within edit window"
  on attendance for update
  to authenticated
  using (
    is_admin() or
    (
      class_id in (select my_class_ids()) and
      recorded_by = auth.uid() and
      session_date >= current_date - (select edit_window_days from school_settings where id = 1)
    )
  )
  with check (
    is_admin() or
    (
      class_id in (select my_class_ids()) and
      recorded_by = auth.uid() and
      session_date >= current_date - (select edit_window_days from school_settings where id = 1)
    )
  );

create policy "Attendance deletable by admins only"
  on attendance for delete
  to authenticated
  using (is_admin());

-- 11. recitations
alter table recitations enable row level security;

create policy "Recitations viewable by admin or class teacher"
  on recitations for select
  to authenticated
  using (is_admin() or class_id in (select my_class_ids()));

create policy "Recitations insertable by admin or assigned class teacher"
  on recitations for insert
  to authenticated
  with check (
    is_admin() or
    (class_id in (select my_class_ids()) and recorded_by = auth.uid())
  );

create policy "Recitations updatable by admin or teacher within edit window"
  on recitations for update
  to authenticated
  using (
    is_admin() or
    (
      class_id in (select my_class_ids()) and
      recorded_by = auth.uid() and
      session_date >= current_date - (select edit_window_days from school_settings where id = 1)
    )
  )
  with check (
    is_admin() or
    (
      class_id in (select my_class_ids()) and
      recorded_by = auth.uid() and
      session_date >= current_date - (select edit_window_days from school_settings where id = 1)
    )
  );

create policy "Recitations deletable by admins only"
  on recitations for delete
  to authenticated
  using (is_admin());

-- 12. surahs (reference data: read-only)
alter table surahs enable row level security;

create policy "Surahs viewable by authenticated users"
  on surahs for select
  to authenticated
  using (true);

-- 13. quran_ayahs (reference data: read-only)
alter table quran_ayahs enable row level security;

create policy "Quran ayahs viewable by authenticated users"
  on quran_ayahs for select
  to authenticated
  using (true);

-- 14. student_class_history
alter table student_class_history enable row level security;

create policy "Student class history viewable by admin or class teacher"
  on student_class_history for select
  to authenticated
  using (
    is_admin() or
    student_id in (select id from students where class_id in (select my_class_ids()))
  );

create policy "Student class history manageable by admins only"
  on student_class_history for all
  to authenticated
  using (is_admin())
  with check (is_admin());

-- 15. student_notes
alter table student_notes enable row level security;

create policy "Student notes viewable by admin or class teacher"
  on student_notes for select
  to authenticated
  using (
    is_admin() or
    student_id in (select id from students where class_id in (select my_class_ids()))
  );

create policy "Student notes insertable by admin or class teacher"
  on student_notes for insert
  to authenticated
  with check (
    is_admin() or
    (
      student_id in (select id from students where class_id in (select my_class_ids())) and
      author_id = auth.uid()
    )
  );

create policy "Student notes updatable by author or admin"
  on student_notes for update
  to authenticated
  using (is_admin() or author_id = auth.uid())
  with check (is_admin() or author_id = auth.uid());

create policy "Student notes deletable by admins only"
  on student_notes for delete
  to authenticated
  using (is_admin());

-- 16. app_releases
alter table app_releases enable row level security;

create policy "App releases viewable by authenticated users"
  on app_releases for select
  to authenticated
  using (true);

create policy "App releases manageable by admins only"
  on app_releases for all
  to authenticated
  using (is_admin())
  with check (is_admin());

-- 17. audit_log
alter table audit_log enable row level security;

create policy "Audit log viewable by admins only"
  on audit_log for select
  to authenticated
  using (is_admin());

create policy "Audit log insertable by authenticated users and triggers"
  on audit_log for insert
  to authenticated
  with check (true);
