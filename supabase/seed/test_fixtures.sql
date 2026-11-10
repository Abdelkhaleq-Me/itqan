-- Quick Test Fixtures for Itqan School Testing
do $$
declare
  v_class_othman_id uuid;
  v_class_ali_id uuid;
  v_class_omar_id uuid;
  v_student_1 uuid;
  v_student_2 uuid;
  v_student_3 uuid;
  v_student_4 uuid;
begin
  -- 1. Create or retrieve class 1: حلقة عثمان بن عفان
  insert into public.classes (name, level_order, description, target_from_ayah_id, target_to_ayah_id, is_active)
  values ('حلقة عثمان بن عفان', 1, 'المستوى الأول - سورة البقرة', 8, 292, true)
  on conflict (name) do update set
    level_order = excluded.level_order,
    target_from_ayah_id = excluded.target_from_ayah_id,
    target_to_ayah_id = excluded.target_to_ayah_id,
    is_active = true
  returning id into v_class_othman_id;

  -- 2. Create or retrieve class 2: حلقة علي بن أبي طالب
  insert into public.classes (name, level_order, description, target_from_ayah_id, target_to_ayah_id, is_active)
  values ('حلقة علي بن أبي طالب', 2, 'المستوى الثاني - سورة آل عمران', 293, 492, true)
  on conflict (name) do update set
    level_order = excluded.level_order,
    target_from_ayah_id = excluded.target_from_ayah_id,
    target_to_ayah_id = excluded.target_to_ayah_id,
    is_active = true
  returning id into v_class_ali_id;

  -- 3. Create class 3 (for boundary testing 2-class teacher limit): حلقة عمر بن الخطاب
  insert into public.classes (name, level_order, description, target_from_ayah_id, target_to_ayah_id, is_active)
  values ('حلقة عمر بن الخطاب', 3, 'المستوى الثالث - سورة النساء', 493, 673, true)
  on conflict (name) do update set
    level_order = excluded.level_order,
    is_active = true
  returning id into v_class_omar_id;

  -- 4. Insert Students if not exists
  -- أحمد الجزائري
  select id into v_student_1 from public.students where full_name = 'أحمد الجزائري';
  if v_student_1 is null then
    insert into public.students (full_name, class_id, status, enrolled_on, notes)
    values ('أحمد الجزائري', v_class_othman_id, 'active', current_date, 'طالب منتظم - المستوى الأول')
    returning id into v_student_1;
  else
    update public.students set class_id = v_class_othman_id, status = 'active' where id = v_student_1;
  end if;

  -- عبد الرحمن يوسف
  select id into v_student_2 from public.students where full_name = 'عبد الرحمن يوسف';
  if v_student_2 is null then
    insert into public.students (full_name, class_id, status, enrolled_on, notes)
    values ('عبد الرحمن يوسف', v_class_othman_id, 'active', current_date, 'طالب نجيب - المستوى الأول')
    returning id into v_student_2;
  else
    update public.students set class_id = v_class_othman_id, status = 'active' where id = v_student_2;
  end if;

  -- محمد الأمين
  select id into v_student_3 from public.students where full_name = 'محمد الأمين';
  if v_student_3 is null then
    insert into public.students (full_name, class_id, status, enrolled_on, notes)
    values ('محمد الأمين', v_class_ali_id, 'active', current_date, 'المستوى الثاني')
    returning id into v_student_3;
  else
    update public.students set class_id = v_class_ali_id, status = 'active' where id = v_student_3;
  end if;

  -- ياسين بلقاسم
  select id into v_student_4 from public.students where full_name = 'ياسين بلقاسم';
  if v_student_4 is null then
    insert into public.students (full_name, class_id, status, enrolled_on, notes)
    values ('ياسين بلقاسم', v_class_ali_id, 'active', current_date, 'المستوى الثاني')
    returning id into v_student_4;
  else
    update public.students set class_id = v_class_ali_id, status = 'active' where id = v_student_4;
  end if;

  -- 5. Ensure student_progress rows exist
  insert into public.student_progress (student_id, memorized_ayahs, memorized_thumns, memorized_rubs, memorized_hizbs, pages_touched)
  values
    (v_student_1, 0, 0, 0, 0, 0),
    (v_student_2, 0, 0, 0, 0, 0),
    (v_student_3, 0, 0, 0, 0, 0),
    (v_student_4, 0, 0, 0, 0, 0)
  on conflict (student_id) do nothing;

  raise notice 'Test fixtures successfully created: 3 classes, 4 students with progress rows.';
end $$;
