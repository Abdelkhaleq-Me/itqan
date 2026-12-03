# خطة بناء تطبيق «إِتْقَان» للمدرسة القرآنية

*Flutter + Supabase + Google Antigravity · أندرويد فقط · توزيع APK خارج Google Play · رواية ورش عن نافع — نوفمبر 2026*

> هذه الوثيقة مكتوبة لتكون **المرجع الذي يقرؤه الوكلاء في Antigravity**: موجودة في `docs/SPEC.md` داخل المشروع، وكل مرحلة في الفصل التاسع تحيل إليها.

## 1. نظرة عامة وقرارات أساسية

**الهدف:** تطبيق يتيح للمعلمين تسجيل حضور الطلبة وتسميعهم اليومي وتقييمه، ويتيح للمدير (الشيخ) متابعة كل طلبة المدرسة: التقدم، الحضور، الحفظ اليومي والأسبوعي والشهري، ومستوى الحفظ.

| المحور | القرار | السبب |
| --- | --- | --- |
| المنصة | أندرويد فقط، Flutter (Dart) | قاعدة كود واحدة ودعم ممتاز للعربية والاتجاه RTL |
| الهوية والمعرّف | إِتْقَان (`dz.school.itqan`) | اسم وقور معبّر عن الغاية، وحزمة أندرويد فريدة |
| الخادم | Supabase: Postgres + المصادقة + سياسات الصفوف (RLS) + Edge Functions | مجاني ويكفي 15 حساباً و500 طالب بهامش كبير |
| التطوير | Google Antigravity (المحرر + Agent Manager) | وكلاء ينفذون وفق خطة تراجعها أنت قبل التنفيذ |
| التوزيع | ملف APK موقّع يُرسل للمعلمين والمدير مباشرة | بلا Google Play (انظر الفصل 10 بخصوص تسجيل المطوّر) |
| المستخدمون | المدير + المعلمون (حتى 15 حساباً) | الطلبة وأولياؤهم لا يستخدمون التطبيق في النسخة الأولى |
| اللغة | العربية فقط، RTL | يمكن إضافة لغات لاحقاً |
| الرواية المعتمدة | ورش عن نافع (طريق الأزرق - العد المدني الأخير) | الرواية المعتمدة في الجزائر والمغرب العربي (6214 آية، 480 ثمناً) |
| الاتصال | يحتاج إنترنت في النسخة الأولى مع تخزين كاش بالذاكرة | العمل الكامل دون اتصال مؤجَّل لمرحلة لاحقة (الفصل 12) |

### 1.1 معالم الرواية والمصحف المعتمد
- **الرواية:** ورش عن نافع من طريق الأزرق.
- **إجمالي الآيات:** 6214 آية (العد المدني الأخير).
- **إجمالي الأحزاب:** 60 حزباً.
- **إجمالي الأثمان:** 480 ثمناً (الوحدة الميدانية الأساسية للتسميع).
- **إجمالي الأرباع:** 240 ربعاً (كل ثمنين = ربع).
- **إجمالي الصفحات:** 604 صفحات.
- **وحدة قياس التقدم:** التسجيل بالآية، والعرض بالثمن والحزب والربع والصفحة.

---

## 2. الأدوار والصلاحيات

دوران فقط: **المدير (admin)** و**المعلم (teacher)**. لا تسجيل ذاتي: المدير ينشئ حسابات المعلمين.

| الإمكانية | المدير | المعلم |
| --- | --- | --- |
| تسجيل الدخول وتغيير كلمة السر | ✓ | ✓ |
| إنشاء الحسابات وتعطيلها وإعادة تعيين كلمات السر | ✓ | ✗ |
| تعديل الملف الشخصي والصورة ووسائل الاتصال | ✓ (حسابه وكل الحسابات) | ✓ (حسابه الشخصي: الاسم، الهاتف، الصورة، النبذة؛ مع ثبات اسم المستخدم لضمان سلامة المصادقة) |
| إدارة الطبقات وتعيين المعلمين عليها | ✓ | ✗ |
| إضافة الطلبة | كل الطلبة (تفعيل فوري) | لطلبته في حلقته (بحالة معلقة بانتظار اعتماد المدير) |
| تعديل ونقل الطلبة | كل الطلبة | ✗ (يقرأ طلبة طبقاته فقط) |
| تسجيل الحضور | كل الطبقات (للتصحيح) | طبقاته فقط (للطلبة المعتمدين) |
| تسجيل التسميع والتقييم | كل الطبقات (للتصحيح) | طبقاته فقط |
| تعديل سجل قديم | دائماً | ضمن مدة السماح، وسجلاته هو فقط |
| الاطلاع على التقارير | كل المدرسة | طبقاته فقط |
| الإعدادات وسجل العمليات | ✓ | ✗ |

**قواعد العمل التي تفرضها قاعدة البيانات لا الواجهة:**
- كل معلم مسؤول عن طبقة أو طبقتين كحد أقصى.
- المعلم يرى ويكتب فقط على طلبة الطبقات المعيّنة له.
- إضافة المعلم لطالب جديد تضعه تلقائياً في حالة `pending_approval` وترسل إشعاراً/تنبيهاً للمدير لاعتماده أو رفضه.
- المعلم يستطيع تعديل اسمه ورقم هاتفه وصورته ونبذته (اسم المستخدم ثابت لا يتغير لضمان تطابقه مع المصادقة)، وتمنعه المشغلات الأمنية من المساس بدوره (`role`) أو حالة حسابه (`is_active`).
- مدة سماح تعديل المعلم لسجلاته افتراضياً 3 أيام (قابلة للضبط)، وبعدها يصبح التعديل للمدير.
- لا حذف نهائي للطلبة: الأرشفة فقط، حفاظاً على التاريخ.

---

## 3. وظائف التطبيق التفصيلية

### 3.1 وظائف مشتركة
- **تسجيل الدخول** باسم مستخدم وكلمة سر. يُحوَّل اسم المستخدم داخلياً إلى بريد وهمي مثل `ahmed@school.local` فلا يحتاج المعلم بريداً حقيقياً. كلمة السر المؤقتة تُلزِم بالتغيير عند أول دخول.
- **بقاء الجلسة**، وتسجيل الخروج، وتغيير كلمة السر، وعرض بيانات الحساب.
- **توجيه حسب الدور:** قوائم مختلفة للمدير والمعلم، والصلاحيات الفعلية تُفرض في قاعدة البيانات (RLS).
- **واجهة عربية RTL** بأرقام لاتينية وتواريخ ميلادية مع عرض هجري.
- **معالجة الأخطاء:** رسائل عربية واضحة عند انقطاع الإنترنت، وإعادة المحاولة دون ضياع ما أُدخل في النموذج.
- **تنبيه التحديث** عند صدور نسخة جديدة من التطبيق.
- **الملف الشخصي والحساب:** صفحة متكاملة للمدير والمعلم لإدارة الملف الشخصي: تعديل الاسم، رقم الهاتف والواتساب، نبذة تعريفية، رفع وتحديث الصورة الشخصية عبر Supabase Storage، وتغيير كلمة المرور (اسم المستخدم ثابت غير قابل للتعديل للحفاظ على ارتباط المصادقة).

### 3.2 وظائف المدير
1. **لوحة المتابعة (الرئيسية):** بطاقات: عدد الطلبة النشطين، نسبة حضور اليوم، عدد من سمّعوا اليوم، متوسط التقييم هذا الأسبوع، قائمة الطبقات وحالتها اليومية، وقسم **التنبيهات** (طلبات تسجيل الطلبة الجدد من المعلمين للاعتماد، غياب متتابع، انقطاع عن التسميع، اقتراحات الترقية).
2. **إدارة المعلمين:** إضافة، تعديل، تعطيل وتفعيل، إعادة تعيين كلمة السر، وتعيين طبقة أو طبقتين لكل معلم.
3. **إدارة الطبقات:** إنشاء وتعديل وأرشفة، اسم الطبقة ونطاق الحفظ المستهدف والمعلمون المسؤولون.
4. **إدارة الطلبة:** قائمة مع بحث وفلترة تشمل تبويب الطلبة بانتظار الاعتماد (`pending_approval`) مع إجراءات القبول السريع أو الرفض، إضافة وتعديل وأرشفة، **استيراد دفعي من Excel/CSV**، ونقل طالب أو مجموعة بين الطبقات مع حفظ التاريخ.
5. **ملف الطالب:** البيانات الأساسية، الموضع الحالي (سورة/آية/ثمن/حزب)، المحفوظ الكلي، خريطة الحفظ، السجل اليومي، الحضور، الملاحظات، ورسوم بيانية.
6. **الحضور:** عرض وتصحيح أي يوم لأي طبقة، وجدول حضور شهري.
7. **التقارير:** يومي وأسبوعي وشهري لكل المدرسة أو طبقة أو طالب أو معلم؛ مقارنة الطبقات؛ نشاط المعلمين؛ وتصدير PDF وExcel ومشاركتها (واتساب مثلاً).
8. **الإعدادات وسجل العمليات:** ضبط أيام الدوام، عتبات التنبيه، سلم التقييم، وسجل تدقيق العمليات.

### 3.3 وظائف المعلم
1. **الرئيسية «اليوم»:** تبديل بين طبقتيه، التاريخ، ملخص (حاضر/غائب/سُمِّع/متبقٍّ)، واختصارات للحضور والتسميع.
2. **أخذ الحضور السريع:** قائمة طلبة الطبقة، **نقرة واحدة** لتبديل الحالة (حاضر ← غائب ← متأخر ← بعذر)، زر «الكل حاضر»، حفظ دفعة واحدة.
3. **التسميع السريع:** اختيار الطالب (غير المسمعين أولاً) ← النوع (جديد/مراجعة قريبة/بعيدة) ← النطاق (مع اقتراح البداية من آخر حفظ) ← التقييم من السلم ← عدد الأخطاء والتردد ← حفظ بأقل من 30 ثانية.
4. **ملف الطالب وطلبة الطبقة:** الموضع الحالي، المحفوظ، تقارير مبسطة، واقتراح ترقية طالب.
5. **تسجيل طالب جديد في الحلقة:** نموذج سريع للمعلم لإضافة طالب جديد في طبقته (الاسم، الميلاد، ولي الأمر وهاتفه)؛ يُسجل بحالة معلقة (`pending_approval`) ويُرسل تنبيه فوري للمدير لاعتماده.
6. **إدارة الحساب الشخصي:** إمكانية تعديل المعلم لبياناته (الاسم، الهاتف، الصورة الشخصية، كلمة المرور).

---

## 4. مخطط قاعدة البيانات (Postgres على Supabase)

### 4.1 الجداول الأساسية المعتمدة لورش

```sql
-- 0001_core.sql
create type user_role as enum ('admin', 'teacher');
create type student_status as enum ('active', 'paused', 'graduated', 'left');
create type attendance_status as enum ('present', 'absent', 'late', 'excused');
create type recitation_kind as enum ('new', 'near_review', 'far_review');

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

create table school_settings (
  id smallint primary key default 1 check (id = 1),
  school_name text not null default 'المدرسة القرآنية',
  school_days smallint[] not null default '{0,1,2,3,4}', -- الأحد للخميس
  week_start smallint not null default 0,
  sessions_per_day smallint not null default 1,
  edit_window_days smallint not null default 3,
  absence_alert_streak smallint not null default 3,
  no_recitation_alert_days smallint not null default 7,
  excused_counts_as_absent boolean not null default false
);
insert into school_settings default values;

create table holidays (
  id uuid primary key default gen_random_uuid(),
  label text not null,
  start_date date not null,
  end_date date not null,
  is_annual boolean not null default false,
  holiday_date date, -- legacy sync column
  created_at timestamptz not null default now(),
  check (end_date >= start_date)
);

create table grade_scale (
  code text primary key,
  label_ar text not null,
  score smallint not null check (score between 0 and 100),
  is_passing boolean not null,
  sort_order smallint not null
);
insert into grade_scale values
  ('excellent', 'ممتاز', 95, true, 1),
  ('very_good', 'جيد جداً', 85, true, 2),
  ('good', 'جيد', 75, true, 3),
  ('acceptable', 'مقبول', 60, true, 4),
  ('weak', 'ضعيف', 40, false, 5);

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

create table class_teachers (
  class_id uuid not null references classes(id) on delete cascade,
  teacher_id uuid not null references profiles(id) on delete cascade,
  assigned_at timestamptz not null default now(),
  primary key (class_id, teacher_id)
);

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

create table student_class_history (
  id bigint generated always as identity primary key,
  student_id uuid not null references students(id) on delete cascade,
  from_class_id uuid references classes(id),
  to_class_id uuid references classes(id),
  moved_at timestamptz not null default now(),
  moved_by uuid references profiles(id)
);

create table student_notes (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references students(id) on delete cascade,
  author_id uuid not null references profiles(id),
  body text not null,
  created_at timestamptz not null default now()
);
```

### 4.2 الجداول المرجعية لورش (6214 آية و480 ثمناً)

```sql
-- 0002_quran_reference.sql
create table surahs (
  surah_no smallint primary key,
  name_ar text not null,
  ayah_count smallint not null,
  first_ayah_id smallint not null
);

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
create index on quran_ayahs (thumn);
create index on quran_ayahs (rub);
create index on quran_ayahs (hizb);
create index on quran_ayahs (page);

create view v_thumn_sizes as select thumn, count(*)::int as n from quran_ayahs group by thumn;
create view v_rub_sizes   as select rub,   count(*)::int as n from quran_ayahs group by rub;
create view v_hizb_sizes  as select hizb,  count(*)::int as n from quran_ayahs group by hizb;

alter table classes
  add foreign key (target_from_ayah_id) references quran_ayahs(ayah_id),
  add foreign key (target_to_ayah_id) references quran_ayahs(ayah_id);

create table student_progress (
  student_id uuid primary key references students(id) on delete cascade,
  memorized_ayahs int not null default 0,
  memorized_thumns smallint not null default 0,  -- أثمان مكتملة لورش
  memorized_rubs smallint not null default 0,    -- أرباع مكتملة
  memorized_hizbs smallint not null default 0,   -- أحزاب مكتملة
  pages_touched smallint not null default 0,
  last_new_ayah_id smallint references quran_ayahs(ayah_id),
  last_new_date date,
  updated_at timestamptz not null default now()
);
```

### 4.3 جداول الحضور والتسميع والتحديثات

```sql
-- 0003_attendance_recitations.sql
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

create index on recitations (student_id, session_date desc);
create index on recitations (class_id, session_date);
create index on attendance (class_id, session_date);
create index on students (class_id) where status = 'active';

create table app_releases (
  id serial primary key,
  version_name text not null,
  build_number int not null unique,
  min_supported_build int not null default 1,
  apk_url text not null,
  notes text,
  created_at timestamptz not null default now()
);

create table audit_log (
  id bigint generated always as identity primary key,
  actor_id uuid,
  action text not null,
  table_name text not null,
  record_id text,
  old_data jsonb,
  new_data jsonb,
  at timestamptz not null default now()
);
```

### 4.4 المشغّلات والصلاحيات (RLS)
- تطبيق قيود المعلم (معلم: طبقتان كحد أقصى).
- تسجيل تاريخ تغيير الطبقة في `student_class_history`.
- تفعيل RLS على جميع الجداول، بحيث لا يرى المعلم سوى طلبته وطبقاته ولا يكتب إلا في مدة السماح (3 أيام).
- حساب التقدم التراكمي في `student_progress` عند كل تسميع جديد ناجح.

---

## 5. هيكل المستودع والمشروع

```text
itqan/
├── AGENTS.md                      # تعليمات دائمة للوكلاء
├── .agents/
│   ├── rules/                     # قواعد دائمة: flutter.md, supabase.md, rtl-ui.md
│   └── skills/                    # مهارات الوكلاء: new-feature, new-migration, release-apk
├── docs/
│   ├── SPEC.md                    # هذه الوثيقة المرجعية
│   ├── DECISIONS.md               # القرارات المعتمدة
│   └── SCREENS.md                 # تفصيل الشاشات
├── supabase/
│   ├── config.toml
│   ├── migrations/                # 0001_core.sql ... 0006_rls.sql
│   ├── seed/                      # surahs_warsh.csv, ayahs_warsh.csv + سكربت التعبئة
│   ├── functions/
│   │   ├── admin-create-user/index.ts
│   │   ├── admin-reset-password/index.ts
│   │   └── admin-set-active/index.ts
│   └── tests/rls_test.sql
├── assets/
│   ├── quran/surahs_warsh.json    # ميتاداتا السور محلياً
│   ├── quran/ayahs_warsh.json     # ميتاداتا الآيات لورش (ayah_id, surah, ayah, thumn, rub, hizb, page)
│   └── fonts/                     # خط عربي أصيل (Tajawal أو Cairo)
├── lib/
│   ├── main.dart
│   ├── app/
│   ├── core/
│   ├── data/quran/                # QuranRepository لورش
│   ├── features/
│   │   ├── auth/
│   │   ├── dashboard/
│   │   ├── teachers/
│   │   ├── classes/
│   │   ├── students/
│   │   ├── attendance/
│   │   ├── recitation/
│   │   ├── progress/
│   │   ├── reports/
│   │   ├── settings/
│   │   └── app_update/
│   └── l10n/app_ar.arb
├── test/
├── android/
├── env.example.json
└── pubspec.yaml
```

---

## 6. مراحل التنفيذ في Antigravity

- **المرحلة 0 — التحضير وتجهيز البيئة (الآن):** تثبيت الأدوات، إنشاء المستودع، هيكل الملفات وقواعد الوكلاء.
- **المرحلة 1 — قاعدة البيانات والأمان:** إنشاء الـ migrations، تعبئة بيانات ورش (114 سورة، 6214 آية، 480 ثمناً)، واختبارات RLS.
- **المرحلة 2 — أساس التطبيق والمصادقة:** الدخول، الحسابات، صلاحيات الأدوار، تغيير كلمة السر.
- **المرحلة 3 — إدارة المدير:** الطبقات، المعلمون، الطلبة، استيراد Excel.
- **المرحلة 4 — قلب التطبيق للمعلم:** تسجيل الحضور بنقرة، نموذج التسميع السريع (< 30 ثانية).
- **المرحلة 5 — التقدم والتقارير ولوحة المدير:** خريطة الحفظ (الأحزاب والأثمان)، تقارير PDF وExcel، إحصائيات المدير.
- **المرحلة 6 — الصقل والاختبار الشامل:** جودة الكود، حالات الخطأ وضعف الشبكة، شاشات البداية.
- **المرحلة 7 — التجربة الميدانية والإصدار:** بناء APK موقّع، تجربة معلم حقيقي، إطلاق.
- **المرحلة 8 — ميزات مستقبلية:** العمل أوفلاين، إشعارات FCM، تسجيل صوتي، بوابة ولي الأمر.
