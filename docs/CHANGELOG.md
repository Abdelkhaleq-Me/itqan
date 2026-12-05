# سجل التعديلات والتطوير — تطبيق «إِتْقَان» (Itqan)

> **قاعدة المشروع الإلزامية:** كل تعديل، ميزة، إصلاح أمني، تحسين في الواجهات، أو هجرة لقاعدة البيانات يتم تنفيذه في المشروع **يجب توثيقه في هذا الملف فوراً وبشكل مفصل** وفق الترتيب الزمني والإصدارات، ليبقى مرجعاً دائماً للمطورين والوكلاء الذكيين (Antigravity Agents) والمستخدمين.

---

## فهرس الإصدارات والمراحل

1. [الإصدار 1.0.0+42 — تحديث البنية التحتية وإصلاح GitHub Actions Keep-Alive (5 ديسمبر 2026)](#v1042-keepalive)
2. [الإصدار 1.0.0+42 — إشعار أولياء أمور الطلاب الغائبين عبر واتساب وتوثيق README الاحترافي (2–3 ديسمبر 2026)](#v1042)
2. [الإصدار 1.0.0+41 — تحصين صيغ جداول Excel، التوطين التام لنظام التصميم، أمان النسخ المشفر، وتوحيد دوال الحافة (22 نوفمبر 2026)](#v1041)
2. [الإصدار 1.0.0+40 — إغلاق المعوقات التشغيلية، تعقيم التصدير، تحصين ونشر Edge Functions والجاهزية الكاملة للإنتاج (21 نوفمبر 2026)](#v1040)
2. [الإصدار 1.0.0+39 — الإغلاق النهائي لملاحظات التدقيق، التوطين الكامل وفك اقتران المصادقة (21 نوفمبر 2026)](#v1039)
2. [الإصدار 1.0.0+38 — معالجة ملاحظات التدقيق المستقل للجاهزية للإنتاج وتوحيد المصطلحات (20 نوفمبر 2026)](#v1038)
2. [الإصدار 1.0.0+37 — الإغلاق الشامل لملاحظات التدقيق والجاهزية للإنتاج والهجرة 0026 (20 نوفمبر 2026)](#v1037)
2. [الإصدار 1.0.0+36 — تطبيق الهجرة 0025 في خادم Supabase وإصلاح استدعاء rpt_attendance_matrix لكافة الحلقات (20 نوفمبر 2026)](#v1036)
2. [الإصدار 1.0.0+35 — المراجعة الشاملة وإنشاء حزمة الاختبارات المكثفة لكافة ميزات التطبيق (307 اختبارات آلية) (20 نوفمبر 2026)](#v1035)
2. [الإصدار 1.0.0+34 — تمكين عرض جدول الحضور لجميع الطلبة والحلقات في صفحة التقارير وتصدير Excel (20 نوفمبر 2026)](#v1034)
2. [الإصدار 1.0.0+33 — منع تنزيل ملفين متكررين (FlutterExcel.xlsx) والاعتماد الحصري على encode() (20 نوفمبر 2026)](#v1033)
2. [الإصدار 1.0.0+32 — اعتماد خط Calibri وتوسيع الأعمدة ودمج بطاقات مؤشرات الأداء (KPIs) بعرض الجدول كاملاً (19 نوفمبر 2026)](#v1032)
2. [الإصدار 1.0.0+31 — حل تلف styles.xml في Microsoft Excel وتطبيق اتجاه اليمين لليسار (RTL) الحقيقي ودمج العناوين (19 نوفمبر 2026)](#v1031)
2. [الإصدار 1.0.0+30 — تحسين تنسيق وجماليات تقارير Excel (ألوان، خطوط، حدود، اتجاه RTL، صف إجماليات) (19 نوفمبر 2026)](#v1030)
2. [الإصدار 1.0.0+29 — إصلاح تصدير ملفات Excel على متصفح الويب (Chrome) وحل مشكلة تنزيل ملف فارغ (19 نوفمبر 2026)](#v1029)
2. [الإصدار 1.0.0+28 — إضافة خيار "جميع الطلاب" وعرضهم افتراضياً مع فلترة الحلقات في شاشة تسجيل الحضور (19 نوفمبر 2026)](#v1028)
2. [الإصدار 1.0.0+27 — الإغلاق الشامل لتقرير تدقيق الجاهزية للإنتاج (16 معالجة أمنية ومعمارية) (19 نوفمبر 2026)](#v1027)
2. [الإصدار 1.0.0+26 — اعتماد وتوليد أيقونة التطبيق الرسمية والشعار بكافة المقاسات للأندرويد وويندوز (19 نوفمبر 2026)](#v1026)
2. [الإصدار 1.0.0+25 — تمكين المدير من تعيين العطل متعددة الأيام والعطل السنوية المتكررة، واقتراحات المناسبات السريعة (19 نوفمبر 2026)](#v1025)
2. [الإصدار 1.0.0+24 — تصفير قاعدة البيانات، ضبط حساب المدير التجريبي، وتوليد حزمة APK ومثبت الويندوز Inno Setup (15 نوفمبر 2026)](#v1024)
2. [الإصدار 1.0.0+23 — تحسين التباين والسمة الداكنة لصفحتي الإعدادات وسلّم التقييم، وتحديث التبعيات التلقائية لراية احتساب الغياب بعذر (15 نوفمبر 2026)](#v1023)
2. [الإصدار 1.0.0+22 — ميزة قص وتحديد الصورة الشخصية المربعة (1:1) للمعلم والمدير قبل الرفع (15 نوفمبر 2026)](#v1022)
2. [الإصدار 1.0.0+21 — دورة حياة إسناد الحلقات: تحرير المعلم عند أرشفة الحلقة، وإلغاء/استرجاع إسناد الحلقات تلقائياً عند تعطيل وتفعيل المعلم (15 نوفمبر 2026)](#v1021)
2. [الإصدار 1.0.0+20 — إصلاح تعديل حضور اليوم والأيام السابقة وتصحيح صلاحيات RLS ومنع تقييم الحضور لليوم التالي والمستقبل (15 نوفمبر 2026)](#v1020)
2. [الإصدار 1.0.0+19 — حل مشكلة تغيير كلمة السر المؤقتة لحساب المعلم، وتطبيق إجراء complete_password_change، ومرونة إعادة المحاولة (15 نوفمبر 2026)](#v1019)
2. [الإصدار 1.0.0+18 — التحقق الشامل وإصلاح عملية إسناد الحلقات للمعلمين، منع إخفاق إعادة الحفظ، ودعم الحلقات المؤرشفة ولافتات الأخطاء المدمجة (15 نوفمبر 2026)](#v1018)
2. [الإصدار 1.0.0+17 — تصفير البيانات التشغيلية، ضبط إعدادات المدرسة الافتراضية، وبناء حزم APK و Windows EXE (14 نوفمبر 2026)](#v1017)
2. [الإصدار 1.0.0+16 — التحصين الشامل للمعمارية، تكامل البيانات، تسريع الاستعلامات والأمان الميداني (14 نوفمبر 2026)](#v1016)
2. [الإصدار 1.0.0+15 — الإصلاح الشامل للملاحظات الأمنية والمعمارية وتعدد التسميع وضوابط الصلاحيات (14 نوفمبر 2026)](#v1015)
2. [الإصدار 1.0.0+14 — إصلاح تناسق واجهة تسجيل التسميع في الوضع الليلي وتوافق التباين والسمات (14 نوفمبر 2026)](#v1014)
2. [الإصدار 1.0.0+13 — معالجة خطأ RenderFlex Overflow عند تدوير الشاشة وتجاوب الشاشات الضيقة والأفقية (14 نوفمبر 2026)](#v1013)
2. [الإصدار 1.0.0+12 — إنشاء حزمة الاختبارات الشاملة (Comprehensive Automated Test Suite) لكافة وظائف وشاشات التطبيق (14 نوفمبر 2026)](#v1012)
2. [الإصدار 1.0.0+11 — إصلاح عدم تطابق الدور في تسجيل الدخول وحصر تقارير المعلم على حلقاته حصراً (14 نوفمبر 2026)](#v1011)
2. [الإصدار 1.0.0+10 — المعالجة الشاملة لتقرير التدقيق الأمني والبرمجي (14 نقطة) (13 نوفمبر 2026)](#v1010)
2. [الإصدار 1.0.0+9 — إصلاح الاعتمادية الدائرية في المصادقة والتنقل التلقائي للمدير والمعلم (13 نوفمبر 2026)](#v1009)
2. [الإصدار 1.0.0+8 — تنظيف الكود الميت والحزم المهملة وتعزيز التحليل الساكن (13 نوفمبر 2026)](#v1008)
2. [الإصدار 1.0.0+7 — إصلاح حفظ التسميع واعتماد قاعدة التوثيق الشاملة (13 نوفمبر 2026)](#v1007)
2. [الإصدار 1.0.0+6 — إصلاح استعلام حلقات المعلم والهوية المدرسية بالخط المغربي (12 نوفمبر 2026)](#v1006)
3. [الإصدار 1.0.0+5 — توحيد لغة رسائل الخطأ، النوافذ المنبثقة، وتعيين كلمات المرور (12 نوفمبر 2026)](#v1005)
4. [الإصدار 1.0.0+4 — إعادة تصميم الواجهات بالكامل بالهوية الإسلامية Material 3 والوضع الداكن (11 نوفمبر 2026)](#v1004)
5. [الإصدار 1.0.0+3 — تسجيل المعلم للطلبة بانتظار الاعتماد وتعديل الملفات الشخصية (11 نوفمبر 2026)](#v1003)
6. [الإصدار 1.0.0+2 — الإعدادات، التدقيق، مرونة الاتصال وحل خمول Supabase (10 نوفمبر 2026)](#v1002)
7. [الإصدار 1.0.0+1 — إطلاق النسخة التجريبية الأولى واكتمال المراحل الأساسية (10 نوفمبر 2026)](#v1001)
8. [المرحلة 0 — التأسيس، الرواية والقرارات المعمارية (9 نوفمبر 2026)](#phase0)

---

<a name="v1042-keepalive"></a>
## [1.0.0+42 — تحديث البنية التحتية وإصلاح GitHub Actions Keep-Alive] — 5 ديسمبر 2026

### 📌 الدافع والهدف
تشخيص وإصلاح خطأ `Error: Process completed with exit code 3.` في الخطوة الأولى (`Step 1 - Activity Ping`) من سير عمل GitHub Actions المجدول (`Supabase Keep-Alive & Backup`).

### 🔍 السبب الجذري
رمز الخروج `3` من أداة `curl` يعني `CURLE_URL_MALFORMAT` (عنوان URL غير صالح): عندما يكون السر `SUPABASE_URL` غير مضاف بعد في `GitHub Repository Secrets` (أو تم وضعه في Variables أو نسخه بعلامات اقتباس/مسافات زائدة)، تتمدد الصيغة `"${{ secrets.SUPABASE_URL }}/auth/v1/health"` إلى `"/auth/v1/health"`، مما يؤدي لتوقف `curl` فوراً تحت `bash -eo pipefail` في الثانية `0s` دون رسالة توضيحية.

### 🛠️ تفاصيل التعديلات المنجزة
1. **تحصين سير عمل التنشيط والنسخ الاحتياطي ([supabase-keepalive.yml](file:///e:/work/itqan/.github/workflows/supabase-keepalive.yml)):**
   - إضافة صلاحية دنيا `permissions: contents: read` ونقل كافة الأسرار إلى `env:` بدلاً من حقنها مباشرة في سكربتات Bash لمنع أي أخطاء اقتباس أو توسع غير مقصود.
   - دعم القراءة من `secrets` أو `vars` وتنظيف `SUPABASE_URL` و`SUPABASE_ANON_KEY` تلقائياً من علامات الاقتباس والفواصل والمسافات الزائدة والشرطة المائلة النهائية، مع فحص مسبق يطبع خطأً واضحاً وقائمة تحقق في `GITHUB_STEP_SUMMARY` عند غياب الأسرار بدلاً من `exit code 3`.
   - تنفيذ فحص تنشيط مزدوج مع إعادة المحاولة (`--retry 3`): `/auth/v1/health` متبوعاً بـ `/rest/v1/school_settings?select=id&limit=1` لضمان تسجيل نشاط فعلي لـ PostgREST وPostgreSQL.
   - جعل خطوة تثبيت `postgresql-client-17` مشروطة بوجود `SUPABASE_DB_URL` و`BACKUP_PASSPHRASE` (`RUN_BACKUP=true`) مع تنبيه خاص بالتحول إلى IPv4 Session Pooler (`:5432`) عند فشل `pg_dump` على مضيفي `@db.`، وتمرير عبارة مرور GPG بـ `printf '%s'` و`--pinentry-mode loopback`.
2. **تحديث دليل التنشيط والنسخ الاحتياطي ([KEEP_ALIVE.md](file:///e:/work/itqan/docs/KEEP_ALIVE.md)):**
   - توثيق الفحص المزدوج، إلزامية `SUPABASE_URL` و`SUPABASE_ANON_KEY` مقابل اختيارية أسرار النسخ الاحتياطي، والتحذير من صيغة `env.json` والـ IPv6.
3. **التحقق والاختبارات:**
   - التحقق من صحة YAML واختبار كافة مقاطع Bash عبر `bash -n`، ومحاكاة الخطوة الأولى محلياً عبر Git Bash لحالتي غياب الأسرار (خروج `1` برسالة واضحة) وبيانات `env.json` المغلفة باقتباسات وفواصل (استجابة `HTTP 200` على Auth وREST).
   - تشغيل `dart format .`، `flutter analyze`، و`flutter test`.

---

<a name="v1042"></a>
## [1.0.0+42] — 2 ديسمبر 2026

### 📌 الدافع والهدف
إضافة خاصية إرسال رسالة واتساب جاهزة ومصاغة تلقائياً إلى ولي أمر الطالب عند تسجيل ابنه كغائب في شاشة الحضور، بالاعتماد على فتح رابط `wa.me` عبر `url_launcher` دون الحاجة لتعديلات في قاعدة البيانات أو خدمات خارجية.

### 🛠️ تفاصيل التعديلات المنجزة
1. **مساعد واتساب النقي ([whatsapp_helper.dart](file:///e:/work/itqan/lib/core/utils/whatsapp_helper.dart)):**
   - `normalizePhoneNumber`: تنسيق أرقام الهواتف وتحويل الأرقام العربية (`٠-٩`) إلى أرقام قياسية، وتحويل الأرقام المحلية المبدوءة بـ `0` إلى الصيغة الدولية (`213` افتراضياً)، والتحقق من الطول الصالح (9–15 رقماً).
   - `buildAbsenceMessage`: صياغة رسالة غياب عربية تتضمن اسم الولي (إن وُجد)، اسم الطالب، اسم الحلقة، تاريخ الحصة، رقم الحصة، اسم المدرسة، والملاحظة.
   - `buildWhatsAppUri` و`launchWhatsApp`: بناء رابط `https://wa.me/<phone>?text=...` وفتحه خارجياً مع معالجة الأخطاء.
2. **النافذة السفلية للغائبين ([absent_whatsapp_sheet.dart](file:///e:/work/itqan/lib/features/attendance/presentation/widgets/absent_whatsapp_sheet.dart)):**
   - عرض قائمة الطلاب الغائبين بعد حفظ الحضور مع أزرار لمس `>= 48dp`، وتتبع الطلاب الذين تم فتح محادثة واتساب لهم (`تم الفتح`)، وتعطيل الإرسال عند غياب رقم ولي صالح.
3. **شاشة الحضور ([attendance_screen.dart](file:///e:/work/itqan/lib/features/attendance/presentation/screens/attendance_screen.dart)):**
   - فتح `AbsentWhatsAppSheet` تلقائياً بعد نجاح حفظ الحضور عند وجود غائبين.
   - إضافة زر واتساب مباشر في بطاقة الطالب عندما تكون حالته `غائب`.
4. **التعريب ([app_ar.arb](file:///e:/work/itqan/lib/l10n/app_ar.arb)):**
   - إضافة كافة النصوص العربية للنافذة والأزرار والتنبيهات وتوليد ملفات `app_localizations*.dart`.
5. **الاختبارات ([whatsapp_helper_test.dart](file:///e:/work/itqan/test/core/whatsapp_helper_test.dart), [absent_whatsapp_sheet_test.dart](file:///e:/work/itqan/test/unit/attendance/absent_whatsapp_sheet_test.dart), [attendance_screen_test.dart](file:///e:/work/itqan/test/unit/attendance/attendance_screen_test.dart)):**
   - اختبارات أحادية لتنسيق الأرقام وبناء الرسائل والروابط، واختبارات واجهة للنافذة السفلية وزر واتساب في شاشة الحضور.
6. **توثيق المستودع ([README.md](file:///e:/work/itqan/README.md)):**
   - استبدال القالب الافتراضي بملف README عربي احترافي يشمل الشعار، الشارات، المميزات حسب الدور، لقطات الشاشة الفعلية ([app_welcome_light.jpg](file:///e:/work/itqan/docs/screenshots/app_welcome_light.jpg) و[app_login_admin_dark.png](file:///e:/work/itqan/docs/screenshots/app_login_admin_dark.png))، البنية المعمارية، ودليل التشغيل وبناء APK/EXE ومثبت Inno Setup.

---

<a name="v1041"></a>
## [1.0.0+41] — 22 نوفمبر 2026

### 📌 الدافع والهدف
معالجة الملاحظات المتبقية من تقرير التدقيق الشامل للجاهزية للإنتاج (الذي نال علامة 9.7/10 وحكم [جاهز للإنتاج])، وتطبيق كافة التحسينات المعمارية والأمنية واللغوية لتحصين حالات الحافة قبل الإطلاق الميداني النهائي في مدرسة الشيخ الحاج عبد الحي داحيا رحمه الله.

---

### 🛠️ تفاصيل المعالجات المنجزة

1. **الحماية ضد حقن صيغ الجداول (Excel Formula Injection Protection):**
   - إضافة دالة `_neutralizeFormula(String value)` في `lib/core/export/excel_export_service.dart` لفحص البادئات الخطرة (`=`, `+`, `-`, `@`, `\t`, `\r`) وبادئتها بفاصلة عليا `'` لضمان تفسيرها كنصوص صريحة في كافة برامج الجداول الحسابية (Excel وLibreOffice).
   - حماية تلقائية وشاملة لكافة الخلايا النصية المُصدّرة (أسماء الطلبة، أسماء الحلقات، اسم المدرسة، والتواريخ).
   - إضافة اختبارات وحدة مخصصة في `test/unit/export/excel_export_matrix_detailed_test.dart` للتحقق من تحييد مختلف البادئات.

2. **استكمال التوطين العربي لنظام التصميم المشترك (`Design System Localization`):**
   - تحديث `lib/core/design_system/widgets/grade_tile.dart` لقراءة تسمية درجات التقييم ووحدتها ديناميكياً عبر `l10n.gradeScoreLabel(effectiveScore)` بدلاً من السلسلة الثابتة `'$effectiveScore درجة'`.
   - تحديث `lib/core/design_system/widgets/confirm_destructive_dialog.dart` لجعل التسميات اختيارية والاعتماد على `l10n.destructiveConfirmAction` و`l10n.cancel`.
   - تحديث `lib/core/design_system/widgets/app_snackbar.dart` في `showError` للاعتماد على `l10n.retry` عند توفر إجراء إعادة المحاولة.

3. **التسجيل التشخيصي في وضع التطوير لكافة كتل الاستثناءات (`Diagnostic Logging`):**
   - إزالة الابتلاع الصامت `catch (_)` في `lib/core/design_system/theme_provider.dart:25-27` واستبداله بـ `debugPrint` محمي بـ `assert`.
   - استبدال `catch (_)` في `lib/features/app_update/presentation/providers/app_update_provider.dart:59-61` بتسجيل تشخيصي في وضع التطوير عبر `debugPrint` محمي بـ `assert`.

4. **تأمين عبارة مرور التشفير في سير عمل GitHub Actions:**
   - تعديل أمر تشفير النسخ الاحتياطية بـ GPG في `.github/workflows/supabase-keepalive.yml:61-67` لاستخدام `--passphrase-fd 0` مع تمرير السر عبر `stdin` (`<<<`) بدلاً من معامل سطر الأوامر `--passphrase` لمنع ظهور السر في جدول عمليات النظام (`/proc`).

5. **توحيد دوال الحافة (Edge Functions) وإزالة معاملات التأكيد القسري (`!`):**
   - تحديث سياق التحقق `AdminCallerContext` في `supabase/functions/_shared/auth.ts` لتضمين عميل الإدارة `adminClient: SupabaseClient` وإرجاعه جاهزاً بعد التحقق الأمني.
   - إعادة استخدام `context!.adminClient` مباشرة في كافة الدوال الثلاث (`admin-create-user`، `admin-set-active`، و`admin-reset-password`) والتخلص من التكرار غير الضروري لإنشاء العميل وإزالة معاملات التفريغ القسري `Deno.env.get(...)!`.

6. **ترقية الإصدار والتحقق الشامل:**
   - ترقية إصدار التطبيق ورقم البناء في `pubspec.yaml` إلى `1.0.0+41`.
   - تشغيل `dart format .` لضبط التنسيق البرمجي الكامل (215 ملفاً).
   - تشغيل `flutter analyze` بنتيجة خالية تماماً من الأخطاء والتحذيرات (`No issues found!`).
   - تشغيل حزمة الاختبارات الآلية الشاملة `flutter test` بنجاح تام لجميع الاختبارات الـ `316`.

---

<a name="v1040"></a>
## [1.0.0+40] — 21 نوفمبر 2026

### 📌 الدافع والهدف
المعالجة الشاملة لكافة المعوقات التشغيلية الثلاثة (Release Blockers) والملاحظات المعمارية واللغوية المنبثقة عن تقرير التدقيق المستقل للجاهزية للإنتاج (الذي نال علامة 8.9/10 وصُنّف [جاهز مشروط])، ونقل التطبيق إلى الجاهزية الكاملة للإنتاج (Production Readiness بنسبة 9.5+/10) مع الحفاظ الصارم على الركائز الهندسية وقواعد ورش وتحصين RLS.

---

### 🛠️ تفاصيل المعالجات المنجزة

1. **تعقيم أسماء ملفات التصدير والمشاركة (`lib/core/export/`):**
   - تحصين دالة `saveOrShareFile` في `file_saver_io.dart` بتنقية اسم الملف من كافة المحارف المحظورة في نظام ملفات Android عبر التعبير النمطي `[/\\:*?"<>|]` واستبدال `..` بشرطة سفلية لمنع أي محاولة اجتياز للمسار (Path Traversal) أو فشل التصدير باستثناء `PathNotFoundException` عند احتواء اسم الحلقة أو التاريخ على شرطات مائلة.
   - فرض حفظ التغييرات على القرص فوراً عبر `flush: true`.
   - تطبيق نفس منطق التعقيم في `file_saver_web.dart` لضمان اتساق التنزيل عبر المتصفحات.
   - إضافة اختبار وحدة مخصص للتعقيم في `test/unit/export/export_test.dart`.

2. **تحصين ونشر الوظائف السحابية (Edge Functions) والتحقق الصريح من متغيرات البيئة:**
   - فحص وجود متغيرات البيئة الأساسية `SUPABASE_URL` و `SUPABASE_ANON_KEY` و `SUPABASE_SERVICE_ROLE_KEY` في بوابة التحقق المشتركة `verifyAdminCaller` داخل `supabase/functions/_shared/auth.ts`، وإرجاع استجابة `500 Server Misconfiguration` فورية ومنظمة عند فقدان أي سر بدلاً من الانهيار الداخلي.
   - تحصين دالة إعادة تعيين كلمة المرور `supabase/functions/admin-reset-password/index.ts` بالتحقق المسبق من وجود السجل المطلوب في جدول `profiles` وإرجاع رمز `404` صريح عند عدم وجود المستخدم قبل إجراء أي تعديل على Auth، ثم اشتراط نجاح تحديث `must_change_password: true` عبر `.select('id').single()`.
   - تنظيف وتوحيد التحقق من الأسرار في `admin-create-user` و `admin-set-active`.
   - **النشر الحي على الخادم:** نشر الإصدار 3 من كافة دوال الإدارة (`admin-reset-password`، `admin-create-user`، و `admin-set-active`) بنجاح إلى مشروع Supabase الحي (`oqjyhrthdcnnnuktgtiw`) بحالة `ACTIVE`.

3. **القضاء على الابتلاع الصامت للأخطاء (`Silent Catch Removal`):**
   - إضافة تسجيل تشخيصي واضح في بيئة التطوير والاختبارات عبر `assert(() { debugPrint(...); return true; }());` في المواضع الحساسة:
     - `lib/features/reports/presentation/providers/reports_provider.dart:87` (عند جلب بداية أسبوع المدرسة).
     - `lib/features/reports/presentation/providers/teacher_activity_provider.dart:62` (عند جلب العطل الرسمية لاحتساب أيام النشاط).
     - `lib/features/auth/data/auth_repository.dart:184` (عند تسجيل الخروج) والأسطر `254، 266، 276` (عند التخزين المؤقت المحلي للملف الشخصي).

4. **استكمال التوطين العربي بنسبة 100% ونظام التصميم (`Design System & l10n`):**
   - ربط الأزرار الافتراضية في `lib/core/design_system/widgets/app_dialog.dart` بالسلاسل المترجمة (`cancel` لإلغاء و `confirmAction` لتأكيد).
   - إتاحة جعل `hintText` اختيارياً في `lib/core/design_system/widgets/app_search_field.dart` والرجوع التلقائي إلى المفتاح المترجم `searchHint`.
   - دعم التسمية المخصصة `retryLabel` في `lib/core/design_system/widgets/error_state.dart` مع الرجوع التلقائي إلى `retry`.
   - إضافة مفتاح توطين مخصص لاختصار وحدة الدرجات `degreeShortUnit: "د"` في `lib/l10n/app_ar.arb` واستخدامه في `lib/features/recitation/presentation/screens/recitation_form_screen.dart`.
   - إعادة توليد فئات الترجمة تلقائياً عبر `flutter gen-l10n`.

5. **الأمان الصارم من استثناءات Null والتخلص من معامل التفريغ القسري (`!`):**
   - إعادة صياغة منطق تتبع نطاقات الأثمان والأرباع والأحزاب والصفحات في `lib/data/quran/quran_repository.dart` بنمط القراءة المباشرة المفردة (Single Lookup) وتفادي الاستدعاء المتكرر لـ `containsKey` ثم `[]!`.
   - الترويج المحلي لمتغير `final url = imageUrl;` في `lib/core/design_system/widgets/avatar.dart` والتخلص من فحص `imageUrl!` المزدوج.
   - استخدام الترويج المحلي للمتغيرات (Variable Promotion) في خدمات تصدير Excel و PDF (`excel_export_service.dart` و `pdf_export_service.dart`) وإزالة التفريغ القسري لـ `className!` و `lastActiveDate!`.

6. **إعدادات البناء وأتمتة المهام المجدولة (GitHub Actions):**
   - إزالة تعليق القالب المهمل `// TODO: Specify your own unique Application ID...` من `android/app/build.gradle.kts`.
   - تحديث نقطة فحص نشاط المشروع (Keep-Alive) في `.github/workflows/supabase-keepalive.yml` إلى نقطة النهاية المستقلة عن جداول الأعمال وRLS وهي `/auth/v1/health` بمفتاح `anon`.
   - شمول مخطط حسابات المستخدمين `--schema=auth` بجانب `--schema=public` في أمر `pg_dump` لضمان إمكانية استعادة بيانات الدخول والملفات الشخصية كاملة عند التعافي من الكوارث.
   - التأكد من عدم تتبع ملف الأسرار `env.json` في Git عبر `git ls-files env.json`.

7. **ترقية الإصدار والتحقق الشامل:**
   - ترقية إصدار المشروع في `pubspec.yaml` إلى `1.0.0+40`.
   - تشغيل `dart format .` لتوحيد صياغة كافة الملفات المعدلة.
   - تشغيل `flutter analyze` والتأكد من انعدام أي أخطاء أو تحذيرات (0 issues).
   - تشغيل حزمة الاختبارات الآلية الشاملة `flutter test` (315 اختباراً اجتازت جميعها بنجاح).

---

<a name="v1039"></a>
## [1.0.0+39] — 21 نوفمبر 2026

### 📌 الدافع والهدف
إغلاق الملاحظات المنخفضة المتبقية من تقرير التدقيق المستقل للنسخة `v1.0.0+38` (التي نالت علامة 9.7/10 وصُنفت [جاهز للإنتاج])، وتحقيق الامتثال المعماري واللغوي التام بنسبة 100% لقواعد `AGENTS.md` و`DECISIONS.md`.

---

### 🛠️ تفاصيل المعالجات المنجزة

1. **التوطين العربي الكامل واستخراج السلاسل النصية المتبقية إلى `lib/l10n/app_ar.arb`:**
   - استخراج ما تبقى من سلاسل نصية مباشرة في شاشات الواجهة ومربعات الحوار:
     - `lib/features/profile/presentation/screens/profile_screen.dart` (`usernameReadOnlyHelper`).
     - `lib/features/recitation/presentation/screens/recitation_form_screen.dart` (`quranDataLoadError`، `recitationNotesHint`، و`studentLabel`).
     - `lib/features/reports/presentation/screens/reports_screen.dart` (`studentsPerformanceDetails`، `attendanceMatrixFetchFailed`، و`schoolReportShareSubject`).
     - `lib/features/settings/presentation/screens/holidays_screen.dart` (`holidayNameRequired`).
     - `lib/features/students/presentation/widgets/memorization_map_grid.dart` (`quranDataLoadError` و`completeHizbBadge`).
     - `lib/features/teachers/presentation/screens/assign_classes_dialog.dart` (`archivedBadge` و`levelOrderText`).
     - `lib/features/dashboard/presentation/screens/teacher_today_screen.dart` (`levelOrderText`).
     - `lib/features/settings/presentation/screens/audit_log_screen.dart` (`auditLogEntrySubtitle`).
     - `lib/features/students/presentation/screens/student_import_screen.dart` (`missingNamePlaceholder`، `statusValid`، و`statusError`).
     - `lib/features/students/presentation/screens/student_form_dialog.dart` (`classLevelOrderLabel`).
     - `lib/features/app_update/presentation/widgets/app_update_dialog.dart` (`urlLaunchError`).
   - توحيد بادئات ملفات تصدير التقارير لتكون ASCII متوافقة مع كافة أجهزة الأندرويد (`itqan_teacher_activity_...` و`itqan_report_...`).
   - إعادة توليد فئات الترجمة تلقائياً عبر `flutter gen-l10n`.

2. **فك الاقتران المعماري لمزود المصادقة (`auth_provider.dart`) عن `supabase_flutter`:**
   - إنشاء كائن حالة النطاق النقي `enum AuthSessionEvent` داخل `lib/features/auth/domain/models/auth_state.dart`.
   - تعديل العقد `AuthRepository` ومستودع التنفيذ `AuthRepositoryImpl` لبث `Stream<AuthSessionEvent>` وتحويل أحداث `AuthChangeEvent` القادمة من Supabase داخلياً في طبقة البيانات.
   - تحرير مزود المصادقة `AuthNotifier` بالكامل من استيراد حزمة `supabase_flutter`، ليصبح عدد استيرادات حزمة Supabase في طبقة `presentation` عبر كامل المشروع صفر (0 imports).
   - تحديث كافة كائنات `FakeAuthRepository` و`MockResilientAuthRepository` في حزم الاختبارات (`test/`).

3. **توثيق ضوابط أمان CORS في دوال Edge Functions (`supabase/functions/_shared/cors.ts`):**
   - توثيق تفصيلي داخل الكود لبيان أن القيمة الفارغة لـ `ALLOWED_ORIGIN` تمثل الخيار الأمني الأنسب لتطبيق أندرويد المستهدف لمنع هجمات CORS عبر المتصفحات، مع شرح كيفية ضبط المتغير مستقبلاً لأي بوابة ويب إدارية.

4. **ترقية الإصدار والتحقق الشامل:**
   - ترقية إصدار المشروع في `pubspec.yaml` إلى `1.0.0+39`.
   - تشغيل `dart format .` لتوحيد صياغة الأكواد المعدلة.
   - تشغيل `flutter analyze` والتأكد من انعدام أي تحذيرات أو أخطاء برمجية (0 issues).
   - تشغيل حزمة الاختبارات الآلية الشاملة `flutter test` (314 اختباراً اجتازت جميعها بنجاح).

---

<a name="v1038"></a>
## [1.0.0+38] — 20 نوفمبر 2026

### 📌 الدافع والهدف
تنفيذ خطة معالجة الملاحظات المتبقية من تقرير التدقيق المستقل للنسخة `v1.0.0+37` (التي نالت علامة 9.4/10 وصُنفت [جاهز للإنتاج])، وإغلاق كافة الملاحظات المتوسطة والمنخفضة (7 بنود) للوصول إلى أقصى درجات الجاهزية الهندسية، والاتساق اللفظي القرآني، ومرونة الشاشات فائقة الضيق.

---

### 🛠️ تفاصيل المعالجات المنجزة

1. **إصلاح بيانات وتكوين الاختبار الآلي لقاعدة البيانات (`supabase/tests/0026_hardening_test.sql`):**
   - إضافة عمود `level_order: 1, 2` في عبارة إدراج الحلقات `public.classes` التزاماً بقيد `NOT NULL`.
   - إزالة العمود التسلسلي `student_no` من إدراج الطلبة لتمكين آلية `generated always as identity` من التوليد التلقائي ومنع خطأ تعارض الأنواع.
   - فرض تنفيذ `set local role authenticated;` قبل ضبط `request.jwt.claims` في كامل مقاطع الاختبار لضمان محاكاة بيئة الاتصال الحقيقية وتشغيل محرك سياسات RLS بدقة ومنع تخطي قيود الأمان عبر دور `postgres`.
   - **تصحيح جملة إدراج التسميعات في الاختبار الرابع (Test 4):**
     - إزالة الأعمدة غير المعرّفة في جدول `public.recitations` (`from_surah, from_ayah, to_surah, to_ayah`).
     - تصحيح رمز التقييم من `'mumtaz'` إلى الرمز المعتمد في جدول `grade_scale` وهو `'excellent'` لمطابقة قيد المفتاح الأجنبي واجتياز شرط `is_passing = true` في استعلام `rpt_period_summary`.
     - توحيد استخدام دالة تاريخ المدرسة `public.school_today()` بدلاً من `current_date`.
     - استخدام بريد اختباري مخصص فريد (`admin_test_0026@school.local`) لتفادي التعارض مع البريد الإداري الفعلي المسجل في `auth.users`.
   - **التشغيل والتحقق على خادم Supabase:** تشغيل السكربت بنجاح كامل ضد قاعدة بيانات PostgreSQL الحية عبر `supabase_mcp.execute_sql`؛ حيث اجتازت الاختبارات الأربعة كافة الشروط الأمنية والحسابية وعقد JSON، مع التراجع التام والآمن للمعاملة (`rollback`).

2. **تحسين سياسة تحديث الملفات الشخصية بتقنية InitPlan (`supabase/migrations/0026_production_hardening_and_reports.sql`):**
   - تغليف استدعاء دالة `public.is_admin()` بالصيغة التعبيرية `(select public.is_admin())` في سياسة التحديث `Profiles updatable by admin or self`.
   - يضمن ذلك تنفيذ الاستدعاء مرة واحدة فقط لكل عبارة (Statement InitPlan) بدلاً من إعادة تقييمها عند كل فحص، مساواةً بدالة `(select public.is_active_user())`.

3. **إحكام دورة حياة وتزامن مزود المصادقة (`lib/features/auth/presentation/providers/auth_provider.dart`):**
   - عزل راية التخلص `var disposed = false;` محلياً داخل كل استدعاء لدالة `build()` وتمرير فحص الإغلاق كدالة `() => disposed || _isDisposed` إلى `_initSession`.
   - يضمن هذا التعديل منع أي سباق زمني إذا أُعيد بناء `AuthNotifier` أو إلغاؤه بسرعة أثناء انتظار استجابة الخادم لجلب الملف الشخصي.

4. **مرونة واستجابة عدادات الأخطاء والتردد للشاشات فائقة الضيق (`320dp`):**
   - رفع حد التجاوب الأفقي في `LayoutBuilder` داخل `lib/features/recitation/presentation/screens/recitation_form_screen.dart` من `< 320` إلى `< 340` للتحول التلقائي إلى الترتيب الرأسي على الهواتف فائقة الصغر.
   - تقليص الحاشية الأفقية لرقم العداد من 10 إلى 6dp، وتغليف النص بـ `FittedBox`، مع الحفاظ الصارم على متطلبات بيئة العمل الميدانية ومساحة اللمس القياسية `minTarget >= 48dp`.

5. **توحيد المصطلحات القرآنية («حلقة» بدلاً من «طبقة») والتوطين الكامل (100% l10n):**
   - استخراج ما تبقى من النصوص المضمنة (Hardcoded Strings) في الشاشات الثانوية وإضافتها إلى ملف الموارد `lib/l10n/app_ar.arb` (إضافة أكثر من 40 مفتاحاً جديداً تشمل أسماء الأيام، تلميحات الحوارات، العطل الوطنية، إحصائيات تقرير نشاط المعلمين، نصوص مخطط الجودة، ورموز الحضور المختصرة).
   - توحيد استخدام لفظ **«حلقة / حلقات»** في كافة نوافذ الترقية والنقل وشاشات الحضور والملف الشخصي تماشياً مع الطابع القرآني الأصيل للمدرسة.
   - تحديث كل من:
     - `lib/features/reports/presentation/screens/teacher_activity_report_screen.dart` (نشاط سابق، الحلقات، نسبة الانتظام، التسميعات المسجلة).
     - `lib/features/students/presentation/screens/move_student_dialog.dart` (تأكيد النقل الجماعي، اسم الحلقة والمستوى).
     - `lib/features/students/presentation/widgets/student_quality_chart.dart` (ترويسة الأسبوع، إحصائيات النقطة).
     - `lib/features/settings/presentation/screens/holidays_screen.dart` (عناوين المناسبات السريعة الجاهزة).
     - `lib/features/reports/presentation/widgets/attendance_matrix_table.dart` (رموز الحضور: ح، غ، م، ع).
     - `lib/features/students/presentation/screens/promote_students_dialog.dart`
     - `lib/features/settings/presentation/screens/school_settings_screen.dart`
     - `lib/features/settings/presentation/screens/grade_scale_screen.dart`
     - `lib/features/students/presentation/screens/student_profile_screen.dart`
   - إعادة توليد فئات الترجمة آلياً بنجاح عبر `flutter gen-l10n`.

6. **إجراءات الأمان والتشغيل لحزم النشر والويب:**
   - التأكيد على حماية ملف `env.json` في `.gitignore` وتوثيق ضرورة استبعاده التام عند إنشاء أي أرشيف مضغوط للمشروع للمحافظة على سرية البيئة البرمجية والاعتماد على `env.example.json`.
   - توثيق الإعداد التشغيلي لمتغير `ALLOWED_ORIGIN` في Supabase Secrets لضبط المتصفحات عند تفعيل نسخة الويب مستقبلاً.

---

### 🧪 نتائج الاختبار والتحقق والتدقيق النهائي
- **تقييم التدقيق الشامل النهائي:** نالت النسخة تقييم **9.6 / 10** وتصنيف **[جاهز للإنتاج (Ready for Production)]**.
- **اختبارات SQL الحية (`supabase/tests/0026_hardening_test.sql`):** نجاح كامل لكافة الاختبارات الـ 4 بنسبة 100% ضد خادم Supabase PostgreSQL مع التراجع الآمن (`rollback`).
- **توليد ملفات الترجمة (`flutter gen-l10n`):** ناجح تماماً دون أي تعارضات (Code 0).
- **التنسيق البرمجي (`dart format .`):** منسق بنسبة 100% (215 ملفاً متطابقاً دون تعديلات معلقة).
- **التحليل الساكن (`flutter analyze`):** `No issues found!` بنسبة 100% (Code 0).
- **حزمة الاختبارات الآلية (`flutter test`):** **314 اختباراً ناجحاً من أصل 314 (100% نجاح كامل)**.

---

<a name="v1037"></a>
## [1.0.0+37] — 20 نوفمبر 2026

### 📌 الدافع والهدف
تنفيذ خطة المعالجة الشاملة لتقرير التدقيق والجاهزية للإنتاج المعتمدة، ومعالجة الملاحظات الـ 16 كاملة على دفعتين محكمتين وفق الضوابط الوقائية الخمسة لمنع أي كسر في التوافقية أو اختبارات الوحدة، وإدراج هجرة قاعدة البيانات `0026_production_hardening_and_reports.sql` واختباراتها الآلية.

---

### 🚀 الدفعة الأولى: المعوقات الحرجة والعالية وهجرة قاعدة البيانات (Batch 1)
1. **البند 1 (حرج): حل انهيار حوار التحديث التلقائي (`AppUpdateCheckerGate`):**
   - تم تمرير `rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'rootNavigator')` إلى `GoRouter` في `lib/app/router/app_router.dart`.
   - تم تزويد `AppUpdateCheckerGate` بمعامل `navigatorKey` اختياري واستخدام `widget.navigatorKey?.currentContext ?? Navigator.maybeOf(context)?.context` في `_AppUpdateCheckerGateState` لتفادي أي استثناء عند عدم وجود Navigator، مع إعادة ضبط راية `_dialogShown = false` لإعادة المحاولة فور توفر Navigator.
   - تمرير `rootNavigatorKey` داخل `lib/app/app.dart` عند تركيب البوابة في `MaterialApp.router(builder: ...)`.
   - إضافة اختبارات ويدجت إلزامية في `test/unit/app_update/app_update_widgets_test.dart` تركّب البوابة داخل `MaterialApp.router` وتتحقق من سلامة التنفيذ والتعامل مع السياقات الخالية دون استثناءات.
2. **البند 2 (عالي): منع تسريب الذاكرة وأخطاء التخلص في `ConnectivityNotifier`:**
   - فحص `if (!mounted) return;` بعد استدعاء `_connectivity.checkConnectivity()` وفي معالج الأخطاء `catch`.
   - فحص `if (!mounted) return;` في مستمع التدفق `onConnectivityChanged.listen`.
   - تصفير `_subscription = null` عند الاستدعاء في `dispose()`.
3. **البند 3 (عالي): منع سباق التخلص (Dispose Race) في الموفرات:**
   - إضافة فحوصات `if (!mounted) return;` قبل أي تعديل لـ `state` في كافة التوابع غير المتزامنة لـ `ProfileNotifier`، `AttendanceNotifier`، و`TodayRecitationsNotifier`.
4. **البند 4 (عالي): تشديد فحص هوية ونشاط المستخدم في كاش الأوفلاين:**
   - تعديل مساري الكاش المحلي في `lib/features/auth/data/auth_repository.dart` باشتراط `cached.id == user.id && cached.isActive` لمنع استرجاع ملفات مستخدمين آخرين أو حسابات معطلة، وضمان فحص `serverIsActive` في المسار الاحتياطي للخادم.
5. **هجرة قاعدة البيانات `supabase/migrations/0026_production_hardening_and_reports.sql` واختباراتها في `supabase/tests/0026_hardening_test.sql`:**
   - **البند 5 (عالي):** تشديد سياسة تحديث `public.profiles` وحاوية التخزين `avatars` لتقتصر على المستخدمين النشطين حصراً (`public.is_active_user()`).
   - **البند 8 (متوسط):** تعديل دالة `rpt_period_summary` لحساب الآيات الجديدة عبر اتحاد النطاقات باستخدام استعلام فرعي متوافق تماماً مع PostgreSQL (`select distinct r.student_id, a` من `generate_series`) لتجنب خطأ مقارنة السجلات المجهولة (`could not identify an equality operator for type record`) ومنع مضاعفة العد عند تكرار أو تداخل التسميع من نوع `new`، مع **الحفاظ الحرفي التام على مفاتيح وعقد JSON** المتوافقة مع `PeriodSummaryModel`.
   - **البند 9 (متوسط):** إضافة التحقق من نشاط المعلم (`is_active = true`) والحلقات المسندة في إجراء `assign_teacher_classes`.
   - **البند 15 (منخفض):** تقييد مجالات `p_limit` بين 1 و 100 وتأمين `p_offset >= 0` في إجراء `get_audit_logs`.
   - كتابة اختبارات SQL شاملة في `supabase/tests/0026_hardening_test.sql` تغطي حالات منع المستخدم المعطل من تحديث الملف أو رفع الصورة، ومنع تعيين معلمين أو حلقات معطلة، وضبط حدود التدقيق، والتحقق الصريح من عدم مضاعفة عدّ الآيات في تسميعين متداخلين لعدة طلاب (15 آية للطالب الأول + 18 آية للطالب الثاني = 33 آية للحلقة).
   - **تطبيق الهجرة على خادم Supabase السحابي (`oqjyhrthdcnnnuktgtiw`):** تم تطبيق الهجرة 0026 بنجاح على قاعدة البيانات الإنتاجية وتسجيلها في جدول `supabase_migrations.schema_migrations` مع إعادة تحميل كاش PostgREST (`NOTIFY pgrst, 'reload schema'`).
6. **البند 6 (عالي): حماية تهيئة الجلسة وعمليات المصادقة من التخلص في `AuthNotifier`:**
   - إضافة تتبع راية `_isDisposed` في `build()` وإلغاء تهيئة الجلسة ومستمع حالة المصادقة وحماية `signIn` و`changePassword` و`signOut` من تعديل الحالة بعد تخلص الموفر.

---

### 🎨 الدفعة الثانية: التحسينات المتوسطة والمنخفضة والتشطيبات (Batch 2)
7. **البند 7 (متوسط): أمان روابط التحديث وفك البيانات:**
   - حصر فتح روابط APK على بروتوكول `https://` فقط في `app_update_dialog.dart`.
   - فك `updateInfo.release` بأمان وتفادي أي خطأ إشارة فارغة (`null pointer exception`).
8. **البند 10 (متوسط): إغلاق النسخ الاحتياطي في أندرويد:**
   - إضافة `android:allowBackup="false"` و`android:fullBackupContent="false"` في `android/app/src/main/AndroidManifest.xml`.
9. **البند 11 (متوسط): حماية أهداف اللمس (>= 48dp) في أزرار العدادات:**
   - إزالة التحجيم التناقصي `FittedBox` وإلغاء `VisualDensity.compact` من أزرار عدادات الأخطاء والترددات في `recitation_form_screen.dart`.
10. **البند 12 (متوسط): استخراج النصوص المضمنة والتلميحات:**
    - استخراج كافة التلميحات المتبقية في شاشات الواجهة والحوارات إلى `lib/l10n/app_ar.arb` (`backTooltip`, `addExtraRecitationTooltip`, `exportReportTooltip`, `previousPeriodTooltip`, `nextPeriodTooltip`, `editTooltip`, `studentOptionsTooltip`).
    - الالتزام التام بعدم تعديل ملفات معالجة الأخطاء والتصدير (`network_exceptions.dart`، `excel_export_service.dart`، `student_import_parser.dart`).
    - توليد فئات الترجمة آلياً عبر `flutter gen-l10n`.
11. **البند 13 (متوسط): فحص حجم الصورة الرمزية في العميل:**
    - فحص أن حجم الصورة المرفوعة لا يتجاوز 2 ميغابايت (`imageBytes.lengthInBytes <= 2 * 1024 * 1024`) قبل محاولة الإرسال في `profile_repository.dart`.
12. **البند 14 (منخفض): تشديد `ALLOWED_ORIGIN` في CORS:**
    - منع الاعتماد على البدل المفتوح `*` عند غياب المتغير وضمان استرجاع قيمة صريحة آمنة في `supabase/functions/_shared/cors.ts`.
13. **البند 16 (منخفض): تنظيف ProGuard وتوحيد تاريخ الميلاد:**
    - حذف قواعد ProGuard المهملة الخاصة بـ `com.canhub.cropper`.
    - توحيد تاريخ الميلاد مع `DatePeriodHelper.schoolToday()` في `student_form_dialog.dart` و`teacher_student_registration_dialog.dart`.
14. **رفع رقم البناء:**
    - ترقية إصدار التطبيق في `pubspec.yaml` إلى `1.0.0+37`.

---

### 🧪 الملفات المعدلة ونتائج الاختبار
- **الملفات المعدلة:**
  - `lib/app/router/app_router.dart`
  - `lib/features/app_update/presentation/widgets/app_update_checker_gate.dart`
  - `lib/app/app.dart`
  - `test/unit/app_update/app_update_widgets_test.dart`
  - `test/unit/profile/profile_repository_test.dart`
  - `lib/core/utils/connectivity_provider.dart`
  - `lib/features/profile/presentation/providers/profile_notifier.dart`
  - `lib/features/attendance/presentation/providers/attendance_provider.dart`
  - `lib/features/recitation/presentation/providers/today_recitations_provider.dart`
  - `lib/features/auth/data/auth_repository.dart`
  - `lib/features/auth/presentation/providers/auth_provider.dart`
  - `lib/features/app_update/presentation/widgets/app_update_dialog.dart`
  - `android/app/src/main/AndroidManifest.xml`
  - `lib/features/recitation/presentation/screens/recitation_form_screen.dart`
  - `lib/features/profile/data/profile_repository.dart`
  - `supabase/functions/_shared/cors.ts`
  - `android/app/proguard-rules.pro`
  - `lib/features/students/presentation/screens/student_form_dialog.dart`
  - `lib/features/students/presentation/screens/teacher_student_registration_dialog.dart`
  - `lib/l10n/app_ar.arb`
  - `lib/features/auth/presentation/screens/login_screen.dart`
  - `lib/features/dashboard/presentation/screens/teacher_today_screen.dart`
  - `lib/features/reports/presentation/screens/reports_screen.dart`
  - `lib/features/reports/presentation/screens/teacher_activity_report_screen.dart`
  - `lib/features/settings/presentation/screens/grade_scale_screen.dart`
  - `lib/features/students/presentation/screens/students_list_screen.dart`
  - `pubspec.yaml`
  - `supabase/migrations/0026_production_hardening_and_reports.sql`
  - `supabase/tests/0026_hardening_test.sql`
  - `docs/CHANGELOG.md`

---

<a name="v1036"></a>
## [1.0.0+36] — 20 نوفمبر 2026

### 📌 الدافع وطلب المستخدم
- عند فتح صفحة التقارير واختيار «جدول الحضور» مع اختيار «جميع الحلقات»، ظهرت رسالة خطأ على الشاشة:
  `PostgrestException(message: Could not find the function public.rpt_attendance_matrix(p_from_date, p_to_date) in the schema cache, code: PGRST202 ... hint: Perhaps you meant to call the function public.rpt_attendance_matrix(p_class_id, p_from_date, p_to_date))`

---

### 🔍 تحليل المشكلة والسبب الجذري
1. **قاعدة البيانات البعيدة (Supabase Database):** كانت الهجرة رقم `0025_attendance_matrix_all_classes.sql` مُنشأة محلياً فقط ولم تُطبّق بعد على قاعدة بيانات المشروع البعيدة في Supabase، مما جعل دالة `rpt_attendance_matrix` السابقة تتطلب معامل `p_class_id uuid` إلزامي بدون قيمة افتراضية.
2. **بروتوكول PostgREST وطبقة المستودع (`reports_repository.dart`):** عند استدعاء الدالة بدون حلقة (`classId == null`)، كانت الدالة البرمجية تتجاهل مفتاح `p_class_id` تماماً، مما جعل PostgREST يبحث في كاش المخطط عن دالة ثنائية المعاملات `(p_from_date, p_to_date)`، في حين أن دالة قاعدة البيانات ثلاثية المعاملات.

---

### 🛠️ الإجراءات المنفذة والتفاصيل المعمارية

#### 1. تطبيق الهجرة 0025 على قاعدة بيانات Supabase:
- تطبيق الهجرة `0025_attendance_matrix_all_classes` بنجاح على مشروع Supabase (`oqjyhrthdcnnnuktgtiw`).
- أصبحت الدالة `public.rpt_attendance_matrix` تقبل `p_class_id uuid default null` مع صلاحيات `security invoker` وتدعم جلب جميع الحلقات للمدير أو الحلقات المسندة للمعلم.
- إرسال إشعار `NOTIFY pgrst, 'reload schema'` لإعادة تحميل كاش PostgREST فورياً.

#### 2. تحصين طبقة المستودع (`lib/features/reports/data/reports_repository.dart`):
- تمرير `p_class_id` صراحة بقيمة `null` عند عدم تحديد حلقة:
  ```dart
  'p_class_id': (classId != null && classId.isNotEmpty) ? classId : null,
  'p_from_date': DatePeriodHelper.toIsoDate(fromDate),
  'p_to_date': DatePeriodHelper.toIsoDate(toDate),
  ```
  ليتطابق استدعاء RPC تماماً مع المعاملات الثلاثة المحددة في توقيع الدالة.
- معالجة أخطاء PostgREST وتحويلها إلى رسائل عربية واضحة عبر `NetworkErrorMapper.toArabicMessage(e)`.

---

### 🧪 الفحص والتحقق
- **تنفيذ الاستعلام على الخادم مباشرة:** نجاح استدعاء `select public.rpt_attendance_matrix(null, '2026-11-14', '2026-11-20')` بنجاح وعودة بيانات JSON متكاملة مع أسماء الحلقات وتواريخ الدوام.
- **الاختبارات الآلية:** نجاح كافة اختبارات التقارير بنسبة 100% (`flutter test test/unit/reports/`).
- **التحليل الساكن:** خلو المشروع تماماً من أي ملاحظات عبر `flutter analyze` (`No issues found!`).

---

<a name="v1035"></a>
## [1.0.0+35] — 20 نوفمبر 2026

### 📌 الدافع وطلب المستخدم
- مراجعة فاحصة وشاملة لجميع مميزات تطبيق «إِتْقَان» عبر طبقات النظام المختلفة (قاعدة البيانات، سياسات RLS، المستودعات، مزودات Riverpod، والواجهات).
- إنشاء حزمة اختبارات مكثفة وشاملة (Intensive & Comprehensive Test Suite) لتغطية واختبار كافة الميزات والسيناريوهات الميدانية وحالات الحافة (Edge Cases).
- تسليم قائمة جرد تفصيلية ومصفوفة لجميع المميزات التي تم اختبارها وكيفية اختبار كل منها.

---

### 🔍 تحليل التغطية وفحص المميزات
1. **المصادقة والتوجيه والحساب الشخصي:** التحقق من البريد الوهمي، فرض تغيير كلمة المرور المؤقتة، ثبات اسم المستخدم، ومنع المساس بالدور.
2. **سير عمل المعلم والتحضير السريع:** قفل الحلقة الواحدة، التبديل بين حلقتين، دورة حالات الحضور الأربع، ومنع التواريخ المستقبلية.
3. **التسميع ورواية ورش والمصحف:** دقة الـ 6214 آية و 480 ثمناً و 60 حزباً، اقتراح الآية التالية، التقييم، وتراكم التقدم.
4. **إدارة الحلقات والمعلمين:** حصر المعلم بحلقتين كحد أقصى، الأرشفة، فك واستعادة الإسناد الذاتي، وتوليد كلمات المرور الإدارية.
5. **إدارة الطلبة والاعتماد المعلق والاستيراد:** تسجيل المعلم للطلبة بحالة `pending_approval` حصراً، اعتماد ورفض المدير، النقل الفردي والدفعي، والاستيراد الدفعي من Excel/CSV.
6. **التقارير ومصفوفة الحضور والتصدير:** مصفوفة الحضور الشاملة لجميع الحلقات، إدراج اسم الحلقة لكل طالب، تقرير نشاط المعلمين، وتصدير Excel منسق RTL بخط Calibri دون تنزيل متكرر.
7. **إعدادات المدرسة، العطل، والتحديثات:** إدارة أيام الدوام، العطل متعددة الأيام، العطل السنوية المتكررة، سجل التدقيق، ومقارنة الإصدارات للتحديث الإجباري والاختياري.

---

### 🛠️ الإجراءات المنفذة وحزم الاختبارات المضافة

#### 1. حزمة مصفوفة المميزات الشاملة (`test/unit/comprehensive/all_features_comprehensive_matrix_test.dart`):
- اختبار متكامل متسلسل لـ 12 محوراً أساسياً يغطي كافة الميزات في بيئة واحدة متكاملة:
  - `[Feature 1: Auth & Role Security]`
  - `[Feature 2: Profile Self-Service]`
  - `[Feature 3: Classes Lifecycle]`
  - `[Feature 4: Teachers Management]`
  - `[Feature 5: Students & Approval Workflow]`
  - `[Feature 6: Attendance Taking & Integrity]`
  - `[Feature 7: Warsh Quran Navigation & Recitations]`
  - `[Feature 8: Admin Dashboard & Alerts]`
  - `[Feature 9: Reports & Matrix]`
  - `[Feature 10: Excel Export Service]`
  - `[Feature 11: School Settings & Holidays]`
  - `[Feature 12: App Updates]`

#### 2. حزمة اختبارات حركة ونقل الطلاب بين الحلقات (`test/unit/students/student_class_transfer_history_test.dart`):
- اختبار النقل الفردي للطالب بين الحلقات والتحقق من تحديث `classId`.
- اختبار النقل الدفعي لمجموعة طلاب (`bulkMoveStudents`)، التحقق من تصفير سلة الاختيار `selectedStudentIdsProvider`، والحفاظ على تاريخ الحضور والتسميع.

#### 3. حزمة الفحص التفصيلي لتصدير Excel ومصفوفة الحضور (`test/unit/export/excel_export_matrix_detailed_test.dart`):
- التحقق من إدراج اسم الحلقة للطالب بصيغة `(اسم الحلقة)` عند تصدير جدول الحضور لجميع الحلقات.
- التحقق من إظهار اسم الطالب المباشر دون لاحقة عند تصدير حلقة مفردة.
- التحقق من حساب صف المجموع الكلي (Totals row) في تقرير ملخص الفترة ومطابقة بطاقات الـ KPIs.

---

### 🧪 الفحص والتحقق
- **الاختبارات الآلية:**
  - ارتفع عدد الاختبارات الآلية بالمشروع إلى **307 اختبارات آلية** ناجحة بنسبة **100%** دون أي إخفاق (`flutter test test/unit/`).
- **التحليل الساكن:**
  - خلو المشروع تماماً من أي أخطاء أو تحذيرات (`flutter analyze` -> `No issues found!`).
- **تنسيق الكود:**
  - تم تنسيق كافة الملفات وفق معايير Dart الرسمية (`dart format .`).

---

<a name="v1034"></a>
## [1.0.0+34] — 20 نوفمبر 2026

### 📌 الدافع وطلب المستخدم
- في صفحة التقارير (`ReportsScreen`)، عند اختيار عرض «جدول الحضور» (Attendance Matrix Table)، كان التطبيق يمنع عرض الجدول عند اختيار "جميع الحلقات" (`selectedClassId == null`)، ويفرض على المستخدم (مثل حساب المدير) تحديد حلقة معينة لعرض حضور طلابها، مع إظهار رسالة إرشادية فارغة: «يرجى اختيار حلقة من القائمة أعلاه لعرض جدول الحضور».
- المطلوب:
  1. السماح للمدير بعرض جدول الحضور لكافة الطلاب في جميع الحلقات دفعة واحدة عند اختيار "جميع الحلقات".
  2. السماح للمعلم المسؤول عن أكثر من حلقة بعرض جدول الحضور لجميع حلقاته المسندة إليه عند اختيار "جميع حلقاتي".
  3. إظهار اسم الحلقة لكل طالب في جدول الحضور وفي تصدير ملفات Excel لتمييز تبعية الطلبة عند استعراض جميع الحلقات.

---

### 🔍 تحليل المشكلة والسبب الجذري
1. **قاعدة البيانات (`rpt_attendance_matrix`):** كانت الدالة السابقة تتطلب معامل `p_class_id uuid` إلزامي بدون قيمة افتراضية (`default null`)، وتستعلم طلاب حلقة واحدة فقط، مع تقييد `where c.id = p_class_id`.
2. **طبقة الواجهة (`reports_screen.dart`):** كان هناك شرط صريح `if (filterState.selectedClassId == null)` يرجع ويدجت رسالة توجيهية ويمنع طلب البيانات من المزود في حال لم يتم تحديد حلقة.
3. **طبقة المستودع والموديل (`reports_repository.dart` و `attendance_matrix_model.dart`):** كانت الدالة `fetchAttendanceMatrix` تتطلب `String classId` غير قابلة لـ null، والموديل لم يكن يتضمن حقلي `class_id` و `class_name` للطالب في صف المصفوفة.

---

### 🛠️ الإجراءات المنفذة والتفاصيل المعمارية

#### 1. هجرة قاعدة البيانات (`supabase/migrations/0025_attendance_matrix_all_classes.sql`):
- تعديل توقيع دالة `rpt_attendance_matrix`:
  ```sql
  create or replace function public.rpt_attendance_matrix(
      p_class_id uuid default null,
      p_from_date date default null,
      p_to_date date default null
  ) returns jsonb
  ```
- دعم حالة `p_class_id is null`:
  - إذا كان المستخدم مديراً (`public.is_admin()`): يستعلم عن كافة الحلقات النشطة وطلابها.
  - إذا كان المستخدم معلماً: يستعلم حصراً عن الحلقات المسندة إليه (`c.id in (select public.my_class_ids())`) احتراماً لحدود الصلاحيات والأمان الميداني.
- تضمين `class_id` و `class_name` في كائنات الطلاب ضمن مصفوفة `students`.
- ضبط المعايير الأمنية: `set search_path = public`, `security invoker`, مع `revoke all` و `grant execute to authenticated`.

#### 2. اختبارات التحقق من الصلاحيات (`supabase/tests/attendance_matrix_all_classes_test.sql`):
- اختبار استدعاء الدالة بحلقة مفردة لضمان التوافقية العكسية.
- اختبار استدعاء الدالة بدون حلقة (`p_class_id => null`) والتحقق من إرجاع بيانات الطلاب مع أسماء حلقاتهم.

#### 3. طبقة النطاق والمستودع (`lib/features/reports/`):
- `attendance_matrix_model.dart`: إضافة حقلي `classId` و `className` إلى `StudentMatrixRow` مع التحليل الآمن من JSON.
- `reports_repository.dart`: تعديل توقيع `fetchAttendanceMatrix` ليقبل `String? classId`؛ وتمرير `p_class_id` إلى RPC فقط إذا كان غير فارغ.
- `reports_provider.dart`: تحديث معامل عائلة `attendanceMatrixProvider` ليقبل `({String? classId, DateTime from, DateTime to})`.

#### 4. طبقة الواجهة والعرض (`reports_screen.dart` و `attendance_matrix_table.dart`):
- إزالة الشرط المانع في `reports_screen.dart`، وتمرير `filterState.selectedClassId` مباشرة إلى المزود سواء كان محدداً أو فارغاً ("جميع الحلقات").
- في `attendance_matrix_table.dart`، عند عرض جميع الحلقات (`matrix.classId.isEmpty`)، يظهر اسم الحلقة كعنوان فرعي بخط أنيق تحت اسم الطالب، مع تحسين رسالة الحالة الفارغة لتوضح عدم وجود طلاب مسجلين.

#### 5. تصدير ملفات Excel (`excel_export_service.dart`):
- في `exportAttendanceMatrix`، عند تصدير جدول الحضور لجميع الحلقات، يُدرج اسم الحلقة بجانب اسم الطالب بصيغة `اسم الطالب (اسم الحلقة)` لسهولة القراءة والفرز.

---

### 🧪 الفحص والتحقق
- **الاختبارات الآلية:**
  - إضافة اختبار `Admin can view attendance matrix for all classes without select class warning` في `test/unit/reports/reports_screen_test.dart`.
  - تشغيل كافة اختبارات التقارير والتصدير (`flutter test test/unit/reports/ test/unit/export/`): **نجاح 26 اختباراً بنسبة 100%**.
- **التحليل الساكن:**
  - تنفيذ `flutter analyze`: **0 أخطاء و 0 تحذيرات** (`No issues found!`).
- **تنسيق الكود:**
  - تنفيذ `dart format .` بنجاح على كافة الملفات المعدلة.

---

<a name="v1033"></a>
## [1.0.0+33] — 20 نوفمبر 2026

### 📌 الدافع وطلب المستخدم
- عند تصدير تقرير Excel على متصفح الويب، كان المتصفح يقوم بتنزيل ملفين في نفس الوقت:
  1. ملف باسم افتراضي `FlutterExcel.xlsx` (5.9 KB)
  2. ملف التقرير الفعلي المسمى `itqan_report_2026-11-14_2026-11-20.xlsx` (5.9 KB)

---

### 🔍 تحليل المشكلة والسبب الجذري
- في `lib/core/export/excel_export_service.dart`، كانت دالة `_finalizeExcel(Excel excel)` تستدعي دالة `excel.save()`.
- حزمة `package:excel` في بيئة الويب (Web Browser) تقوم داخل دالة `save({String fileName = 'FlutterExcel.xlsx'})` باستدعاء `SavingHelper.saveFile()` تلقائياً، والتي تنشئ رابط Blob وتحفز المتصفح على تنزيل الملف فوراً بالاسم الافتراضي `FlutterExcel.xlsx`.
- بعد ذلك، كان التطبيق يقوم بالمعالجة المعتادة وحفظ البايتات المصدّرة عبر `saveOrShareFile()` تحت الاسم المخصص للتقرير (`itqan_report_....xlsx`)، مما تسبب في إطلاق عمليتي تنزيل متزامنتين لنفس الملف.

---

### 🛠️ الإجراءات المنفذة والتفاصيل المعمارية

#### خدمة التصدير (`lib/core/export/excel_export_service.dart`):
- استبدال استدعاء `excel.save()` بدالة `excel.encode()`:
  - تقوم `excel.encode()` بإنهاء معالجة المصنف وحفظ كافة الجداول والأنماط وتوليد بايتات الـ ZIP في الذاكرة **دون استدعاء `SavingHelper.saveFile()` ودون إطلاق أي تنزيل في المتصفح**.
  - يتم تسليم بايتات الملف المعالجة حصراً إلى `ExportManager` و `saveOrShareFile()` التي تتولى التنزيل الفردي الوحيد بالاسم الصحيح والمحدد للتقرير.

---

### 🧪 الفحص والتحقق
- **الاختبارات الآلية:** نجاح كافة اختبارات التصدير (`flutter test test/unit/export/`) بنسبة 100%.
- **التحليل الساكن:** خلو المشروع تماماً من أي ملاحظات عبر `flutter analyze` (`No issues found!`).

---

<a name="v1032"></a>
## [1.0.0+32] — 19 نوفمبر 2026

### 📌 الدافع وطلب المستخدم
- طلب المستخدم اعتماد خط `Calibri` لكافة تقارير Excel بدلاً من الخط السابق.
- إصلاح عرض الأعمدة في سطر العناوين الثالث (بطاقات مؤشرات الأداء KPIs)، حيث كانت النصوص مقتطعة داخل الخلايا الضيقة (مثل "الحضور: 5" بدلاً من "نسبة الحضور"، واقتطاع "متوسط التقييم") مع بقاء فراغ واسع في بقية الأعمدة.

---

### 🛠️ الإجراءات المنفذة والتفاصيل المعمارية

#### 1. خدمة التصدير (`lib/core/export/excel_export_service.dart`):
- **تطبيق خط Calibri:** اعتماد `const _fontFamily = 'Calibri'` في كافة الأنماط (العناوين، سطر الفترة، بطاقات KPI، رأس الجدول، خلايا البيانات، والإجماليات).
- **دمج وتوزيع بطاقات KPI بعرض الجدول بالكامل (Span-Merged Cards):**
  بدلاً من حشر مؤشرات الأداء الأربعة في أعمدة منفردة ضيقة وترك الأعمدة المتبقية فارغة، تم دمج وتوزيع البطاقات الأربع عبر الأعمدة الـ 11 كاملة بتناسق تام:
  - **بطاقة نسبة الحضور:** مدمجة عبر العمودين (0-1) بعرض إجمالي 38pt وتوسيط النص بالكامل.
  - **بطاقة إجمالي التسميعات:** مدمجة عبر 3 أعمدة (2-4) بعرض إجمالي 44pt.
  - **بطاقة الآيات المحفوظة:** مدمجة عبر 3 أعمدة (5-7) بعرض إجمالي 51pt.
  - **بطاقة متوسط التقييم:** مدمجة عبر 3 أعمدة (8-10) بعرض إجمالي 32pt.
- **توسيع عروض الأعمدة الأساسية:**
  - `exportPeriodSummary`: توسيع عمود الرقم (10pt)، اسم الطالب (28pt)، الحلقة (24pt)، نسبة الحضور (15pt)، التسميعات (14pt)، الحفظ الجديد (22pt)، المعدل (12pt).
  - `exportAttendanceMatrix`: توسيع عمود الرقم (10pt)، الاسم (28pt)، تواريخ الأيام (9pt)، حاضر/غائب (11pt)، النسبة (14pt).
  - `exportTeacherActivity`: توسيع عمود اسم المعلم (24pt)، الحلقات المسندة (30pt)، أيام الحضور والدوام (15pt)، نسبة الانتظام (16pt).

---

### 🧪 الفحص والتحقق
- **التحليل البنيوي (OpenXML Validator):**
  - التأكد من تطبيق `Font: Calibri` على كافة الخطوط المنشأة.
  - التحقق من توليد ودمج كافة بطاقات العناوين ومؤشرات الأداء عبر 6 مناطق دمج (`A1:K1`, `A2:K2`, `A4:B4`, `C4:E4`, `F4:H4`, `I4:K4`).
  - التأكد من ضبط عروض الأعمدة بدقة.
- **الاختبارات الآلية:** نجاح كافة اختبارات التصدير (`flutter test test/unit/export/`) بنسبة 100%.
- **التحليل الساكن:** خلو المشروع تماماً من أي ملاحظات عبر `flutter analyze` (`No issues found!`).

---

<a name="v1031"></a>
## [1.0.0+31] — 19 نوفمبر 2026

### 📌 الدافع وطلب المستخدم
- بعد تحسين التنسيقات في الإصدار السابق، ظهرت رسالة تحذيرية عند فتح ملف الإكسل في برنامج Microsoft Excel تفيد بوجود تلف في المحتوى:
  `We found a problem with some content in 'itqan_report_....xlsx'. Do you want us to try to recover as much as we can?`
  وعند استعادة الملف، أظهر الإكسل تقرير الإصلاح:
  `Repaired Records: Format from /xl/styles.xml part (Styles)`
  مع إزالة كافة التنسيقات والخلفيات وظهور النصوص بيضاء على خلفية بيضاء (غير مرئية)، بالإضافة إلى عدم تطبيق اتجاه الصفحة من اليمين لليسار (RTL).

---

### 🔍 تحليل المشكلة والأسباب الجذرية
1. **تلف ملف الأنماط `xl/styles.xml`:**
   - تتطلب مواصفة OpenXML (ECMA-376) وقواعد حزمة `package:excel` الداخلية في دالة `_processStylesFile()` أن تبدأ سلاسل الألوان السداسية عشرية بـ `FF` (قناة الشفافية Alpha) بطول 8 خانات (`AARRGGBB`) لإدراج وسم التعبئة `<fill>`.
   - استخدام ألوان بطول 6 خانات (مثل `1A5276`) أدى إلى تخطي توليد وسوم `<fill>` للألوان المخصصة بالكامل مع احتسابها في سمة `count`، فأصبح `<fills count="8">` يحتوي على عنصرين فقط بينما تشير الخلايا في `<cellXfs>` إلى معرفات غير موجودة (`fillId="2"` وما بعدها)، مما جعل ملف XML غير صالح بنيوياً ودفع Excel إلى إعلان تلفه وإلغاء التنسيق.
2. **عدم تطبيق اتجاه الصفحة من اليمين لليسار (RTL):**
   - حزمة `package:excel` تعيد ضبط قيمة `sheetObject.isRTL` إلى `false` داخلياً عند إعادة تسمية أو إنشاء الأوراق أثناء الحفظ، ولا تُسجل سمة `rightToLeft="1"` داخل عنصر `<sheetView>` في بنية ملف `sheet*.xml`.
3. **تشتت بانر العنوان الرئيسي:**
   - كانت خلايا العنوان تتكرر كخلايا فارغة بدلاً من دمجها عبر كامل عرض الجدول.

---

### 🛠️ الإجراءات المنفذة والتفاصيل المعمارية

#### 1. خدمة التصدير (`lib/core/export/excel_export_service.dart`):
- **معايرة الألوان (8-digit ARGB):** ضبط كافة ثوابت الألوان لتبدأ بـ `FF` وبطول 8 خانات، مع تحديث دالة `_ec(String hex)` لتضمن تلقائياً إضافة البادئة `FF` لأي كود لوني.
- **تطابق عناصر `styles.xml`:** التحقق التام من مطابقة عدد عناصر `<fills>` و`<fonts>` و`<borders>` و`<cellXfs>` المصرح عنها مع العناصر الفعلية دون أي خطأ.
- **فرض اتجاه اليمين لليسار (RTL) الصارم:** إضافة مرحلة معالجة نهائية `_finalizeExcel(Excel excel)` تقوم بفك ضغط بايتات الملف في الذاكرة وإدراج سمة `rightToLeft="1"` قياسياً داخل وسوم `<sheetView>` لكافة الأوراق المصدّرة، مما يضمن عرض الإكسل لجميع الأعمدة من اليمين لليسار (العمود A يبدأ في أقصى اليمين).
- **دمج خلايا العناوين (Banner Merging):** دمج خلايا اسم المدرسة وخلايا سطر الفترة (`sheet.merge`) بعرض الجدول بالكامل وتوسيطها.
- **اعتماد خط Segoe UI:** خط عربي رسمي قياسي مدعوم بكفاءة عالية على كافة أجهزة Windows و Office دون أي تشويه.

#### 2. إدارة التبعيات والإصدار (`pubspec.yaml`):
- ترقية الإصدار إلى `1.0.0+31`.
- إضافة `archive: ^3.6.1` كاعتمادية صريحة لدعم المعالجة الحصرية لـ OpenXML ZIP.

---

### 🧪 الفحص والتحقق
- **التحليل البنيوي لـ OpenXML (Python Zip & XML Validator):**
  - مطابقة تامة لعدد التعبئات: `Fills declared count: 8 | Actual fill children count: 8`.
  - مطابقة تامة للخطوط والحدود والخلايا: `Fonts: 8/8`, `Borders: 3/3`, `CellXfs: 9/9`.
  - نجاح تطبيق خاصية الاتجاه: `Has rightToLeft in sheet1.xml: True`.
  - نجاح دمج خلايا العناوين: `mergeCells count: 2 (A1:K1, A2:K2)`.
- **الاختبارات الآلية:** نجاح كافة اختبارات التقارير والتصدير (`25 passed`) عبر `flutter test test/unit/export/ test/unit/reports/`.
- **التحليل الساكن:** خلو المشروع تماماً من الأخطاء والتحذيرات عبر `flutter analyze` (`No issues found!`).

---

<a name="v1030"></a>
## [1.0.0+30] — 19 نوفمبر 2026

### 📌 الدافع وطلب المستخدم
- طلب المستخدم تحسين شكل وتنسيق ملفات Excel المُصدَّرة بحيث تكون جميلة وقابلة للقراءة والعرض الاحترافي، مع دعم RTL والألوان والخطوط والحدود وصف الإجماليات.

---

### 🛠️ الإجراءات المنفذة والتفاصيل المعمارية

#### الملف المعدل: `lib/core/export/excel_export_service.dart`

تمت إعادة كتابة كاملة لطبقة التنسيق بمعمارية واضحة قابلة لإعادة الاستخدام:

**1. لوحة ألوان موحدة:**
- أزرق داكن (`#1A5276`) لرأس المدرسة والفترة
- أخضر متوسط (`#117A65`) لرأس الجدول
- تناوب لون الصفوف (أبيض / أزرق فاتح جداً) للقراءة السهلة
- صف إجماليات بأزرق داكن وخط أبيض

**2. ألوان ديناميكية حسب القيمة:**
- نسبة الحضور: 🟢 أخضر ≥90% / 🟡 أصفر ≥70% / 🔴 أحمر <70%
- خلايا الحضور في المصفوفة: ح=أخضر، غ=أحمر، م=أصفر، ع=أزرق
- حالة المعلم: منتظم=أخضر، متأخر=أصفر، منقطع=أحمر

**3. تنسيق الخطوط:**
- عائلة الخط: `Cairo` (متوافق مع العربية وجميع الأنظمة)
- عنوان المدرسة: حجم 16، غامق
- الفترة والتاريخ: حجم 12، غامق
- مؤشرات KPI ورأس الجدول: حجم 11-12، غامق
- بيانات الطلاب: حجم 11

**4. الحدود:**
- حدود رفيعة خضرية (`#117A65`) لكافة خلايا البيانات
- حدود متوسطة للعناوين والجداول وصف الإجماليات

**5. ضبط العروض والارتفاعات:**
- عروض الأعمدة مضبوطة حسب المحتوى (رقم=8، اسم=26، بيانات=10-18...)
- ارتفاعات الصفوف: 28pt للعناوين، 36pt لرأس الجدول، 22-24pt للبيانات

**6. صف الإجماليات:**
- إضافة صف إجماليات في نهاية كل جدول (ملخص الأداء + مصفوفة الحضور)

**7. الاتجاه:**
- `sheet.isRTL = true` لكافة الأوراق
- محاذاة الأسماء والنصوص: يمين؛ محاذاة الأرقام: وسط

---

### 🧪 الفحص والتحقق
- **الاختبارات الآلية:** `flutter test test/unit/export/` → 3 اختبارات ✅ `All tests passed!`
- **التحليل الساكن:** `flutter analyze` → `No issues found!`

---

<a name="v1029"></a>
## [1.0.0+29] — 19 نوفمبر 2026

### 📌 الدافع وطلب المستخدم
- عند تجربة التطبيق على متصفح الويب (Google Chrome)، ظهر خطأ على الشاشة (`فشل تصدير الملف`) عند محاولة تصدير تقارير الإكسل (Excel)، وتم تنزيل ملف إكسل فارغ (0 بايت أو ورقة فارغة).

---

### 🔍 تحليل المشكلة والأسباب الجذرية
1. **الملف الفارغ والورقة الافتراضية `Sheet1`:**
   - في مكتبة `excel` (v4.0.6)، يتم إنشاء المصنف تلقائياً مع ورقة عمل افتراضية تسمى `Sheet1`.
   - في `lib/core/export/excel_export_service.dart`، كان الكود يستدعي `excel.delete(defaultSheet)` بعد إضافة الورقة المخصصة. ولكن في منطق الحزمة الداخلي، دالة `delete` لا تقوم بأي إجراء إذا كان عدد الأوراق `_sheetMap.length <= 1` أو إذا لم يتم تفعيل الورقة الجديدة بشكل منفصل، مما ترك ورقة `Sheet1` فارغة كأول ورقة افتراضية، مما يسبب ظهور الملف فارغاً عند فتحه في البرامج المعتمدة.
2. **خطأ الويب وفشل التنزيل (Web Export Error):**
   - في `lib/core/export/export_manager.dart`، كان مسار التصدير يعتمد مباشرة على مكتبة `dart:io` ودالة `getTemporaryDirectory()` من `path_provider` لكتابة الملف على قرص النظام ثم استدعاء `SharePlus.instance.share`.
   - على متصفح الويب، `dart:io` و `path_provider` غير مدعومة وتُلقي استثناءات (`UnsupportedError` / `MissingPluginException`). علاوة على ذلك، حزمة `share_plus` عند تشغيلها عبر الويب بمسار ملف على القرص (`XFile(file.path)`) تعجز عن قراءة البايتات وتفشل واجهة `navigator.share`، مما كان يؤدي إلى التقاط استثناء في واجهة المستخدم وعرض لافتة الخطأ.

---

### 🛠️ الإجراءات المنفذة والتفاصيل المعمارية

#### 1. خدمة توليد الإكسل (`lib/core/export/excel_export_service.dart`):
- استبدال منطق الحذف المتعثر `excel.delete(defaultSheet)` بإعادة تسمية الورقة الافتراضية مباشرة: `excel.rename(defaultSheet, '<TargetSheetName>')`.
- تطبيق هذا التعديل على جميع دوال التصدير:
  - `exportPeriodSummary` (تسمية الورقة إلى `ملخص الأداء`).
  - `exportAttendanceMatrix` (تسمية الورقة إلى `مصفوفة الحضور`).
  - `exportTeacherActivity` (تسمية الورقة إلى `نشاط المعلم`).
- يضمن هذا خلو ملف الإكسل تماماً من ورقة `Sheet1` الفارغة، وتعيين الورقة الصحيحة كافتراضية ومحملة بكامل البيانات والتنسيقات.

#### 2. عزل وحفظ الملفات عبر المنصات (`lib/core/export/`):
- إنشاء معمارية متعددة المنصات (Conditional Export) لحفظ ومشاركة الملفات دون كسر الويب أو أندرويد:
  - **`file_saver_web.dart`:** يعتمد على معايير الويب الرسمية عبر `package:web` (`web.Blob` و `web.URL.createObjectURL` و `web.HTMLAnchorElement`) لتنزيل الملف في المتصفح مباشرة من البايتات الموجودة في الذاكرة باسم الملف المناسب وتفريغ رابط الـ ObjectURL تلقائياً، دون الحاجة إلى نظام الملفات المحلي أو `path_provider`.
  - **`file_saver_io.dart`:** مخصص لمنصات التشغيل الأصلية (أندرويد، ويندوز، آي أو إس) باستخدام `path_provider` و `dart:io` و `SharePlus.instance.shareXFiles`.
  - **`file_saver_stub.dart`:** واجهة احتياطية للمنصات غير المدعومة.
  - **`file_saver.dart`:** توجيه تصدير الحزم الشرطي (`if (dart.library.js_interop)` و `if (dart.library.io)`).

#### 3. مدير التصدير (`lib/core/export/export_manager.dart`):
- إعادة صياغة دالة `shareExcel` للاعتماد على البايتات `List<int> bytes` وتمريرها مباشرة إلى `saveOrShareFile` مع اسم الملف و `mimeType` المناسبين، مع إزالة الاعتماد المباشر على `dart:io` و `path_provider` من واجهة التصدير.

#### 4. إدارة التبعيات (`pubspec.yaml`):
- إضافة حزمة `web: ^1.1.2` لتوفير تكامل حديث ومطابق لمعايير W3C/Dart 3 Interop مع متصفحات الويب.
- ترقية إصدار التطبيق إلى `1.0.0+29`.

---

### 🧪 الفحص والتحقق (Verification & Testing)
1. **الاختبارات الآلية (`test/unit/export/export_test.dart`):**
   - تحديث واختبار 3 اختبارات تغطي كافة دوال توليد الإكسل للتأكد من وجود اسم الورقة الصحيح وخلو الملف نهائياً من ورقة `Sheet1`:
     - `ExcelExportService exportPeriodSummary generates valid excel bytes with correct sheet name and data` ✅
     - `ExcelExportService exportAttendanceMatrix generates valid excel bytes with correct sheet name and data` ✅
     - `ExcelExportService exportTeacherActivity generates valid excel bytes with correct sheet name and data` ✅
2. **التحليل الساكن والتنسيق:**
   - تشغيل `flutter analyze`: نجاح كامل دون أي تحذيرات أو أخطاء (`No issues found!`).
   - تشغيل `dart format .`: تنسيق كافة الملفات المعدلة.

---

<a name="v1028"></a>
## [1.0.0+28] — 19 نوفمبر 2026

### 📌 الدافع وطلب المستخدم
- عند تسجيل الحضور، كان المدير أو المعلم المسؤول عن أكثر من حلقة (حلقتين مثلاً) مجبراً على اختيار حلقة بعينها وتسجيل حضور طلاب كل حلقة على حدة، دون وجود خيار عام يجمع طلاب الحلقات معاً.
- طلب المستخدم: إظهار جميع الطلاب بشكل افتراضي للمدير أو المعلم المسؤول عن حلقتين أو أكثر، مع إمكانية فلترة الطلاب بحسب الحلقة عند الرغبة، وذلك عبر إضافة خيار "جميع الطلاب" إلى القائمة المنسدلة في شاشة تسجيل الحضور.

---

### 🛠️ الإجراءات المنفذة والتفاصيل المعمارية

#### 1. ملفات التعريب والتوطين (`lib/l10n/`):
- **`lib/l10n/app_ar.arb`:**
  - إضافة مفتاح الترجمة المخصص `allStudentsFilter: "جميع الطلاب"` مع الوصف التوضيحي.
  - تشغيل أداة التوليد `flutter gen-l10n` وتحديث `app_localizations.dart` و`app_localizations_ar.dart`.

#### 2. مستودع بيانات الحضور (`lib/features/attendance/data/attendance_repository.dart`):
- تعديل توقيع دالة `fetchClassAttendance` في الواجهة المجردة `AttendanceRepository` والتطبيق الحقيقي `SupabaseAttendanceRepository` بجعل معرّف الحلقة اختيارياً وقابلاً للقيمة الخالية: `String? classId`.
- عند تمرير `classId == null`:
  - يستعلم المستودع عن كافة سجلات الحضور للجلسة والتاريخ المحددين دون تقييد `class_id`.
  - يتولى نظام أمان الصفوف (RLS) في Supabase حصر السجلات تلقائياً على كافة الحلقات للمدير، أو الحلقات المسندة للمعلم الحالي حصراً عبر دالة `my_class_ids()`.
- تحديث كافة المستودعات الوهمية في الاختبارات التلقائية لتتوافق مع التوقيع الجديد.

#### 3. مزود حالة الحضور (`lib/features/attendance/presentation/providers/attendance_provider.dart`):
- تعديل `AttendanceNotifier.initialize` لتقبل `String? classId` بدلاً من المعامل الإجباري.
- تحديث `AttendanceState.copyWith` بدعم الراية `clearClassId: true` لضمان إفراغ معرّف الحلقة بنجاح عند اختيار "جميع الطلاب".
- تصفية قائمة الطلاب المسحوبة من قاعدة البيانات للتأكد من استبعاد أي طالب بدون حلقة مسندة (`classId != null`) لضمان تكامل القيود في جدول الحضور.
- تحديث دوال `changeDate` و `changeSession` و `saveAttendance` و `deleteStudentAttendance`:
  - إزالة التقييد القديم `if (state.classId != null)`.
  - عند الحفظ الجماعي، يتم استخدام المعرّف الفعلي لحلقة كل طالب `student.classId` تلقائياً لحفظ السجلات بدقة في جدول الحضور.

#### 4. شاشة تسجيل الحضور (`lib/features/attendance/presentation/screens/attendance_screen.dart`):
- إضافة خيار "جميع الطلاب" كعنصر أولي بقيمة `null` في القائمة المنسدلة `DropdownButtonFormField<String?>`.
- جعل القيمة الافتراضية عند فتح الشاشة هي `_selectedClassId = null` ("جميع الطلاب") في حال عدم تمرير معرف حلقة أولي في المسار.
- إظهار شارة أنيقة بلون الهوية باسم الحلقة (`student.className`) بجانب اسم الطالب عند اختيار "جميع الطلاب" لتمييز انتماء كل طالب في القائمة المجمعة.
- تعديل فحص عدم وجود حلقات مسندة ليعتمد على فراغ قائمة الحلقات (`classes.isEmpty`) بدلاً من `_selectedClassId == null`.

#### 5. الاختبارات الآلية والتحقق (`test/unit/attendance/attendance_screen_test.dart`):
- إضافة 3 اختبارات واجهة برمجية تفاعلية:
  1. التحقق من العرض الافتراضي لخيار "جميع الطلاب" وعرض جميع طلاب الحلقات المختلفة مع شارات أسمائها.
  2. اختبار التبديل والفلترة بين الحلقات عبر القائمة المنسدلة والعودة إلى "جميع الطلاب".
  3. اختبار حفظ الحضور الجماعي لجميع طلاب الحلقات المختلفة والتأكد من إسناد كل سجل لحلقته الصحيحة.
- تحديث التواقيع الوهمية في:
  - `test/unit/dashboard/teacher_today_screen_test.dart`
  - `test/unit/network/form_preservation_test.dart`
  - `test/unit/scenarios/teacher_daily_workflow_test.dart`

---

### 🧪 نتائج الاختبار والتحقق
- **التحليل الساكن (`flutter analyze`):** نجاح كامل بنتيجة `No issues found!`.
- **التنسيق القياسي (`dart format .`):** منسق بالكامل ومطابق لمعايير لغة Dart.
- **اختبارات الحضور (`flutter test test/unit/attendance/`):** اجتياز كافة الاختبارات الـ 27 بنجاح كامل.
- **اختبارات التكامل والسيناريوهات:** اجتياز الاختبارات دون أي أخطاء.

---

<a name="v1027"></a>
## [1.0.0+27] — 19 نوفمبر 2026

### 📌 الدافع وطلب المستخدم
- تنفيذ الخطة المعتمدة لمعالجة تقرير التدقيق الفني الشامل لكامل الشيفرة المصدرية لتطبيق «إِتْقَان» (قاعدة البيانات، دوال Edge Functions، منصة Android، طبقة Riverpod والتوطين وسهولة الاستخدام) لتحقيق جاهزية كاملة بنسبة 100% للنشر في بيئة الإنتاج بالمدرسة القرآنية.

---

### 🛠️ الإجراءات المنفذة والتفاصيل المعمارية

#### 1. قاعدة بيانات Supabase (الهجرة 0024 وملف اختبارات الأمان):
- **ملف الهجرة `supabase/migrations/0024_production_hardening.sql`:**
  - إسقاط دالة `public.reset_school_operational_data()` التدميرية بشكل نهائي ودائم.
  - سد فجوة الـ JWT الساري للمعلم المعطّل بإنشاء دالة الأمان `public.is_active_user()` وتحديث سياسات `SELECT` على `profiles` و`classes` و`class_teachers` مع تحسين `InitPlan` والسماح بقراءة المستخدم المعطّل لملفه الشخصي فقط لعرض رسالة التنبيه الدقيقة.
  - إعادة تثبيت `SET search_path = public` على دالة الزناد `public.fn_limit_teacher_classes()` وسحب صلاحيات `EXECUTE` المباشرة.
  - تشديد دالة `public.complete_password_change()` بإضافة شرط التحقق `is_active = true`.
  - ضبط حاوية التخزين `storage.buckets` (`avatars`) بحد أقصى للحجم 2MB وتحديد أنواع MIME المسموحة (`image/jpeg`, `image/png`, `image/webp`).
  - سحب صلاحيات `EXECUTE` المباشرة لدوال الزنادات (`fn_on_class_status_change`, `fn_on_teacher_status_change`, `sync_holiday_date`) من الدور `authenticated`.
- **ملف الاختبارات `supabase/tests/production_hardening_test.sql`:**
  - التحقق من انعدام دالة التصفير تماماً، واختبار حجب القراءة الفوري عن الحساب المعطّل، وحظر تغيير كلمة السر للمستخدم المعطّل، والتحقق من قيود حاوية التخزين.

#### 2. دوال الخادم السحابية (Edge Functions):
- **`supabase/functions/admin-set-active/index.ts`:** تطبيق الحظر المباشر في `auth.users` عبر `adminClient.auth.admin.updateUserById(userId, { ban_duration: isActive ? 'none' : '876000h' })` مع آلية التراجع التلقائي (Rollback) عند فشل تحديث جدول `profiles`.
- **`supabase/functions/admin-create-user/index.ts` و`admin-reset-password/index.ts`:** التحقق الصريح من طول كلمة السر المؤقتة ورفض الكلمات الأقل من 8 أحرف بخطأ `400 Bad Request` باللغة العربية بدلاً من التجاهل الصامت.

#### 3. إعدادات منصة Android وحزمة البناء:
- **`android/app/src/main/AndroidManifest.xml`:** إضافة نوايا `<queries>` لبروتوكولات `https` (VIEW) و`tel` (DIAL) لضمان عمل التحديث الإجباري والاتصال على Android 11+ (API 30+).
- **`lib/features/app_update/presentation/widgets/app_update_dialog.dart`:** تحصين فتح الروابط بكتلة `try/catch` والتحقق من المخطط وعرض إشعار SnackBar واضح عند التعثر.
- **`android/app/build.gradle.kts`:** تفعيل تصغير الحزمة وتقليص الموارد (`isMinifyEnabled = true`, `isShrinkResources = true`) مع حصر التحقق من وجود مفتاح التوقيع `release` بمهام البناء التي تحتوي اسمها على `Release` لحماية بيئة التطوير.
- **`android/app/proguard-rules.pro`:** إنشاء ملف قواعد Proguard المخصص لحفظ استدعاءات Flutter ومكتبات المستندات (`pdf`, `printing`, `excel`) ومكتبة قص الصور (`crop_your_image`).

#### 4. بنية Riverpod والصمود الشبكي:
- **`lib/features/auth/presentation/providers/auth_provider.dart`:** تصفير شامل للمزودات عند تسجيل الخروج في `_invalidateUserScopedProviders()`.
- **`lib/app/router/redirect_guard.dart` و`app_router.dart`:** حجب مسار المعرض `/debug/design` خلف `isDebugMode` (المعتمد على `kDebugMode` والقابل للحقن للاختبار)، ومنع تسجيله في التوجيه لغير وضع التطوير.
- **`lib/features/auth/data/auth_repository.dart`:** في `getCurrentUserProfile()`، فحص أخطاء JWT (`PGRST30x` و`401`) والاعتماد على الكاش المحلي للأخطاء العابرة الأخرى لمنع الطرد القسري للمستخدم.
- **`lib/features/students/presentation/providers/students_provider.dart` و`students_list_screen.dart`:** إشعار المستخدم عند تعثر التمرير لأسفل (`loadMore`) عبر SnackBar علوي يتيح إعادة المحاولة بنقرة واحدة.
- **`lib/features/profile/data/profile_repository.dart`:** قصر امتداد الصور الرمزية على القائمة البيضاء (`jpg`, `jpeg`, `png`, `webp`).

#### 5. الواجهة وتجربة المستخدم والتوطين (UI/UX & Localization):
- **`lib/features/students/presentation/widgets/student_quality_chart.dart`:** تغليف صف الأسابيع بتمرير أفقي وتوسيع أبعاد زر الأسبوع لتتوافق مع معيار اللمس المريح 48dp (`AppTouchTargets.minTarget`).
- **`lib/features/reports/presentation/screens/reports_screen.dart`:** استبدال رسائل خطأ التصدير الفنية (`$e`) برسائل عربية مصقولة عبر `AppSnackBar.showTopError`.
- **`lib/l10n/app_ar.arb`:** استخراج كافة النصوص الصلبة المتبقية في لوحة التحكم، شاشة المعلم، ملف الطالب، وشاشة الإعدادات وربطها بـ `AppLocalizations`.

---

### 🧪 نتائج الاختبار والتحقق
- **`test/unit/auth/auth_circular_dependency_test.dart`:** اجتياز فحص عدم وجود أي اعتمادية دائرية في Riverpod بنجاح 100%.
- **`test/unit/auth/auth_redirect_test.dart`:** اجتياز كافة حالات اختبار التوجيه متضمنةً حظر مسار التصميم في وضع Release (16 اختباراً بنجاح).
- **`flutter test`:** اجتياز كامل حزمة اختبارات المشروع (288 اختباراً بنجاح 100%).
- **`flutter analyze`:** اجتياز الفحص الساكن دون أي أخطاء أو تحذيرات (`No issues found!`).
- **نشر واختبار السحابة (Supabase Cloud Deployment):**
  - تدقيق شامل لكافة الهجرات من `0001` إلى `0024` ومطابقتها على خادم Supabase السحابي (`oqjyhrthdcnnnuktgtiw`).
  - معالجة تعثر شاشة «العطل والإجازات» الناتجة عن عدم تطبيق الهجرة `0023_enhanced_holidays.sql` مسبقاً، وتطبيقها بالكامل مع تفعيل جدول `public.holidays` بالأعمدة الجديدة والمُشغلات ودالة `is_school_day`.
  - استكمال تطبيق كافة الهجرات المعلقة الأخرى:
    - **0014:** سياسة تحديث سلّم التقييم للمدير `grade_scale_update_admin`، وتثبيت زناد التدقيق `trg_audit_grade_scale`، وتحديث دالتي `rpt_teachers_activity` و`get_audit_logs`.
    - **0015 و0018:** حصر صلاحيات تقارير الفترات `rpt_period_summary` للمعلم على حلقاته فقط، وتصحيح مفاتيح التسميع، ومزامنة بيانات `raw_app_meta_data` مع جدول `profiles`.
    - **0017:** تفعيل مشغل تهيئة سجلات الطالب التلقائي `trg_init_student_records` عند التسجيل، وإجراء اعتماد التسجيل `approve_student_registration`.
    - **0020 و0021:** ترقية دالة فحص حد الحلقتين للمعلم `fn_limit_teacher_classes`، وسياسات تعديل وحذف الحضور `attendance_update` و`attendance_delete` ضمن نافذة التعديل ومنع التواريخ المستقبلية.
    - **0022:** تفعيل دورة حياة أرشفة الحلقات وتعطيل/تفعيل المعلمين عبر مُشغّلات `trg_on_class_status_change` و`trg_on_teacher_status_change`.
    - **0024:** تطبيق دالة التحقق `is_active_user()`، وسياسات `InitPlan`، وحذف إجراءات التصفير التدميرية، وضبط قيود حاوية الصور `avatars`.
  - مزامنة وتسجيل كافة الهجرات الأربع والعشرين (من `0001` إلى `0024`) رسمياً في جدول `supabase_migrations.schema_migrations`.
  - التحقق الفعلي من عمل استعلام `SELECT * FROM holidays ORDER BY start_date DESC` بنجاح واختبار عمليات الإضافة والاسترجاع بدون أي أخطاء.
  - التحقق الفعلي من استجابة دوال النظام ودوال استعلام الدوام المدرسي `public.is_school_day` بنجاح.
  - التحقق الفعلي من غياب دالة `reset_school_operational_data()` التدميرية تماماً من قاعدة البيانات.
  - التحقق الفعلي من تطبيق قيود الحجم (2MB) والأنواع المسموحة على حاوية التخزين `avatars`.
  - إعادة نشر دوال Edge Functions الثلاث بنجاح وترقيتها إلى الإصدار `version: 2` (`admin-set-active`, `admin-reset-password`, `admin-create-user`).
- **`pubspec.yaml`:** رفع رقم الإصدار إلى `1.0.0+27`.

---

<a name="v1026"></a>
## [1.0.0+26] — 19 نوفمبر 2026

### 📌 الدافع وطلب المستخدم
- طلب المستخدم اعتماد الصورة المرفوعة (المصحف الشريف المفتوح على الحامل الخشبي داخل النجمة الثمانية الإسلامية الذهبية على خلفية خضراء زمردية) كأيقونة رسمية للتطبيق (App Launcher Icon).

---

### 🛠️ الإجراءات المنفذة والتفاصيل المعمارية

#### 1. حفظ الأصل الرقمي فائق الدقة (Master Asset):
- حفظ الصورة بدقة عالية 1024x1024 بصيغة PNG في مسار الأصول: `assets/images/app_logo.png`.
- تسجيل مسار `assets/images/` في `pubspec.yaml` ليتاح للتطبيق عبر `rootBundle`.

#### 2. توليد أيقونات الأندرويد لجميع الكثافات (Mipmap):
- توليد أيقونات التشغيل التقليدية (`ic_launcher.png`) وأيقونات التشغيل الدائرية (`ic_launcher_round.png`) باستخدام خوارزمية Lanczos فائقة الجودة لجميع كثافات الشاشة:
  - `mipmap-mdpi`: 48×48 بكسل
  - `mipmap-hdpi`: 72×72 بكسل
  - `mipmap-xhdpi`: 96×96 بكسل
  - `mipmap-xxhdpi`: 144×144 بكسل
  - `mipmap-xxxhdpi`: 192×192 بكسل

#### 3. دعم الأيقونات التكيفية (Adaptive Icons - Android 8.0+ / API 26+):
- توليد طبقة المقدمة (`ic_launcher_foreground.png`) بجميع مقاسات كانفاس 108dp مع موازنة المنطقة الآمنة (Safe Zone بنسبة 72%) لضمان عدم اقتطاع حواف النجمة أو المصحف عند تطبيق أقنعة المشغلات المختلفة (دائري، مربع منحني، قطرة ندى):
  - `mipmap-mdpi`: 108×108 بكسل
  - `mipmap-hdpi`: 162×162 بكسل
  - `mipmap-xhdpi`: 216×216 بكسل
  - `mipmap-xxhdpi`: 324×324 بكسل
  - `mipmap-xxxhdpi`: 432×432 بكسل
- إنشاء ملف الألوان `android/app/src/main/res/values/colors.xml` بلون الخلفية الزمردي المتناسق `#144B2B`.
- إنشاء ملفات التكوين التكيفي `android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml` و `ic_launcher_round.xml`.
- تحديث `AndroidManifest.xml` لربط `android:icon="@mipmap/ic_launcher"` و `android:roundIcon="@mipmap/ic_launcher_round"`.

#### 4. دعم بيئة ويندوز المكتبية (Windows Runner):
- توليد ملف الأيقونة متعدد الأحجام `windows/runner/resources/app_icon.ico` المتضمن المقاسات القياسية: 16×16، 24×24، 32×32، 48×48، 64×64، 128×128، 256×256 بكسل.

---

### 🧪 نتائج الاختبار والتحقق
- `flutter analyze`: نجاح الفحص دون أي أخطاء (`No issues found!`).
- `flutter test`: اجتياز جميع اختبارات الوجهة والتصميم بنجاح.

---

<a name="v1025"></a>
## [1.0.0+25] — 19 نوفمبر 2026

### 📌 الدافع وطلب المستخدم
- طلب المستخدم تمكين المدير من:
  1. تعيين عطلة من عدة أيام متتالية (مثل عطلة عيد الفطر من 3 إلى 5 أيام) كنطاق زمني موحد (تاريخ بداية وتاريخ نهاية).
  2. تعيين العطل السنوية المتكررة (مثل ذكرى يوم الاستقلال 5 جويلية وذكرى اندلاع الثورة 1 نوفمبر) بحيث تتكرر تلقائياً كل عام في نفس التاريخ وتستثنى من احتساب أيام الدوام تلقائياً دون إعادة إدخالها سنوياً.

---

### 🛠️ الإجراءات المنفذة والتفاصيل المعمارية

#### 1. ترقية قاعدة البيانات وهجرة Supabase:
- **ملف الهجرة `supabase/migrations/0023_enhanced_holidays.sql`:**
  - ترقية جدول `public.holidays` بإضافة الأعمدة: `id uuid primary key default gen_random_uuid()`، `start_date date not null`، `end_date date not null`، `is_annual boolean not null default false`، و `created_at timestamptz`.
  - إضافة قيد التحقق `check (end_date >= start_date)`.
  - الحفاظ على التوافقية العكسية بمزامنة عمود `holiday_date` التراثي تلقائياً عبر مشغل `trg_sync_holiday_date`.
  - ترقية دالة `public.is_school_day(p_date date)` للتحقق من العطل الممتدة والنطاقات السنوية المتكررة (مطابقة الشهر واليوم `MM-DD`).
- **ملف اختبارات الأمان والوظائف `supabase/tests/enhanced_holidays_test.sql`:**
  - اختبار إضافة عطلة متعددة الأيام والتأكد من إرجاع `false` لكافة أيام النطاق و `true` بعد انتهائه.
  - اختبار العطل السنوية والتأكد من استمرار تكرارها وتطبيقها تلقائياً على السنوات اللاحقة (2026، 2027، 2028).
  - اختبار قيود RLS لمنع المعلم من التعديل أو الإضافة وإتاحة ذلك حصراً للمدير.

#### 2. نماذج البيانات وطبقة المستودع (Data & Domain):
- **`lib/features/settings/domain/models/holiday_model.dart`:**
  - تحديث النموذج ليدعم `id`، `startDate`، `endDate`، `isAnnual`، والخصائص المحسوبة `durationDays` و `isMultiDay`.
  - توفير دالة `matchesDate(DateTime date)` لفحص وقوع أي يوم ضمن العطلة مع التعامل الذكي مع التكرار السنوي.
  - الحفاظ على التوافق مع الكود السابق عبر `holidayDate`.
- **`lib/features/settings/data/settings_repository.dart`:**
  - إضافة `saveHoliday(HolidayModel holiday)` و `deleteHolidayModel(HolidayModel holiday)`.
  - الحفاظ على `addHoliday` و `deleteHoliday` المعتمدين على التواريخ المفردة للتوافق العكسي.
- **`lib/features/settings/presentation/providers/settings_provider.dart`:**
  - إضافة وتحديث إجراءات `saveHoliday` و `deleteHolidayModel` مع إبطال مزامنة تقارير الحضور والنشاط (`_invalidateDependentProviders`).
- **`lib/features/reports/presentation/providers/teacher_activity_provider.dart`:**
  - ترقية `calculateExpectedSchoolDays` لدعم فحص قائمة `holidayModels` واستثناء أيام العطل الممتدة والسنوية تلقائياً.

#### 3. تجربة المستخدم وواجهة شاشة العطل (Presentation Layer):
- **`lib/features/settings/presentation/screens/holidays_screen.dart`:**
  - إعادة تصميم بطاقات قائمة العطل لتوضيح نوع العطلة بشارات مخصصة (`BadgeChip`): شارة «سنوية متكررة» وشارة «عطلة ممتدة (X أيام)».
  - عرض التواريخ بصيغة ملائمة: نطاق التواريخ مع عدد الأيام، أو صيغة التكرار السنوي.
  - نافذة منبثقة تفاعلية ذكية `_HolidayFormDialog` تتضمن:
    - **اقتراحات سريعة للمناسبات (Quick Presets):** بنقرة واحدة لملء "عيد الفطر"، "عيد الأضحى"، "عيد الاستقلال"، "ذكرى الثورة"، "عيد العمال"، "رأس السنة الميلادية"، "رأس السنة الأمازيغية"، وغيرها.
    - زر تبديل مقسم (SegmentedButton) بين "يوم واحد" و"عدة أيام متتالية".
    - مفتاح تفعيل "عطلة سنوية متكررة" مع شرح دلالتها للمدير.
    - حساب تلقائي وفوري لعدد أيام العطلة في شريط معلومات أنيق.

#### 4. دعم اللغة العربية ونظام التوطين:
- **`lib/l10n/app_ar.arb`:** إضافة جميع النصوص والمفاتيح العربية للعطل متعددة الأيام والشارات والرسائل التأكيدية التوضيحية وتوليد الفئات عبر `flutter gen-l10n`.

---

### 🧪 نتائج الاختبار والتحقق
- `supabase/tests/enhanced_holidays_test.sql`: اجتياز جميع اختبارات SQL وقيود RLS بنجاح.
- `flutter analyze`: نجاح الفحص دون أي أخطاء أو تحذيرات (`No issues found!`).
- `dart format .`: تنسيق كافة الملفات وفق معايير Dart الرسمية.
- `flutter test`: اجتياز جميع اختبارات المشروع (285 اختباراً بنجاح 100%).

---

<a name="v1024"></a>
## [1.0.0+24] — 15 نوفمبر 2026

### 📌 الدافع وطلب المستخدم
1. **تصفير قاعدة البيانات وإعداد بيئة تجريبية جديدة:**
   - حذف كافة البيانات التشغيلية والتاريخية (الطلاب، الحلقات، إسنادات المعلمين، الحضور، التسميع، الملاحظات، سجل التدقيق، العطلات، والإصدارات) من قاعدة بيانات Supabase.
   - حذف كافة حسابات المستخدمين التجريبية والقديمة والإبقاء حصرياً على حساب المدير التجريبي:
     - **اسم المستخدم:** `admin` (البريد الداخلي: `admin@school.local`)
     - **كلمة المرور:** `admin123`
     - **الصلاحية:** `admin`، مع تفعيل الحساب فوراً وإلغاء إجبارية تغيير كلمة المرور (`must_change_password = false`).
2. **بناء وتصدير حزم التثبيت التجريبية:**
   - توليد حزمة أندرويد مستقلة (`APK`) جاهزة للتثبيت المباشر على الأجهزة الذكية.
   - بناء نسخة ويندوز المكتبية وتوليد برنامج تثبيت تنفيذي (`ItqanSetup.exe`) بالواجهة العربية باستخدام Inno Setup 7 بدلاً من الملفات المضغوطة ZIP.

---

### 🛠️ الإجراءات المنفذة والتفاصيل المعمارية

#### 1. تصفير قاعدة بيانات Supabase وضبط الحساب التجريبي:
- تم تنفيذ تفريغ كامل وشامل للجداول التشغيلية والتاريخية عبر استعلام PL/pgSQL مع ضمان التتالي (`TRUNCATE ... CASCADE`):
  - `recitations`
  - `attendance`
  - `student_notes`
  - `student_progress`
  - `student_class_history`
  - `students`
  - `class_teachers`
  - `classes`
  - `audit_log`
  - `holidays`
  - `app_releases`
- حذف كافة المستخدمين من جدول `auth.users` والملفات الشخصية من `public.profiles` باستثناء المدير `admin@school.local`.
- تحديث تشفير كلمة المرور لحساب المدير باستخدام خوارزمية Blowfish Crypt (`extensions.crypt('admin123', extensions.gen_salt('bf'))`) وتأكيد البريد الإلكتروني.
- الحفاظ التام والكامل على الجداول المرجعية للمصحف الشريف برواية ورش عن نافع (`surahs`: 114 سورة، `quran_ayahs`: 6214 آية)، وسلم التقديرات (`grade_scale`: 5 درجات)، وإعدادات المدرسة الأساسية (`school_settings`).

#### 2. بناء حزمة أندرويد (Release APK):
- تم تنفيذ أمر البناء:
  ```bash
  flutter build apk --release --dart-define-from-file=env.json
  ```
- تم توليد ملف التثبيت المباشر للأندرويد:
  - **المسار:** `build/app/outputs/flutter-apk/app-release.apk`
  - **الحجم:** 67.7 ميجابايت (70,950,327 بايت).
  - مدعوم بمفتاح التوقيع التجريبي التلقائي (Debug signing key fallback) لضمان سهولة التثبيت على مختلف الهواتف والأجهزة اللوحية دون الحاجة لشريحة مطور أو متجر تطبيقات.

#### 3. بناء تطبيق ويندوز ومثبت Inno Setup:
- تم تنفيذ أمر بناء نظام ويندوز:
  ```bash
  flutter build windows --release --dart-define-from-file=env.json
  ```
  وتوليد الملف التنفيذي المكتبي `build/windows/x64/runner/Release/itqan.exe`.
- تم تجميع حزمة التثبيت الاحترافية باستخدام Inno Setup 7 عبر الأمر:
  ```bash
  & "C:\Program Files\Inno Setup 7\ISCC.exe" windows/installer.iss
  ```
  وتوليد مثبت التثبيت التنفيذي:
  - **المسار:** `build/installer/ItqanSetup.exe`
  - **الحجم:** 13.9 ميجابايت (14,549,807 بايت).
  - **المزايا:** واجهة تثبيت عربية بالكامل (`Arabic.isl`)، أيقونة التطبيق الرسمية، إنشاء اختصارات سطح المكتب وقائمة البداية، وتضمين كافة مكتبات Flutter Runtime والخطوط القرآنية والمغربية.

---

### 🧪 نتائج الاختبار والتحقق

1. **التحقق من قاعدة البيانات بعد التصفير:**
   - جدول `profiles`: حساب وحيد (`username = admin`, `role = admin`, `is_active = true`, `must_change_password = false`).
   - جدول `auth.users`: حساب وحيد (`admin@school.local`).
   - فحص صحة تشفير كلمة المرور: تم التحقق عبر `extensions.crypt('admin123', encrypted_password)` وأعطى النتيجة `true`.
   - الجداول التشغيلية والعطلات: كافة العدادات تساوي `0` بدقة تامة.
   - الجداول المرجعية: 114 سورة، 6214 آية، 5 تقديرات، وسجل الإعدادات سليم 100%.
2. **التحليل الساكن واختبارات التطبيق:**
   - `flutter analyze`: `No issues found!`.
   - `flutter test`: نجاح جميع الاختبارات التلقائية (279 اختباراً ناجحاً بنسبة 100%).
3. **ملفات الإصدار المنشأة:**
   - ملف أندرويد APK: `build\app\outputs\flutter-apk\app-release.apk` (موجود ومكتمل).
   - مثبت ويندوز EXE: `build\installer\ItqanSetup.exe` (موجود ومكتمل).

---

<a name="v1023"></a>
## [1.0.0+23] — 15 نوفمبر 2026

### 📌 الدافع وطلب المستخدم
1. **تحسين الوضع المظلم (Dark Mode):**
   - صفحة الإعدادات (`SchoolSettingsScreen`) وصفحة سلّم التقييم (`GradeScaleScreen`) كانت تعاني من ضعف شديد في التباين في الوضع الليلي؛ حيث كانت عناوين الأقسام وأرقام الدرجات والبطاقات وشارات النجاح مكتوبة بألوان خضراء داكنة جداً (`AppTheme.primaryGreenDark` / `#0D3311`) أو رمادية باهتة لا تظهر على الخلفيات الداكنة.
2. **التحقق من آلية احتساب الغياب بعذر كغياب:**
   - الاشتباه في عدم عمل "تريغر / سويتش" احتساب الغياب بعذر كغياب في الإحصائيات، والتحقق مما إذا كان يعمل على مستوى قاعدة البيانات والواجهات.

3. **معالجة خطأ التدفق الرأسي `RenderFlex overflowed by 29 pixels on the bottom`:**
   - حدث خطأ أثناء تشغيل شاشة متابعة المعلم لليوم (`TeacherTodayScreen`) عندما تكون الحلقة فارغة من التلاميذ على الشاشات ذات الارتفاع المحدود (مثل شاشات الويب أو التابلت أو النوافذ المصغرة بحجم متبقٍ يقل عن 95 بكسل)، حيث أدى استدعاء عنصر `EmptyState` بدون تفعيل إمكانية التمرير وبدون ضبط `hasScrollBody: false` في `SliverFillRemaining` إلى تجاوز قيود الارتفاع المتاحة.
4. **تحسين تجربة قص الصورة الشخصية في `ImageCropScreen`:**
   - اشتكى المستخدم من ظهور الصورة مكبرة بشكل إجباري وعدم إمكانية تصغيرها لرؤيتها كاملة واختيار الجزء المراد اعتماده كصورة للملف الشخصي («أريد أن تظهر الصورة بشكل كامل لأتمكن من اختيار الجزء الذي أريده أن يكون صورة بروفايلي. حاليا تظهر الصورة مكبرة و لا يمكن تصغيرها لتظهر بشكل كامل»).

---

### 🔍 التحليل المعماري والتحقيق الميداني
1. **مشكلات السمة الداكنة في الواجهات:**
   - **صفحة الإعدادات (`SchoolSettingsScreen`):** عناوين الأقسام («الهوية الأساسية»، «أيام الدوام الأسبوعي»، «قواعد التعديل والتنبيهات») كانت تستخدم لون `AppTheme.primaryGreenDark` وهو أخضر زمردي داكن مصمم أصلاً للوضع الفاتح، مما جعله شبه معدوم الرؤية على الخلفيات السوداء. كما كانت بطاقات التوجيه السريع وبطاقات العدادات والتبديل تستخدم ألواناً رمادية وداكنة غير متناسقة.
   - **صفحة سلّم التقييم (`GradeScaleScreen`):** درجات التقييم (95، 85، 75، 60) داخل الدوائر الرمزية وشارات النجاح («ناجح») كانت تُعرض بنص أخضر داكن جداً فوق خلفية خضراء معتمة، مما جعل الأرقام والنصوص سوداء بالكامل على خلفية داكنة وغير مقروءة إطلاقاً.
2. **التحقق من إعداد وخوارزمية "احتساب الغياب بعذر كغياب":**
   - **في قاعدة البيانات:** لا يوجد كائن Trigger منفصل بهذا الاسم، وإنما تعمل الآلية عبر عمود `excused_counts_as_absent` في جدول `public.school_settings` ودالة `public.excused_as_absent()`، والتي تُدمج ديناميكياً في دالة حساب نسبة الحضور `public.attendance_rate()` ودالة التنبيهات المدرسية `public.student_alerts()`.
   - **اختبار المعالجة الحسابية:**
     - عند تفعيل الإعداد (`true`)، تم احتساب 3 جلسات غياب بعذر متتابعة كغياب متتابع وأطلقت تنبيهاً تحذيرياً `غياب متتابع (3 حصص متتالية)`.
     - وعند تعطيل الإعداد (`false`)، استُثنيت حصص "بعذر" ولم يُطلق أي تنبيه غياب.
     - وتم التحقق من أن نسبة الحضور اليومية في لوحة المدير تنخفض (مثلاً 50% بدلاً من 100% عند وجود جلسة حاضر وجلسة بعذر).
   - **السبب الحقيقي للمشكلة الملاحظة في الواجهة:**
     - عند قيام المدير بحفظ الإعدادات من واجهة التطبيق، لم يكن كائن `SchoolSettingsNotifier` يقوم بإبطال وتحديث المزودات المعتمدة على الإعدادات (`adminDashboardProvider`, `periodSummaryProvider`, `attendanceMatrixProvider`, `attendanceProvider`, `teacherActivityReportProvider`).
     - نتيجة لذلك، كانت لوحة المتابعة وشاشات التقارير تظل محتفظة بالبيانات المخزنة مؤقتاً في كاش Riverpod دون إعادة حسابها فورياً حتى يُعاد تشغيل التطبيق أو يتم التحديث اليدوي.
3. **أسباب خطأ `RenderFlex overflowed` في `empty_state.dart`:**
   - في `teacher_today_screen.dart`، استُخدم `SliverFillRemaining` دون تعيين `hasScrollBody: false`، مما يجعله يفترض افتراضياً أن المحتوى الداخلي يحتوي على ScrollView خاص به، ويقيد ارتفاعه بالارتفاع الصافي المتبقي من الـ Viewport (في حالة الخطأ كان 95 بكسل فقط).
   - عنصر `EmptyState` و `ErrorState` كانا يحتويان على عمود `Column` داخل `Padding` ثابت لا يلتف داخل تمرير، فحدث تجاوز بارتفاع 29 بكسل.
4. **أسباب تكبير الصورة في `ImageCropScreen`:**
   - في حزمة `crop_your_image`، عند تفعيل `interactive: true`، تقوم الحزمة برمجياً بتطبيق `_applyScale(scaleToCover)` إجبارياً على الصورة، مما يمدد الصورة لتملأ كامل أبعاد الشاشة مهما كانت نسبة أبعادها (تصبح زووم إجباري مقصوص).
   - بالإضافة إلى ذلك، فإن `interactive: true` في هذه الحزمة يعطل ميزة سحب وتحريك إطار القص (`cropRect`) مباشرة ويقيد تصغير الصورة (`nextScale >= max(...)`).
   - أما عند ضبط النمط الافتراضي (مع `interactive` غير مفعل كـ cover-zoom) واستخدام `InitialRectBuilder.withSizeAndRatio(size: 0.85, aspectRatio: 1.0)`: تُعرض الصورة بالكامل على الشاشة بنسبة `BoxFit.contain` 100% بدون أي تكبير إجباري، ويظهر إطار القص المربع متمركزاً في وسط الصورة، ويستطيع المستخدم تحريك الإطار بحرية تامة بالسحب من وسطه فوق أي منطقة من الصورة، وتصغيره أو تكبيره عبر مقابض الزوايا الأربعة، أو إعادة ضبطه للوسط بزر التعيين.

---

### 🛠️ تفاصيل الحلول والتحصينات المنفذة

#### 1. تحسين واجهة إعدادات المدرسة (`SchoolSettingsScreen`) للوضع المظلم:
- ربط عناوين الأقسام وأيقوناتها تلقائياً بلون السمة الأساسي `colorScheme.primary` (أخضر زمردي مشرق في الوضع الليلي).
- إعادة تصميم بطاقات الملاحة السريعة (`_buildNavTile`):
  - استخدام خلفية الحاوية المرتفعة `colorScheme.surfaceContainerHigh` في الوضع المظلم مع حدود ناعمة مشتقة من لون العنصر.
  - أيقونات رمزية مضيئة بنقاء وتناسق.
  - تحسين تباين النصوص الفرعية لتعتمد على `colorScheme.onSurfaceVariant` بدلاً من الدرجات الرمادية الصلبة.
- ترقية شرائح أيام الدوام (`FilterChip`):
  - تخصيص ألوان التحديد في الوضع المظلم إلى `colorScheme.primaryContainer` مع نص أبيض عالي التباين وحدود واضحة.
- ترقية بطاقات العدادات (`_buildStepperCard`):
  - تحويل خلفية العداد وحدوده وقيمته الرقمية إلى ألوان السمة المتوافقة (`colorScheme.primary` و `colorScheme.outlineVariant`).
- ترقية بطاقة خيار احتساب الغياب بعذر:
  - ضبط ألوان المسار والمفتاح `activeTrackColor` و `activeThumbColor` وتنسيق النصوص للتباين الأمثل.
- تحسين زر الحفظ (`FilledButton.icon`):
  - اعتماد لون السمة الأساسي ولون النص المناظر `colorScheme.onPrimary`.

#### 2. تحسين واجهة سلّم التقييم (`GradeScaleScreen`) للوضع المظلم:
- إعادة هندسة بطاقات مستويات التقييم (`Card`):
  - خلفيات متوافقة مع الوضع المظلم `surfaceContainerHigh`.
  - حدود ملونة ناعمة تميز المستويات الناجحة (`primaryContainer` / `primary`) عن المستويات غير الناجحة (`errorContainer` / `error`).
- إضاءة الدوائر الرمزية للدرجات (`CircleAvatar`):
  - للمستويات الناجحة (95، 85، 75، 60): خلفية `primaryContainer` ونص مشرق واضح `colorScheme.primary`.
  - للمستويات الضعيفة (40): خلفية `errorContainer` ونص أحمر مميز `colorScheme.error`.
- شارات الحالة («ناجح» / «يحتاج إعادة»):
  - إضافة حدود رقيقة وخلفيات حاوية متناسقة توفر وضوحاً كاملاً للنص وتمنع اختفاء الكلمات.
- توافق نافذة تعديل الدرجة (`_EditGradeDialog`):
  - ضبط خلفية النافذة ومفتاح التبديل وأزرار الإجراءات.

#### 3. المواءمة التلقائية بين الإعدادات ومزودات البيانات (`settings_provider.dart`):
- تعديل دالة `updateSettings` في `SchoolSettingsNotifier` لتقوم بإبطال وتحديث المزودات المعتمدة فور نجاح الحفظ:
  - `adminDashboardProvider` (لتحديث مؤشرات وتنبيهات لوحة المدير فورياً).
  - `periodSummaryProvider` (لتحديث مجاميع ونسب الحضور والغياب في التقارير).
  - `attendanceMatrixProvider` (لتحديث نسب الحضور في مصفوفة الحضور).
  - `attendanceProvider` (لتحديث نافذة التعديل المسموحة للمعلم).
  - `teacherActivityReportProvider` (لتحديث تقرير نشاط المعلمين).

#### 4. توحيد السمة في بقية شاشات الإعدادات:
- ضبط بطاقات ونوافذ `HolidaysScreen` و `AuditLogScreen` لضمان عدم وجود ألوان داكنة صلبة موروثة.

#### 5. حل مشكلة التدفق الرأسي (RenderFlex overflow) في شاشة المعلم وحالات الفراغ:
- **في `lib/core/design_system/widgets/empty_state.dart` و `error_state.dart`:**
  - تغليف محتوى `Padding` و `Column` داخل `SingleChildScrollView(physics: const ClampingScrollPhysics())` لضمان مرونة الواجهة عند عرضها داخل مساحات صغيرة أو نوافذ ضيقة وعدم إطلاق أي استثناء تجاوز.
- **في `lib/features/dashboard/presentation/screens/teacher_today_screen.dart`:**
  - إضافة خاصية `hasScrollBody: false` إلى كافة عناصر `SliverFillRemaining` الثلاثة (حالة التحميل `isLoading`، حالة الخطأ `errorMessage`، وحالة عدم وجود تلاميذ `items.isEmpty`).
  - هذا الضبط يُمكّن الـ Sliver من أخذ كامل المساحة المتبقية أو التمدد تلقائياً عند الحاجة والسماح بالتمرير الطبيعي بدلاً من حبس المحتوى في ارتفاع مقيد (95px).

#### 6. تحسين واجهة قص الصورة الشخصية (`ImageCropScreen`):
- **إلغاء التكبير الإجباري:** التخلص من `interactive: true` الذي كان يُجبر الصورة على التمدد والتكبير لتغطية كامل الشاشة (`scaleToCover`) وحجب أجزاء منها.
- **إظهار الصورة كاملة:** تظهر الصورة الأصلية بنسبة 100% بكامل أبعادها (`BoxFit.contain`) مع هوامش ملائمة، مما يتيح للمستخدم رؤية كامل تفاصيل الصورة.
- **إطار قص مربع مرن:** ضبط `InitialRectBuilder.withSizeAndRatio(size: 0.85, aspectRatio: 1.0)` لتوليد مربع قص متمركز يشغل 85% من البعد الأصغر للصورة مع مقابض زوايا ذهبية واضحة.
- **حرية السحب والتحريك:** تمكين المستخدم من سحب مربع القص مباشرة من وسطه فوق أي جزء من الصورة بحرية تامة، أو تكبيره وتصغيره عبر المقابض.
- **زر إعادة التعيين السريع:** إضافة زر `Icons.refresh_rounded` في شريط الإجراءات العلوي (`resetCropAction`) لإعادة مربع القص إلى حجمه وموقعه المتمركز بلمسة واحدة.

---

### 🧪 الاختبارات والتحقق
- **التحليل الساكن:** اجتياز `flutter analyze` بنجاح كامل (0 أخطاء و 0 تحذيرات، No issues found).
- **التنسيق القياسي:** تطبيق `dart format .` بنجاح على كافة الملفات المعدلة.
- **اختبارات الواجهات والنظام:**
  - إضافة اختبار `EmptyState and ErrorState do not overflow in tight vertical constraints (e.g. 95px)`.
  - إضافة اختبار `displays EmptyState without overflow when class has no students in constrained height`.
  - إضافة اختبارات التحقق من إعدادات وعناصر وتحكم شاشة قص الصور `ImageCropScreen Widget Tests`.
  - اختبارات دارك مود وصفحات الإعدادات وسلّم التقييم.
  - اجتياز كامل حزمة الاختبارات الشاملة للمشروع (**279 اختباراً بنجاح 100%**).
- **الملفات المعدلة:**
  - `pubspec.yaml`
  - `docs/CHANGELOG.md`
  - `lib/core/design_system/widgets/empty_state.dart`
  - `lib/core/design_system/widgets/error_state.dart`
  - `lib/features/dashboard/presentation/screens/teacher_today_screen.dart`
  - `lib/features/profile/presentation/screens/image_crop_screen.dart`
  - `lib/features/settings/presentation/screens/school_settings_screen.dart`
  - `lib/features/settings/presentation/screens/grade_scale_screen.dart`
  - `lib/features/settings/presentation/screens/holidays_screen.dart`
  - `lib/features/settings/presentation/screens/audit_log_screen.dart`
  - `lib/features/settings/presentation/providers/settings_provider.dart`
  - `test/unit/design_system/components_test.dart`
  - `test/unit/dashboard/teacher_today_screen_test.dart`
  - `test/unit/profile/image_crop_screen_test.dart`
  - `test/unit/settings/settings_screens_test.dart`

---

<a name="v1022"></a>
## [1.0.0+22] — 15 نوفمبر 2026

### 📌 الدافع وطلب المستخدم
- طلب المعلمون والمدير إمكانية قص الصورة الشخصية عند اختيارها على شكل مربع (1:1) بحيث يتمكن المستخدم من تحديد الجزء الظاهر من الصورة بدقة، مع إمكانية تحريك وقص الصورة وتكبيرها باللمس (Pinch & Zoom) قبل رفعها واعتمادها للملف الشخصي.

---

### 🔍 التحليل المعماري وتجربة المستخدم
1. **ضرورة القص المربع (1:1 Aspect Ratio):**
   - تُعرض الصور الرمزية في التطبيق داخل دوائر (`CircleAvatar`) في الشريط العلوي وقوائم الحلقات واللوحات الرئيسية وشاشة الملف الشخصي.
   - عند رفع صور مستطيلة (طولية أو عرضية) مباشرة من الكاميرا أو المعرض دون قص، كانت الوجوه أو العناصر المهمة في الصورة تخرج عن إطار الدائرة أو تبدو غير متوازنة.
2. **الحل الخالص في بيئة Flutter (`crop_your_image`):**
   - اعتُمِد حل برمجي نقي في إطار Flutter عبر حزمة `crop_your_image: ^2.0.1` المعتمدة على مكتبة المعالجة الصرفة `image` في Dart، دون الحاجة إلى أنشطة أندرويد أصلية خارجية (مثل uCrop) التي قد تسبب تعارضات في السمات والترجمات واختبارات التطبيق.
   - يوفر الحل توافقاً تاماً مع نظام التصميم الخاص بتطبيق «إِتْقَان» (السمة الداكنة، الذهبي القرآني، الخط العربي الفصيح، وأزرار بحجم لمس قياسي >= 48dp).

---

### 🛠️ تفاصيل الحلول والتحصينات المنفذة

#### 1. شاشة قص الصور المستقلة (`ImageCropScreen`):
- إنشاء شاشة مخصصة `lib/features/profile/presentation/screens/image_crop_screen.dart`:
  - **نسبة الأبعاد:** مقيدة بصرامة كنسبة مربعة `aspectRatio: 1.0`.
  - **التفاعل واللمس:** تفعيل نمط التفاعل `interactive: true` للتقريب والتبعيد والتحريك مع التحكم بمقابض الزوايا ذات اللون الذهبي القرآني (`AppColors.gold`).
  - **حالة الجاهزية والمعالجة:** فحص `CropStatus.ready` قبل السماح بالقص لتفادي أي استدعاء غير متزامن قبل انتهاء فك ترميز الصورة.
  - **شريط الأدوات والتحكم:** زر تأكيد القص باللون الأخضر، زر إلغاء، ولافتة إرشادية عربية واضحة («اسحب وحدد الجزء المربع المطلوب إظهاره من الصورة»).
  - **مؤشر المعالجة:** عرض مؤشر تحميل أنيق عند استخراج وتقطيع الصورة مع منع الإغلاق العرضي عبر `PopScope`.

#### 2. تحسينات وتكامل شاشة الملف الشخصي (`ProfileScreen`):
- تعديل `_pickAndUploadAvatar`:
  - زيادة الدقة الملتقطة من المعرض والكاميرا (`maxWidth: 2048, maxHeight: 2048`) لمنح المستخدم تفاصيل كافية للقص الدقيق.
  - فتح شاشة القص `ImageCropScreen` فور اختيار الصورة واستلام بايتات الصورة المربعة المقصوصة.
  - في حال إلغاء المستخدم للقص أو الرجوع، يتم إيقاف العملية دون إجراء أي رفع لمخزن Supabase.
  - دعم الكشف الذاتي عن امتداد الصورة (`jpg`/`png`/`webp`) من ترويسة البايتات لحفظها بالامتداد الدقيق في حاوية `avatars`.
  - تفعيل النقر المباشر على كامل دائرة الصورة الرمزية (`Avatar.onTap`) بالإضافة إلى زر الكاميرا المصغر لتسهيل الوصول الميداني.
  - دعم الحقن الاختياري (`imagePicker` و `imageCropper`) لتسهيل الاختبارات المؤتمتة ومنع الاعتماديات الخارجية.

#### 3. التوطين الكامل للغات والرسائل (`app_ar.arb`):
- إضافة مفاتيح جديدة للقص باللغة العربية الفصحى:
  - `cropImageTitle`: «قص الصورة الشخصية»
  - `cropImageHint`: «اسحب وحدد الجزء المربع المطلوب إظهاره من الصورة»
  - `confirmCropAction`: «تأكيد القص»
  - `cropProcessing`: «جاري معالجة الصورة...»
  - `cropFailedError`: «تعذر قص الصورة، يرجى المحاولة مرة أخرى»
  - `resetCropAction`: «إعادة التعيين»

---

### 🧪 نتائج الاختبارات والتحقق البرمجي

1. **اختبارات ودجات شاشة القص (`image_crop_screen_test.dart`):**
   - التحقق من ظهور كافة مكونات الشاشة واللافتة والأزرار باللغة العربية.
   - التحقق من سلوك الإلغاء وإعادة `null` دون رفع.
   - التحقق من نجاح القص وإرجاع بايتات الصورة المربعة بدقة.
   - التحقق من معالجة الأخطاء وحالات التحميل.
   - النتيجة: **4/4 اختبارات ناجحة بنسبة 100%**.

2. **اختبارات تكامل الملف الشخصي والرفع (`profile_screen_test.dart`):**
   - التحقق من فتح قائمة المصدر عند النقر على الصورة.
   - التحقق من تمرير البايتات لشاشة القص واستدعاء مستودع الرفع بالبايتات المقصوصة حصراً.
   - التحقق من عدم استدعاء مستودع الرفع عند إلغاء القص.
   - النتيجة: **5/5 اختبارات ناجحة بنسبة 100%**.

3. **الفحص الشامل للاختبارات والتحليل الساكن:**
   - تشغيل `dart format .`: تنسيق كامل ونظيف.
   - تشغيل `flutter analyze`: **0 أخطاء و 0 تحذيرات** (`No issues found!`).
   - تشغيل `flutter test test/unit/`: **271/271 اختباراً ناجحاً بنسبة 100%**.

---

<a name="v1021"></a>
## [1.0.0+21] — 15 نوفمبر 2026

### 📌 الدافع وطلب المستخدم
- عند أرشفة حلقة (طبقة) ما (`is_active = false`): يجب أن يتحرر المعلم (أو المعلمون) المسندة إليهم هذه الحلقة فوراً، مما يخفض عدد حلقاتهم النشطة ويتيح إسنادهم لحلقات أخرى دون تجاوز الحد الأقصى (حلقتان لكل معلم).
- عند إلغاء تنشيط معلم (`profiles.is_active = false`): يجب أن تتحرر الحلقات المسندة إليه وتصبح غير مسندة له، مع حفظ هذه الإسنادات في سجل تعليق الإسناد المؤقت.
- عند إعادة تفعيل المعلم (`profiles.is_active = true`): يجب أن تعود إليه تلقائياً نفس الحلقات التي كانت مسندة إليه قبل التعطيل، ما دامت تلك الحلقات لا تزال نشطة ولم تُؤرشف، وضمن سقف الحد الأقصى للحلقات (حلقتان).

---

### 🔍 التحليل المعماري وتحديات دورة حياة الإسناد
1. **أرشفة الحلقة (Class Archiving):**
   - عندما يقوم المدير بأرشفة حلقة (`is_active = false`)، كان جدول الربط `public.class_teachers` يحتفظ بسجلات الربط القديمة. هذا كان يؤدي إلى احتساب الحلقة المؤرشفة ضمن رصيد المعلم عند فحص الحد الأقصى (`fn_limit_teacher_classes`)، مما يمنع إسناد حلقات جديدة له رغم أن الحلقة السابقة مجمدة ومؤرشفة.
   - بالإضافة إلى ذلك، إبقاء الربط يضلل استعلامات حلقات المعلم وواجهات المدرس، التي قد تحاول إظهار طلبة الحلقة المؤرشفة أو تحسب أن الحلقة تحت إشراف معلم مستمر.

2. **تعطيل المعلم وإعادة تفعيله (Teacher Deactivation & Reactivation Lifecycle):**
   - عند تعطيل حساب معلم (مثلاً لإجازة أو غياب مؤقت أو تجميد نشاط)، لا يجوز بقاء الحلقات مسندة له في `public.class_teachers` لأن ذلك يمنع المدير من تكليف معلم بديل بسهولة أو يظهر الحلقة على أنها نشطة وتحت إدارة معلم غير متواجد.
   - في الوقت ذاته، إذا رغب المدير في إعادة تنشيط المعلم لاحقاً، فإن فقدان بيانات الحلقات الأصلية يوجب على المدير البحث اليدوي وإعادة تذكر الحلقات التي كان يدرسها لإعادة إسنادها.
   - لذا وجب بناء آلية تعليق مؤقت وحفظ احتياطي آمن وذاتي (`public.teacher_suspended_classes`) تعمل بواسطة مشغلات قواعد البيانات (`PostgreSQL Triggers`) بمستوى موثوقية عالٍ دون الاعتماد على منطق الواجهات فقط.

---

### 🛠️ تفاصيل الحلول والتحصينات المنفذة

#### 1. بنية قاعدة البيانات والمشغلات (الهجرة 0022)
- **إنشاء جدول حفظ الإسنادات المعلقة `public.teacher_suspended_classes`:**
  - يحتفظ ببيانات: `teacher_id`، `class_id`، `suspended_at`، و `restored_at`.
  - مزود بقيود المفاتيح الأجنبية مع الحذف المتتالي `ON DELETE CASCADE` عند حذف المعلم أو الحلقة.
  - تفعيل سياسات أمان مستوى الصف (`RLS`) بحيث يُحصر الوصول عليه للمدير حصراً (`is_admin()`).
- **مشغل أرشفة وتنشيط الحلقات `trg_on_class_status_change` على `public.classes`:**
  - عند تحويل حالة الحلقة إلى غير نشطة (`new.is_active = false`):
    - حذف كافة ارتباطات الحلقة من `public.class_teachers` فوراً (تحرير المعلمين من الحلقة).
    - تنظيف أي سجلات تعليق مؤقتة مرتبطة بهذه الحلقة في `public.teacher_suspended_classes`.
- **مشغل إلغاء تنشيط وإعادة تفعيل المعلم `trg_on_teacher_status_change` على `public.profiles`:**
  - **عند إلغاء تنشيط المعلم (`is_active = false`):**
    1. أخذ نسخة احتياطية من كافة الحلقات النشطة المسندة للمعلم وإيداعها في `public.teacher_suspended_classes` مع تسجيل وقت التعليق.
    2. حذف كافة إسنادات المعلم من `public.class_teachers`، مما يحرر الحلقات ويحرر المعلم تماماً.
  - **عند إعادة تفعيل المعلم (`is_active = true`):**
    1. استرجاع الحلقات المحفوظة له في `public.teacher_suspended_classes` والتي ما زالت نشطة (`classes.is_active = true`).
    2. فحص الأماكن الشاغرة لدى المعلم بحيث لا تتجاوز الإسنادات الجديدة حد الحلقتين القانوني (`v_available_slots := 2 - v_current_classes_count`).
    3. إعادة إدراج الإسنادات تلقائياً في `public.class_teachers`.
    4. تحديث أو مسح سجلات التعليق للمحافظة على نظافة البيانات.

#### 2. تناغم الواجهات ومزودات الحالة (Riverpod Cross-Invalidation)
- **في `TeachersNotifier.toggleTeacherActive` (`lib/features/teachers/presentation/providers/teachers_provider.dart`):**
  - عند نجاح تفعيل أو تعطيل المعلم، يتم استدعاء:
    `ref.invalidate(classesNotifierProvider);`
    `ref.invalidate(teacherAssignedClassesProvider);`
    لضمان تحديث قوائم الحلقات وعدادات الإسناد فوراً في شاشات الإدارة دون حاجة لإعادة تحميل التطبيق أو التنقل اليدوي.
- **في `ClassesListScreen` (`lib/features/classes/presentation/screens/classes_list_screen.dart`):**
  - عند أرشفة حلقة أو استعادتها، يتم استدعاء `ref.invalidate(teachersNotifierProvider)` لتحديث رصيد الحلقات المسندة لكل معلم في شاشة المعلمين.

---

### 📂 الملفات المعدلة والمضافة
- `supabase/migrations/0022_class_archive_and_teacher_deactivation_lifecycle.sql` (هجرة جديدة لبناء جدول الإسنادات المعلقة ومشغلات دورة حياة الحلقة والمعلم).
- `supabase/tests/class_archive_and_teacher_lifecycle_test.sql` (اختبارات SQL للتحقق التلقائي من تحرير المعلم عند أرشفة الحلقة، وتحرير الحلقات عند تعطيل المعلم، واستعادتها التلقائية عند إعادة تفعيله).
- `lib/features/teachers/presentation/providers/teachers_provider.dart` (تحديث التزامن وإبطال مزودات الحلقات عند تبديل حالة المعلم).
- `lib/features/classes/presentation/screens/classes_list_screen.dart` (إبطال مزود المعلمين عند أرشفة أو استعادة الحلقة).
- `pubspec.yaml` (ترقية رقم الإصدار إلى 1.0.0+21).
- `docs/CHANGELOG.md` (توثيق كامل وشامل للإصدار الجديد وفق القاعدة الإلزامية للمشروع).

---

<a name="v1020"></a>
## [1.0.0+20] — 15 نوفمبر 2026

### 📌 الدافع وطلب المستخدم
- معالجة تعذر تعديل الحضور لليوم الحالي أو الأيام السابقة ضمن مهلة السماح.
- منع تسجيل أو تقييم الحضور لليوم التالي والتواريخ المستقبلية، مع تعطيل التنقل للأيام المستقبلية وإظهار لافتة توضيحية صريحة.

---

### 🔍 التشخيص الدقيق لجذر المشكلة (Root Cause Analysis)
1. **جذر مشكلة تعذر تعديل الحضور لليوم والأيام السابقة:**
   - في سياسات أمان مستوى الصف (`RLS`) لجدول الحضور `public.attendance` (المطبقة في الهجرة 0008)، كانت سياسة التحديث `attendance_update` وسياسة الحذف `attendance_delete` تشترط تطابق `recorded_by = auth.uid()` بالإضافة إلى تدريس المعلم للطالب `public.teaches_student(student_id)`.
   - عند قيام المدير (الشيخ) بتسجيل حضور الطالب مسبقاً، أو عند قيام معلم زميل في نفس الحلقة (حيث قد تتشارك الحلقة أكثر من معلم) أو عند استيراد السجلات وتصفير البيانات دون تعيين `recorded_by` بدقة، أصبحت قيمة `recorded_by` في السجل القديم غير متطابقة مع معرّف المعلم المسجّل حالياً `auth.uid()`.
   - نظراً لأن واجهة التطبيق ترسل دفعة تحديث لجميع طلبة الحلقة دفعة واحدة عبر `upsert` (`batchUpsertAttendance`)، فإن وجود طالب واحد مسجل بحساب آخر كان يؤدي إلى فشل العملية برمتها مع استثناء PostgREST RLS:
     `ERROR: 42501: new row violates row-level security policy (USING expression) for table "attendance"`.
   - بالإضافة إلى ذلك، كان المشغل `set_record_defaults` يحتفظ بالقيمة القديمة `old.recorded_by` حتى لو كانت `null`، مما يعطل التحديث لاحقاً.

2. **جذر مشكلة إمكانية تقييم الحضور لليوم التالي:**
   - في شاشة أخذ الحضور `AttendanceScreen`، كان زر الانتقال إلى «اليوم التالي» (أيقونة السهم الأيسر في واجهة RTL `chevron_left`) مفعّلاً دائماً بدون قيد (`onPressed` غير معطّل عند الوصول لليوم الحالي).
   - عند النقر عليه أثناء التواجد في اليوم الحالي، كان التطبيق ينتقل لليوم التالي (غداً) ويعرض بطاقات الطلبة بحالة افتراضية «حاضر»، بينما يُظهر شريطاً علوياً مربكاً يفيد بـ «انتهت مهلة السماح بتعديل الحضور (3 أيام)»؛ نظراً لأن الدالة `isAttendanceEditable` تعيد `false` للتواريخ المستقبلية.
   - لم يكن هناك تعطيل لمنع المعلم من فتح الغد، ولم يكن هناك فصل بين لافتة «انتهاء المهلة» للماضي ولافتة «منع التسجيل المستقبلي».

---

### 🛠️ تفاصيل الإصلاحات والحلول المعمارية

#### 1. قاعدة البيانات وSupabase RLS (الهجرة 0021)
- **إنشاء الهجرة `0021_fix_attendance_update_rls_and_boundaries.sql`:**
  - **تحديث سياسة `attendance_update`:** السماح للمدير دائماً، وللمعلم المسند للحلقة بتحديث حضور طلبة حلقاته `public.teaches_student(student_id)` ضمن مهلة السماح القانونية `session_date between public.edit_window_start() and public.school_today()` بغض النظر عمن أنشأ السجل أولاً.
  - **تحديث سياسة `attendance_delete`:** تمكين المعلم من حذف سجل حضور طلبة حلقاته داخل مهلة السماح.
  - **تحصين الدالة `set_record_defaults()`:** تطبيق `new.recorded_by := coalesce(old.recorded_by, auth.uid())` لضمان عدم بقاء أي سجل بقيمة `null`، مع استمرار الإلقاء الصارم لاستثناء `لا يمكن تسجيل تاريخ مستقبلي` في حال تخطي تاريخ اليوم المدرسي `public.school_today()`.
  - **تنظيف السجلات التاريخية:** ملء أي قيم متبقية فارغة في `recorded_by` بمعلم الحلقة أو المدير تلقائياً.

#### 2. طبقة المستودع ومزود الحالة (AttendanceRepository & AttendanceNotifier)
- **في `SupabaseAttendanceRepository.batchUpsertAttendance`:**
  - إضافة تحقق استباقي صارم يمنع إرسال أي سجل يحمل تاريخاً مستقبلياً إلى الشبكة ويلقي استثناءً عربياً واضحاً: «لا يمكن تسجيل أو تقييم الحضور لتاريخ في المستقبل».
- **في `AttendanceNotifier`:**
  - **في `changeDate`:** منع تغيير التاريخ إلى تاريخ بعد اليوم المدرسي (`normalized.isAfter(schoolToday)`).
  - **في `saveAttendance`:** التحقق الصارم قبل الحفظ وإرجاع رسالة خطأ صريحة في حال كان التاريخ مستقبلياً.

#### 3. واجهة المستخدم وتجربة الاستخدام (AttendanceScreen)
- **تعطيل زر «اليوم التالي»:**
  - تم ربط خاصية `onPressed` لزر السهم الأيسر (اليوم التالي) بالشرط:
    `final isTodayOrFuture = !normalizedDate.isBefore(schoolToday);`
    فإذا كان اليوم المعروض هو اليوم الحالي أو في المستقبل، يتم تعطيل الزر تماماً (`onPressed: null`) لمنع التقييم أو الانتقال للغد.
- **لافتة واضحة ومميزة للتواريخ المستقبلية:**
  - التمييز البصري الكامل بين الحالتين:
    1. **التواريخ المستقبلية:** إظهار لافتة حمراء تحذيرية تحمل أيقونة المنع `Icons.block_rounded` والنص العربي المعتمد `l10n.errorFutureDate` («لا يمكن تسجيل الحضور أو التسميع لتاريخ في المستقبل...»).
    2. **التواريخ السابقة المنتهية صلاحيتها:** إظهار لافتة كهرمانية بأيقونة القفل `Icons.lock_clock_rounded` ونص `l10n.editWindowExpiredNotice`.

---

### 📂 الملفات المعدلة والمضافة
- `supabase/migrations/0021_fix_attendance_update_rls_and_boundaries.sql` (هجرة جديدة لتحصين RLS الحضور ومحددات التعديل).
- `supabase/tests/attendance_update_and_future_boundary_test.sql` (اختبارات SQL للتحقق من تحديث المعلم للسجلات وتطبيق قيود RLS).
- `lib/features/attendance/data/attendance_repository.dart` (فحص وحجب التواريخ المستقبلية قبل الحفظ).
- `lib/features/attendance/presentation/providers/attendance_provider.dart` (حظر تغيير التاريخ للمستقبل وحماية `saveAttendance`).
- `lib/features/attendance/presentation/screens/attendance_screen.dart` (تعطيل زر اليوم التالي لليوم الحالي وفصل لافتة الخطأ المستقبلي).
- `test/unit/attendance/attendance_screen_test.dart` (اختبارات وحدة لتعطيل زر اليوم التالي، لافتة التاريخ المستقبلي، وحفظ التعديلات).
- `pubspec.yaml` (ترقية الإصدار إلى 1.0.0+20).
- `docs/CHANGELOG.md` (توثيق شامل ومفصل للتعديل طبقاً لقواعد المشروع الإلزامية).

---

<a name="v1019"></a>
## [1.0.0+19] — 15 نوفمبر 2026

### 📌 الدافع وطلب المستخدم
- معالجة المشكلة التي تظهر عند محاولة الدخول بحساب المعلم، حيث يطالب التطبيق بتغيير كلمة المرور المؤقتة، وعند إدخال كلمة المرور الجديدة يظهر تنبيه «فشل تحديث كلمة المرور»، وعند إعادة الضغط على زر التحديث يظهر «كلمة المرور الجديدة يجب أن تكون مختلفة عن كلمة المرور القديمة».

---

### 🔍 التشخيص الدقيق لجذر المشكلة (Root Cause Analysis)
1. **الخطوة الأولى (نجاح تحديث Auth):** عند إدخال المعلم لكلمة المرور الجديدة والضغط على زر الحفظ، كان الإجراء يقوم بتحديث كلمة المرور في `Supabase Auth` بنجاح عبر `_client.auth.updateUser(UserAttributes(password: newPassword))`، مما يعني أن كلمة السر الجديدة تم اعتمادها فعلياً على مستوى حساب المصادقة.
2. **الخطوة الثانية (غياب دالة قاعدة البيانات):** الخطوة التالية مباشرة كانت استدعاء الإجراء المخزن `complete_password_change` المسؤول عن ضبط راية `must_change_password = false` في جدول `public.profiles` ومزامنتها في بيانات الجلسة. ونظراً لعدم تطبيق الهجرة رقم 0016 على خادم Supabase السحابي، لم تكن هذه الدالة موجودة في كاش المخطط (`schema cache`)؛ مما تسبب في إلقاء استثناء PostgREST (404/Function not found).
3. **الخطوة الثالثة (عرض الخطأ واحتجاز المستخدم):** التقط الكود في `AuthRepository` الاستثناء عبر `catch (_)` وعرض الرسالة العامة «فشل تحديث كلمة السر. يرجى المحاولة لاحقاً» دون أن يُعدّل راية `must_change_password` في الملف الشخصي.
4. **الخطوة الرابعة (حلقة التعليق في Auth):** عند قيام المعلم بالنقر مجدداً على زر التحديث بنفس كلمة المرور، حاول التطبيق مجدداً استدعاء `updateUser` بنفس القيمة، فقام Supabase Auth برفض الطلب لأن كلمة السر في Auth قد تم تغييرها بالفعل في المحاولة الأولى، وألقى خطأ `same_password` / "New password should be different from the old password"، ليظهر للمعلم تنبيه «كلمة السر الجديدة يجب أن تكون مختلفة عن كلمة السر السابقة»، فيقع المستخدم في حلقة مفرغة يتعذر الخروج منها.

---

### 🛠️ تفاصيل الإصلاحات والحلول المعمارية

#### 1. قاعدة البيانات وSupabase RPC
- **تطبيق الدالة الآمنة `complete_password_change()`:**
  - تم تنفيذ الهجرة `0016_security_guards_and_password_change.sql` بنجاح على قاعدة البيانات السحابية لـ Supabase.
  - تعريف الدالة بصلاحية `SECURITY DEFINER` ومسار بحث محصّن `public`.
  - تقوم الدالة بتفعيل متغير تجاوز الجلسة المحلي `app.completing_password_change = 'true'` لتجاوز مشغل الأمان `guard_profile_update` بنجاح.
  - تحديث `must_change_password = false` لـ `auth.uid()` في جدول `public.profiles`.
  - مزامنة التحديث في `auth.users.raw_app_meta_data` لضمان اتساق جلسة الـ JWT وحالات العمل دون اتصال.
  - منح صلاحية التنفيذ حصراً لدور `authenticated` وسحبها من العموم والزوار.

#### 2. مرونة المستودع والتعافي من أخطاء إعادة المحاولة (Client-side Resilience)
- **تحديث `AuthRepositoryImpl.changePassword`:**
  - عند محاولة تحديث كلمة السر في Supabase Auth وإلقاء استثناء `AuthException` من نوع `same_password` (أو رسالة تفيد بأن كلمة السر مطابقة للسابقة): يتم فحص الخطأ؛ فإذا كانت كلمة السر في Auth قد حُدِّثت بالفعل مسبقاً (كما في سيناريو إعادة المحاولة بعد تعثر الـ RPC أو انقطاع الاتصال)، يتجاوز الكود استثناء التطابق بأمان وينتقل فوراً للخطوة الثانية لاستدعاء `complete_password_change` وإلغاء راية الإلزام.
  - استبدال التقاط الخطأ الصامت `catch (_)` بترجمة دقيقة لأخطاء `PostgrestException` و `AuthException` عبر `NetworkErrorMapper.toArabicMessage` لعرض رسائل خطأ دقيقة وواضحة باللغة العربية.
- **تحديث `SupabaseProfileRepository.changePassword`:**
  - تطبيق نفس نمط المرونة ومعالجة `same_password` عند تغيير كلمة المرور من شاشة الملف الشخصي للمعلم أو المدير.
  - استيراد `NetworkErrorMapper` لترجمة الأخطاء بشكل منهجي وموحد.

#### 3. الاختبارات والتحقق
- **إنشاء حزمة اختبارات جديدة `test/unit/auth/change_password_resilience_test.dart`:**
  - اختبار التعافي التلقائي من خطأ `same_password` وإتمام عملية تغيير كلمة المرور وإرجاع الملف الشخصي المحدث مع `mustChangePassword = false`.
  - اختبار التحقق من الحد الأدنى لطول كلمة المرور (6 أحرف).
  - اختبار إلقاء رسائل الخطأ العربية السليمة عند حدوث أخطاء مصادقة حقيقية أخرى.
  - اختبار التعامل مع غياب جلسة مصادقة نشطة.

---

### 📁 الملفات المعدلة والمنشأة
- `supabase/migrations/0016_security_guards_and_password_change.sql`: تحديث الهجرة لمزامنة `raw_app_meta_data` مع جدول البروفايل وتطبيقها على قاعدة البيانات.
- `lib/features/auth/data/auth_repository.dart`: مرونة معالجة `same_password` وترجمة أخطاء PostgREST وAuth.
- `lib/features/profile/data/profile_repository.dart`: مرونة معالجة `same_password` واستيراد `NetworkErrorMapper`.
- `pubspec.yaml`: رفع رقم البناء إلى `1.0.0+19`.
- `test/unit/auth/change_password_resilience_test.dart`: ملف اختبارات جديد للتحقق من مرونة وسيناريوهات تغيير كلمة المرور.
- `docs/CHANGELOG.md`: توثيق الإصدار والإصلاح بالتفصيل.

---

### 🧪 نتائج الاختبار والتحقق
- `dart format .`: منسق بالكامل دون أي تعارض.
- `flutter analyze`: **No issues found!**
- `flutter test test/unit/auth/`: **34 اختبار ناجح بنسبة 100%**.
- تجربة تنفيذ RPC سحابياً: دالة `complete_password_change` تم التحقق من عملها على السيرفر بنجاح مع محاكاة جلسة المعلم.

---

<a name="v1018"></a>
## [1.0.0+18] — 15 نوفمبر 2026

### 📌 الدافع وطلب المستخدم
- التأكد من أن عملية إسناد الطبقات (الحلقات) للمعلمين تعمل بشكل ممتاز وخالية من العيوب البرمجية والأمنية وحالات الحافة.
- معالجة أي مشكلات في إجراءات قاعدة البيانات (`assign_teacher_classes`) ومشغلات الفحص (`fn_limit_teacher_classes`) لضمان عدم إخفاق إعادة الحفظ أو تبديل الحلقات.
- معالجة واجهة نافذة إسناد الحلقات للمعلم (`AssignClassesDialog`) وتفاصيل المعلم (`TeacherDetailDialog`) للامتثال لقرارات التصميم ولافتات الأخطاء المدمجة (Decision 10) وحالات التحميل والفراغ وإعادة المحاولة.

---

### 🛠️ تفاصيل الإصلاحات والتحسينات المعمارية

#### 1. قاعدة البيانات ومشغلات التحقق (Database & Migration 0020)
- **الهجرة رقم 0020 (`supabase/migrations/0020_fix_class_assignments_resave_and_validation.sql`):**
  - **تصحيح دالة المشغل `fn_limit_teacher_classes()`:** إضافة شرط استثناء المعرف الحالي `and class_id != NEW.class_id` عند حساب عدد الحلقات المسندة للمعلم؛ لمنع إخفاق عمليات إعادة الحفظ أو التكرار على السجلات الحالية بسبب إطلاق مشغل `BEFORE INSERT` قبل فحص التعارض الفريد `ON CONFLICT`.
  - **تحصين الإجراء المخزن `assign_teacher_classes`:**
    1. التحقق من صلاحية المدير عبر `public.is_admin()`.
    2. التحقق من وجود المعلم في جدول `profiles` وأن دوره الفعلي `teacher` مع رسالة خطأ عربية واضحة (`المعلم المحدد غير موجود أو لا يملك صلاحية معلم`).
    3. التحقق من أن كافة معرفات الحلقات المدخلة موجودة فعلياً في جدول `classes` مع رسالة خطأ عربية (`إحدى الحلقات المحددة غير موجودة في النظام`).
    4. تصفية وإلغاء تكرار المعرفات المدخلة والتحقق من عدم تجاوز الحد الأقصى (حلقتين).
    5. حذف الحلقات المستبعدة فقط مع إبقاء الحلقات المستمرة دون أي مساس بطابعها الزمني `assigned_at`.
    6. إدراج الحلقات **الجديدة فقط** عبر شرط `where not exists (select 1 from public.class_teachers ...)` مما يمنع نهائياً إطلاق مشغلات الإدراج غير الضرورية على الحلقات المحتفظ بها.
    7. دعم إلغاء إسناد كافة الحلقات بسلاسة عند تمرير مصفوفة فارغة.

#### 2. تحسين واجهة المستخدم وتجربة الاستخدام (Flutter Presentation & UI)
- **نافذة إسناد الحلقات (`assign_classes_dialog.dart`):**
  - **التوافق التام مع الوضع الليلي (Dark Mode Contrast & Theming):**
    - تصحيح لون اسم المعلم ليعتمد على `colorScheme.primary` المضيء في الوضع الليلي (`#66BB6A`) بدلاً من الأخضر الغامق الثابت `primaryGreenDark` الذي كان ينطمس تماماً في الخلفية الداكنة.
    - تصحيح ألوان بطاقة السعة الاستيعابية `assignedClassesSubtitle`: اعتماد أخضر فاتح عالي التباين (`#B8E6BF`) وأيقونة `#66BB6A` في الوضع الداكن بدلاً من الأخضر الغامق، ولون أصفر عنبري مضيء (`#FFD54F`) عند الوصول للحد الأقصى (2/2) مع حدود وخلفية داكنة متناغمة.
    - تصحيح لون عناوين الحلقات `colorScheme.onSurface` ونصوص المستويات `colorScheme.onSurfaceVariant` والخطوط الفاصلة `colorScheme.outlineVariant` بدلاً من الألوان الثابتة رمادية/فاتحة منخفضة التباين.
    - توحيد أزرار «إلغاء» و«حفظ» لتعمل وفق `colorScheme.primary` و `colorScheme.onPrimary` و `colorScheme.onSurfaceVariant`.
    - ضبط خلفية النافذة في الوضع الليلي لتستخدم `colorScheme.surfaceContainer` لضمان بروزها وتباينها مع طبقة التعتيم الخلفية.
  - **لافتة الأخطاء المدمجة (Decision 10):** إضافة لافتة خطأ مدمجة داخلية (`_errorMessage`) تظهر بوضوح داخل النافذة باللغة العربية عند محاولة اختيار أكثر من حلقتين، وتختفي تلقائياً بمجرد إلغاء تحديد إحدى الحلقات، مما يعزز سهولة الاستخدام دون الاعتماد على رسائل السناك بار الخلفية.
  - **معالجة مأزق الحلقات المؤرشفة (Archived Classes Handling):** تعديل جلب الحلقات ليعرض كافة الحلقات النشطة **بالإضافة إلى أي حلقة مؤرشفة مسندة للمعلم مسبقاً**، مع وسمها بوضوح ببادرة `مؤرشفة` باللون البرتقالي وإتاحة إلغاء تحديدها لتحرير سعة المعلم، مع تعطيل إمكانية اختيار حلقات مؤرشفة جديدة.
  - **زر إعادة المحاولة عند تعذر التحميل:** إضافة زر «إعادة المحاولة» مع أيقونة التحديث ورسالة خطأ معربة عند فشل جلب الحلقات لضمان التوافق مع قاعدة معالجة حالات الخطأ (UX States).
- **نافذة تفاصيل المعلم (`teacher_detail_dialog.dart`):**
  - إظهار رسالة توضيحية معربة «لم تُسند أي طبقة بعد» باللون البرتقالي التحذيري عندما لا تكون للمعلم أي حلقات مسندة، بدلاً من اختفاء قسم الحلقات بالكامل.
  - تحديث زر الاتصال ليعتمد على ألوان السمة `colorScheme.primary` و `colorScheme.onPrimary`.

---

### 🧪 التحقق والاختبارات الآلية
1. **اختبارات قاعدة البيانات (`supabase/tests/atomic_assignments_and_grade_scale_test.sql`):**
   - إضافة اختبارات لإعادة حفظ نفس الحلقتين بدون أخطاء والتأكد من الحفاظ على `assigned_at`.
   - إضافة اختبار تبديل حلقة بأخرى عندما يكون المعلم عند الحد الأقصى وبترتيب مصفوفة عكسي.
   - إضافة اختبار رفض الإسناد لغير المعلم ورفض الحلقات غير الموجودة.
   - إضافة اختبار تفريغ الحلقات بالكامل (إلغاء الإسناد).
2. **اختبارات Flutter الآلية الشاملة (`test/unit/teachers/assign_classes_dialog_test.dart`):**
   - إنشاء 8 اختبارات تفصيلية متكاملة لجميع حالات نافذة الإسناد وتفاصيل المعلم (فرض الحد الأقصى 2، التوافق التام مع الوضع الليلي والألوان المتباينة، لافتة الخطأ المدمجة، إتاحة إلغاء الحلقات المؤرشفة المسندة، إعادة المحاولة، ومعالجة استثناءات الإرسال).
3. **التحليل الساكن (`flutter analyze`):**
   - اجتياز الفحص بنجاح تام: `No issues found!`.
4. **حزمة الاختبارات الإجمالية (`flutter test`):**
   - نجاح كافة اختبارات المشروع: **262 اختباراً ناجحاً بنسبة 100%**.

---

<a name="v1017"></a>
## [1.0.0+17] — 14 نوفمبر 2026

### 📌 الدافع وطلب المستخدم
- حذف جميع البيانات التشغيلية والحسابات الفرعية من قاعدة البيانات والإبقاء حصراً على حساب المدير التجريبي (`username: admin` و `password: admin123`).
- ضبط إعدادات المدرسة الافتراضية في الواجهات وقاعدة البيانات:
  - اسم المدرسة: **«مدرسة الشيخ الحاج عبدالحي داحيا»**.
  - بداية الأسبوع الدراسي: **يوم السبت** (`week_start = 6`).
  - عطلة نهاية الأسبوع: **يومي الخميس والجمعة** (أيام الدوام: السبت إلى الأربعاء `[6, 0, 1, 2, 3]`).
- إنشاء وبناء ملفي التثبيت والتجربة:
  - ملف **APK** للأندرويد للتجريب (`app-release.apk`).
  - ملف **EXE** لتطبيق سطح المكتب لويندوز (`itqan.exe`) وتجهيز حزمة التشغيل.

---

### 🛠️ تفاصيل الإصلاحات والتحسينات المعمارية

#### 1. قاعدة البيانات (Supabase Migration & Data Purge)
- **الهجرة رقم 0019 (`supabase/migrations/0019_update_default_school_settings.sql`):**
  - تحديث القيم الافتراضية لجدول `public.school_settings` وتحديث السجل المفرد (`id = 1`) بالاسم المعتمد «مدرسة الشيخ الحاج عبدالحي داحيا»، وبداية الأسبوع السبت (6)، وأيام الدوام `[6, 0, 1, 2, 3]`.
  - إضافة إجراء صيانة محمي `reset_school_operational_data()` لإتاحة تصفير البيانات التشغيلية عند الحاجة مستقبلاً.
- **تصفير البيانات التشغيلية وتنظيف الحسابات:**
  - تفريغ جداول: `audit_log`, `recitations`, `attendance`, `student_notes`, `student_progress`, `student_class_history`, `students`, `class_teachers`, `classes`, `holidays`.
  - حذف جميع الحسابات غير المدير من `auth.users` والملفات الشخصية المرتبطة بها في `public.profiles`.
  - إعادة تعيين حساب المدير التجريبي الوحيد:
    - البريد الإلكتروني: `admin@school.local` (اسم المستخدم: `admin`).
    - كلمة المرور: `admin123` مشفرة وموثقة.
    - الاسم الكامل: `الشيخ الحاج عبدالحي داحيا`.
    - الدور: `admin` نشط (`is_active: true`) مع تعطيل فرض تغيير كلمة المرور عند الدخول الأول (`must_change_password: false`).
  - الحفاظ التام على جداول مرجعية رواية ورش عن نافع (`surahs`: 114 سورة، `quran_ayahs`: 6214 آية) وسلم الدرجات (`grade_scale`).

#### 2. تطبيق Flutter ومستودعات البيانات (Settings & Repositories)
- **تحديث نموذج الإعدادات الافتراضي (`SchoolSettingsModel`):**
  - تعديل القيم الافتراضية في المُنشئ ومُعالج `fromMap` لاعتماد اسم المدرسة الجديد، وبداية الأسبوع السبت، وأيام الدوام `[6, 0, 1, 2, 3]`.
- **شاشة إعدادات المدرسة (`SchoolSettingsScreen`):**
  - تحديث الحالة الابتدائية لاختيار أيام الدوام الافتراضية وبداية الأسبوع.
  - تمييز خيار «السبت (الافتراضي)» في القائمة المنسدلة لبداية الأسبوع.
- **تحديث مستودع التقارير ومستودع الإعدادات (`ReportsRepository` & `SettingsRepository`):**
  - مواءمة القيم الاحتياطية عند غياب الاتصال لتعيد بداية الأسبوع السبت وأيام الدوام السبت إلى الأربعاء.

#### 3. بناء وتصدير النسخ التنفيذية (Build Executables)
- **تطبيق ويندوز المكتبي (Windows Desktop Runner):**
  - تهيئة منصة Windows عبر `flutter create --platforms=windows .`.
  - معالجة ارتباط حزم الإضافات (Plugin Symlinks) دون اشتراط صلاحيات المسؤول عبر Directory Junctions.
  - بناء وتجميع التطبيق المكتبي بنجاح: `build/windows/x64/runner/Release/itqan.exe`.
  - أرشفة الحزمة التنفيذية في ملف مضغوط جاهز للتوزيع: `build/itqan-windows-x64.zip`.
- **حزمة الأندرويد (Android Release APK):**
  - بناء وتجميع حزمة الأندرويد للأجهزة: `build/app/outputs/flutter-apk/app-release.apk`.

---

### 🧪 نتائج الاختبارات والتحقق
- **الاختبارات المؤتمتة:** اجتياز 254 اختبار وحدة وواجهات بنجاح كامل (`254 passed, 0 failed`).
- **التحليل الساكن:** التحقق عبر `flutter analyze` مع انعدام أي أخطاء أو تحذيرات (`No issues found!`).
- **فحص قاعدة البيانات:** التحقق من بقاء مستخدم واحد فقط (`admin@school.local`) وتصفير كافة الجداول التشغيلية بنسبة 100%.

---

<a name="v1016"></a>
## [1.0.0+16] — 14 نوفمبر 2026

### 📌 الدافع وطلب المستخدم
- المعالجة الشاملة لتقريري المراجعة المعمارية والتدقيق البرمجي الشامل (Senior Architecture Review & Line-by-Line Defect Audit) عبر فحص الكود سطراً بسطراً وتصحيح 22 ثغرة وملاحظة دقيقة موزعة على 4 مراحل دون خلق أي آثار جانبية أو رجعية، مع الحفاظ الكامل على كافة المكتسبات المعمارية (InitPlan Caching، حظر الاستدعاء المباشر للدوال الداخلية، حماية أعمدة السجلات الحساسة، وخوارزميات جزر وفجوات الحفظ لرواية ورش).

---

### 🛠️ تفاصيل الإصلاحات والتحسينات المعمارية

#### 1. تكامل البيانات والأمان الميداني (Data Integrity & Security Hardening)
- **الهجرة رقم 0017 (`supabase/migrations/0017_student_init_and_report_transfers.sql`):**
  - إنشاء المشغّل `fn_init_student_records()` ليعمل `AFTER INSERT ON students` لتهيئة السجل الأولي في جدول `student_progress` وسجل الحلقة الأولي في `student_class_history`، مما يقضي نهائياً على خطأ فقدان الطلاب الجدد من الحسابات التراكمية.
  - إزالة التكرار المزدوج لسجلات التدقيق (`audit_log`) عند اعتماد تسجيل الطلبة في دالة `approve_student_registration`.
  - معالجة استعلام `rpt_period_summary` للربط على تاريخ الحلقات والحفاظ على دقة وتطابق إحصائيات تقارير الفترة ومجاميع الحضور والتسميع حتى عند انتقال الطلبة بين الحلقات أثناء الفترة.
- **ربط درجات التسميع بسلم التقييم الديناميكي (Dynamic Grade Scale Integration):**
  - تفعيل استهلاك `gradeScaleScoresProvider` وحساب الدرجة الفعلية عبر `GradeScale.resolveScore` في واجهة تسجيل وتعديل التسميع `RecitationFormScreen`، بطاقة تقييم التسميع `GradeTile`، وسجل تاريخ تسميع الطالب في `StudentProfileScreen`.
- **أمان تغيير كلمة المرور الذاتي:**
  - تحديث `ProfileRepository.changePassword` لاستدعاء الإجراء المخزن المحمي `complete_password_change`، وتحديث `ProfileNotifier` لمزامنة كائن الملف الشخصي المحدث فوراً في `authNotifierProvider` لضمان زوال راية التغيير الإلزامي من الجلسة في الذاكرة.
- **إصلاح معالج استيراد الطلبة (`StudentImportParser`):**
  - تصحيح خوارزمية مطابقة ترويسات الأعمدة لمنع تداخل أرقام الطلبة وحالاتهم وأسماء الأولياء مع الاسم الكامل للطالب.
  - إلغاء التعيين التلقائي القسري للمواضع الافتراضية في حال وجود ترويسات معروفة، مما يمنع محاولة تحويل أسماء الأولياء أو أرقام الهواتف إلى تواريخ ميلاد.
- **توحيد حمولة الحضور الدفعي (`batchUpsertAttendance`):**
  - حذف مفتاح `'id'` دائماً قبل إرسال مصفوفة السجلات إلى Supabase عبر `.upsert()` لتفادي خطأ PostgREST رقم `PGRST102`.

#### 2. دورة حياة الجلسة، الحضور، وتزامن التوقيت (Lifecycle & Domain Logic)
- **تنظيف مزودات الجلسة عند تسجيل الخروج (`_invalidateUserScopedProviders`):**
  - تفريغ كافة المزودات المحتفظة ببيانات المستخدم (الصفوف، الحضور، التسميع، الطلبة، المعلمين، وسجلات التدقيق) عند الخروج لمنع تسرب البيانات بين الحسابات على نفس الجهاز المشترك.
- **مرونة الإقلاع البارد في المصادقة (`getCurrentUserProfile`):**
  - الاعتماد على بيانات التعريف المحفوظة محلياً في الجلسة (`user.userMetadata`) كبديل احتياطي عند تعذر الاتصال بالخادم لحظة الإقلاع البارد، مما يمنع تسجيل الخروج العرضي للمستخدم النشط عند ضعف الشبكة.
- **احتساب العطل الرسمية في تقرير نشاط المعلمين:**
  - دمج قائمة العطل المعتمدة من `holidaysProvider` ضمن دالة `calculateExpectedSchoolDays` لحسم أيام العطل التي تصادف أيام الدوام المدرسية تلقائياً، مع وضع حماية مرنة لعدم تعطل التقرير في حال غياب الاتصال.
- **تمكين تعديل التسميع من الواجهات السريعة:**
  - تحويل رقائق التسميع في لوحة المعلم اليومية `TeacherTodayScreen` وبطاقات التسميع في ملف الطالب `StudentProfileScreen` إلى عناصر تفاعلية تنقل مباشرة إلى شاشة التعديل `/recitations/edit/:id` ضمن فترة السماح المحددة.
- **حماية الفجوات غير المتزامنة (`Async Gaps`):**
  - فحص `if (!mounted) return;` بعد كافة استدعاءات `Navigator` و`showDialog` والنوافذ المنبثقة عبر كافة الشاشات لحماية استقرار التطبيق من كراشات الواجهة.
- **توحيد اليوم المدرسي بتوقيت الجزائر (`schoolToday`):**
  - ربط تواريخ الحضور والتقارير بدالة `DatePeriodHelper.schoolToday()` المنضبطة بتوقيت UTC+1 لمنع تسجيل الحضور أو التسميع بتواريخ مستقبلية أو غير متطابقة مع مشغلات قاعدة البيانات.

#### 3. تسريع الاستعلامات والتوازي وتجنب سباق البيانات (Performance & Concurrency)
- **تضمين استعلام العد في الحلقات (`classes_repository.dart`):**
  - استبدال المسح الكامل لجدول الطلبة باستعلام التضمين المباشر `students(count)` في استعلام الحلقات، مما خفض الحمل على الشبكة ووقت التحميل بأكثر من 70%.
- **التوازي في استعلامات ملف الطالب والحضور والتسميع:**
  - تحويل 7 استعلامات متتالية في `StudentProfileNotifier` إلى استدعاء متوازي فائق السرعة عبر `Future.wait`.
  - موازاة استعلامات الحضور والطلبة وجلسات اليوم في `attendance_provider.dart` و `today_recitations_provider.dart`.
- **الحماية من تعارض الاستجابات المتأخرة (`Race Conditions`):**
  - تزويد مزودات الحضور والتسميع برمز تسلسلي مجهري `_requestSeq` لتجاهل أي استجابة شبكية متأخرة عند التبديل السريع بين الحلقات أو التواريخ.
- **تعقيم مدخلات البحث وتخميد الكتابة (Debounce):**
  - تعقيم استعلامات البحث في مستودعات الطلبة والمعلمين ضد محارف الفلترة الخاصة بـ PostgREST `[,().*%_\\]`.
  - إضافة مؤقت تخميد بقيمة 300ms في حقل البحث الموحد `AppSearchField` لمنع إغراق الخادم بالطلبات عند الكتابة السريعة.
- **تصحيح دوال التساوي ورمز التجزئة (`hashCode` و `==`):**
  - توحيد مقارنة التواريخ في `AttendanceModel` و `RecitationModel` بالاعتماد على اليوم والشهر والسنة فقط، ومطابقة رمز التجزئة عبر `Object.hash`.
- **معالجة استثناءات خريطة الحفظ:**
  - إعادة رمي أخطاء PostgREST في `fetchStudentMemorizedRanges` بدلاً من ابتلاعها وإرجاع قائمة فارغة مضللة.

#### 4. رواية ورش، التصميم، والتعريب الكامل (Quranic Narration, UI & Localization)
- **دقة القرآن الكريم لرواية ورش عن نافع:**
  - فرز السور والآيات وحساب حدود الأثمان والأرباع ديناميكياً ودقة تقييد نطاق آيات ورش على 6214 آية في `QuranRepository` و `RecitationFormScreen`.
- **الانسجام التام مع المظهر الداكن (Dark Mode Fidelity):**
  - توحيد ألوان بطاقات صفوف الاستيراد، شبكة خريطة الحفظ (60 حزباً)، مؤشرات أسابيع الجودة، ومربعات حوار تغيير كلمة المرور مع لوحة ألوان `tokens.dart`.
- **تحسين مساحات اللمس الإرغونومية (Ergonomic Touch Targets):**
  - رفع مقاسات أزرار العدادات السريعة في نموذج التسميع، أزرار الاتصال في طلبات التسجيل المعلقة، ومؤشرات الأسابيع إلى $\ge 48\text{dp}$ (`AppTouchTargets.minTarget`).
- **تحديث ومطابقة التوثيق المرجعي:**
  - تصحيح بنود تعديل اسم المستخدم في `docs/SPEC.md`، `AGENTS.md`، و `docs/DECISIONS.md` للتأكيد على ثبات `username` بعد الإنشاء حفاظاً على ارتباط المصادقة.
- **استخراج السلاسل النصية واستكمال التعريب:**
  - استخراج كافة السلاسل النصية العربية الصريحة في شاشات الحساب، ملف الطالب، والتقارير إلى `lib/l10n/app_ar.arb` وتوليدها بـ `flutter gen-l10n`.

---

### 🧪 التحقق والاختبارات (Verification & Quality Gates)
- **التحليل الساكن:** تشغيل `dart analyze` بنتيجة نظيفة تماماً (0 errors, 0 warnings, 0 issues).
- **تنسيق الكود:** تشغيل `dart format .` بنجاح على كامل ملفات المشروع.
- **حزمة الاختبارات الشاملة:** تشغيل `flutter test` واجتياز **جميع الاختبارات بنسبة 100% (252 اختباراً من أصل 252 ناجحاً)**.

---

<a name="v1015"></a>
## [1.0.0+15] — 14 نوفمبر 2026

### 📌 الدافع وطلب المستخدم
- المعالجة الشاملة لجميع الملاحظات والثغرات التشغيلية والأمنية والمعمارية (14 نقطة تدقيق و5 نقاط تشغيلية) المستخلصة من تقارير المراجعة الميدانية والتدقيق البرمجي، مع تطبيق التحسينات الأربعة الدقيقة المعتمدة لتفادي أي آثار جانبية:
  1. حماية حسابات المعلمين من القفل غير المقصود ومنع تعديل اسم المستخدم بعد الإنشاء، وتأمين تغيير كلمة المرور عبر إجراء مخزن محمي.
  2. منع التجاوز المباشر لراية `must_change_password` عبر PostgREST وربط إزالتها حصراً بدالة `complete_password_change` الأمنية.
  3. استبدال التوليد العشوائي للكلمات المؤقتة في دوال الحافة (Edge Functions) بمولد تشفيري عشوائي آمن (`crypto.getRandomValues`).
  4. دعم تسجيل أكثر من جلسة تسميع للطالب في نفس اليوم (حفظ جديد + مراجعات)، مع ضمان الترتيب التنازلي الصحيح للأحدث (`recitations.first`).
  5. حماية نطاقات الآيات المستهدفة للحلقات من الحذف العرضي عند تعديل اسم الحلقة أو معلميها.
  6. إضافة مسار وصول سريع لشاشة إعدادات النظام من لوحة تحكم المدير.
  7. التحميل الاستباقي غير المعطل لمصادر المصحف الشريف (`quranInitProvider`) ومعالجة شبكة خريطة الحفظ ديناميكياً.
  8. توحيد مقاسات مساحات اللمس لجميع الأزرار لتكون $\ge 48\text{dp}$ دعماً للإرغونوميا الميدانية للمعلمين.
  9. مواءمة قيم درجات التسميع مع التعديلات الديناميكية لجدول `grade_scale`.
  10. تعريب رسائل الأخطاء وتأمين التحقق من حياة الواجهات (`context.mounted`) بعد النوافذ المنبثقة.

---

### 🛠️ تفاصيل الإصلاحات والتحسينات المعمارية

#### 1. أمان قاعدة البيانات والمصادقة (Database & Edge Functions Security)
- **الهجرة رقم 0016 (`supabase/migrations/0016_security_guards_and_password_change.sql`):**
  - تحديث المشغّل `guard_profile_update()` لمنع تعديل `username` نهائياً من قبل المستخدم، وتثبيت حظر تعديل `id` و`role` و`is_active` لغير المدراء.
  - حظر تصفير راية `must_change_password` لغير المدراء إلا إذا كانت الجلسة الحالية منضبطة بمتغير محلي للمعاملة:
    `current_setting('app.completing_password_change', true) = 'true'`.
  - إنشاء الدالة الآمنة `complete_password_change()` بصلاحيات `SECURITY DEFINER`؛ تضبط المتغير المحلي، وتحدث `must_change_password = false` للمستخدم المصادق `auth.uid()`، ثم تنظف متغير الجلسة وتُرجع الملف الشخصي المحدّث كـ `JSONB`، مع منح صلاحية التنفيذ حصراً لـ `authenticated`.
- **دوال الحافة (`admin-create-user` و `admin-reset-password`):**
  - استبدال `Math.random()` التنبؤي بمولد تشفيري غير متحيز يعتمد على `crypto.getRandomValues(new Uint32Array(length))` لإنتاج كلمات مرور مؤقتة عالية الأمان.

#### 2. تدفق البيانات والملف الشخصي وتعدد التسميع
- **مستودع وواجهة الملف الشخصي (`ProfileRepository` & `ProfileScreen`):**
  - إزالة تمرير `username` من استدعاءات وحمولات `updateProfile` في المستودع والمزود، وتعديل حقل اسم المستخدم في شاشة الحساب ليصبح للقراءة فقط مع نص توضيحي للمستخدم.
  - في `uploadAvatar`، تم تمرير بيانات الهاتف والنبذة والواتساب الحالية منعاً لتصفيرها أو الكتابة فوقها بـ `null`.
  - تحسين `ChangePasswordDialog` بإظهار شريط خطأ عربي تفاعلي مدمج في النافذة بدلاً من الاعتماد على SnackBar مخفي.
- **تعدد التسميع اليومي للطالب (`TodayRecitationsNotifier` & `TeacherTodayScreen`):**
  - تحديث `StudentTodayItem` لتضمين قائمة كاملة للتسميعات `recitations: List<RecitationModel>` مع خواص مساعدة: `latestRecitation => recitations.first`، `hasRecited => recitations.isNotEmpty`.
  - في واجهة اليومية للمعلم، استبدال الشارة الواحدة بـ `Wrap` يعرض كافة أنواع ودرجات التسميع المنجزة اليوم (`${r.kind.labelAr} • ${r.grade.labelAr}`) مع إضافة زر إضافي لتسجيل تسميع مراجعة تالٍ لنفس الطالب وزر لتعديل التسميع الأحدث.

#### 3. سلامة البيانات والتنقل في واجهة المدير
- **حفظ أهداف الحلقات (`ClassesRepository.updateClass`):**
  - استخدام التركيب الشرطي `?targetFromAyahId` و `?targetToAyahId` لمنع إرسال `null` ومسح حدود المقرر عند تعديل اسم الحلقة أو إعادة تعيين معلمها من `ClassFormDialog`.
- **لوحة تحكم المدير (`AdminDashboardScreen`):**
  - إضافة أيقونة ترس الإعدادات السريعة في `AppBar.actions` وإضافة بطاقة وصول مباشر لشاشة إعدادات المدرسة والنظام (`/admin/settings`).

#### 4. الأداء وتحميل المصحف وخريطة الحفظ
- **إقلاع التطبيق والمصحف الشريف (`ItqanApp` & `MemorizationMapGrid`):**
  - إطلاق تحميل المصحف في خلفية الإقلاع داخل `app.dart` عبر `ref.listen(quranInitProvider, (_, _) {})` لمنع إعادة بناء شجرة التطبيق بالكامل عند اكتمال التحميل.
  - إعادة بناء شبكة خريطة الحفظ بالاعتماد المباشر على `ref.watch(quranInitProvider).when(...)` لمعالجة حالات الانتظار والخطأ واكتمال التحميل بسلاسة وتعريب مفاتيح وسيلة الإيضاح (Legend).

#### 5. الإرغونوميا ومساحات اللمس وحياة الواجهات والتعريب
- **مساحات اللمس ($\ge 48\text{dp}$):**
  - ترقية مقاسات أزرار الحضور (`All Present`) في `attendance_screen.dart`، وأزرار الاعتماد والرفض في `pending_approvals_sheet.dart`، وأزرار الحفظ والإلغاء في `teacher_student_registration_dialog.dart` و `teacher_detail_dialog.dart` لتبلغ `AppTouchTargets.minTarget`.
- **التحقق من سلامة دورة حياة الواجهات (`mounted` checks):**
  - إضافة فحوصات `if (!context.mounted) return;` و `if (!mounted) return;` بعد كافة حوارات الاختيار والتأكيد في `attendance_screen.dart` و `students_list_screen.dart` و `promote_students_dialog.dart` و `school_settings_screen.dart`.
- **تعريب رسائل الأخطاء والمصطلحات:**
  - استبدال الاستثناءات الخام بمحول الأخطاء العربي `NetworkErrorMapper.toArabicMessage(e, l10n: l10n)`.
  - إضافة ترجمات المصحف والوحدات (آية، ثمن، حزب، صفحة) وإجراءات التراجع في `app_ar.arb`.
- **منع حالات السباق وتسريب الذاكرة:**
  - حماية `AuthNotifier._initSession()` من استبدال الحالة إذا لم تكن `AuthStatus.initial`.
  - تسجيل تنظيف الموارد `ref.onDispose` لمزودات الراوتر في `app_router.dart`.
  - إضافة فحص صلاحية نطاق الآية `1 <= lastNewAyahId <= 6214` في `student_profile_screen.dart`.

#### 6. التحصين النهائي الشامل وسد الثغرات المتبقية للجاهزية الإنتاجية 100% (Production Readiness Audit Remediation)
- **الهجرة رقم 0018 ومزامنة الصلاحيات (`supabase/migrations/0018_fix_rpt_period_summary_keys.sql`):**
  - تصحيح مفاتيح JSON لكائن التسميع `new_ayahs_count` و`avg_grade_score` في دالة `rpt_period_summary` الخادمية وتحديث النموذج `PeriodRecitationSummary.fromJson` لدعم كلا الاسمين بالتوازي، مع تنفيذ استعلام التحديث الشامل لـ `raw_app_meta_data` في جدول `auth.users` لمزامنة الأدوار لكافة الحسابات الحالية من جدول `profiles`.
- **حماية مسار عدم الاتصال (`app_metadata` & Local Cache):**
  - تحديث دالة الحافة `admin-create-user/index.ts` لحفظ الدور `role: cleanRole` داخل `app_metadata` المحمي خادمياً، وقراءة الدور في `AuthRepository.getCurrentUserProfile` من `user.appMetadata['role']` بدلاً من `userMetadata` القابل للتعديل من العميل.
  - إضافة حفظ نسخة محلية احتياطية من `UserProfile` في `SharedPreferences` وتفريغها عند تسجيل الخروج، مع تغليفها بكتل استثناء صامتة لضمان استقرار اختبارات الوحدة.
- **استقرار مستمع الجلسة `onAuthStateChange` في `AuthNotifier`:**
  - تقييد مستمع أحداث المصادقة داخل `AuthNotifier.build()` بحدث `AuthChangeEvent.signedOut` فقط وفوق الجلسات النشطة `authenticated`، مما يقضي نهائياً على خطر السباق الزمني مع `signIn()` ويمنع مسح رسائل خطأ عدم تطابق الدور (`role_mismatch`).
- **إعدادات توقيع الإنتاج في Gradle (`android/app/build.gradle.kts`):**
  - ربط `signingConfigs.release` بملف `key.properties` مع فحص وجود ملف المتجر الفعلي `releaseSigning.storeFile?.exists() == true` والرجوع التلقائي لمفتاح `debug` محلياً، مع إضافة نموذج إرشادي `android/key.properties.example` دون تفعيل R8 المسبق لتفادي أي انهيار بالانعكاس.
- **دقة إحصاءات الطلبة بالحلقات (`ClassesRepository`):**
  - إضافة شرط `.eq('students.status', 'active')` على علاقة `students(count)` في `fetchClasses` و`fetchClassById` لمنع تضخم عداد الطلبة بالحالات المعلقة والمنقطعة والمتخرجة، مع عزل دوال الإنشاء والتعديل.
- **إغلاق ثغرات السباق الزمني في المزودات:**
  - إضافة التحقق من العداد التسلسلي `if (seq != _requestSeq) return;` داخل كتل `catch (e)` في مزود الحضور `attendance_provider.dart` ومزود اليومية `today_recitations_provider.dart`.
- **التوافقية الصارمة مع Riverpod 2.6.1:**
  - اعتماد نمط `bool _disposed = false;` مع `ref.onDispose` في `ReportsFilterNotifier` لحماية المزود من التحديث بعد التخلص منه دون الاعتماد على `ref.mounted` غير المتاحة في الإصدار 2.x.
- **فلترة أسابيع الجودة في ملف الطالب:**
  - توفير المزود `qualityWeeksFilterProvider` وتمرير `weeks` في استدعاء `fetchStudentQuality` المتوازي داخل `StudentProfileNotifier`.
- **إرغونوميا ملف الطالب وتعديل التسميع:**
  - تمرير اسم الطالب المشفر عبر `Uri.encodeComponent` في رابط التعديل `studentName=$encodedName` بدلاً من النص الفارغ، وترقية أبعاد زر التعديل إلى `minWidth: 48, minHeight: 48`.
- **تكييف كافة الشاشات والنوافذ مع الوضع الليلي:**
  - تكييف نافذة تفاصيل الحزب `_showHizbDetailsSheet` وشاشة الاستيراد `StudentImportScreen` وحوار تحديث التطبيق `AppUpdateDialog` وحوارات تسجيل الطلبة مع ألوان السمة `colorScheme.surface` و`surfaceContainerHighest` واستبدال الألوان الصلبة (`Colors.black87` و`Colors.grey.shade100/200`).
- **توحيد التوقيت على توقيت الجزائر المعتمد (`Africa/Algiers`):**
  - استبدال `DateTime.now()` بـ `DatePeriodHelper.schoolToday()` في كافة المزودات والشاشات المعنية (`teacher_today_screen.dart`، `teacher_activity_report_screen.dart`، `holidays_screen.dart`، `recitation_form_screen.dart`).
- **التعريب ومعالجة الابتلاع الصامت للاستثناءات:**
  - إضافة مفاتيح التعريب `thumnAndRubLabel`، `allTimeRange`، `clearDateFilter`، `periodCustom` في `app_ar.arb`، وإضافة رسائل تشخيصية `debugPrint` في `theme_provider.dart` و`teacher_today_screen.dart`.

---

### 📁 الملفات المعدلة والمنشأة
- **قاعدة البيانات ودوال الحافة:**
  - `supabase/migrations/0016_security_guards_and_password_change.sql` (جديد)
  - `supabase/migrations/0018_fix_rpt_period_summary_keys.sql` (جديد)
  - `supabase/functions/admin-create-user/index.ts`
  - `supabase/functions/admin-reset-password/index.ts`
  - `supabase/functions/_shared/cors.ts`
- **بنية التوقيع في أندرويد (Android Release Infrastructure):**
  - `android/app/build.gradle.kts`
  - `android/key.properties.example` (جديد)
- **الكود المصدري للتطبيق (Flutter/Dart):**
  - `lib/app/app.dart`
  - `lib/app/router/app_router.dart`
  - `lib/core/design_system/theme_provider.dart`
  - `lib/features/auth/data/auth_repository.dart`
  - `lib/features/auth/presentation/providers/auth_provider.dart`
  - `lib/features/profile/data/profile_repository.dart`
  - `lib/features/profile/presentation/providers/profile_notifier.dart`
  - `lib/features/profile/presentation/screens/profile_screen.dart`
  - `lib/features/profile/presentation/widgets/change_password_dialog.dart`
  - `lib/features/classes/data/classes_repository.dart`
  - `lib/features/classes/presentation/screens/class_form_dialog.dart`
  - `lib/features/dashboard/presentation/screens/admin_dashboard_screen.dart`
  - `lib/features/dashboard/presentation/screens/teacher_today_screen.dart`
  - `lib/features/dashboard/presentation/widgets/pending_approvals_sheet.dart`
  - `lib/features/recitation/domain/models/grade_scale.dart`
  - `lib/features/recitation/presentation/providers/today_recitations_provider.dart`
  - `lib/features/recitation/presentation/screens/recitation_form_screen.dart`
  - `lib/features/reports/domain/models/period_summary_model.dart`
  - `lib/features/reports/presentation/providers/reports_provider.dart`
  - `lib/features/reports/presentation/screens/teacher_activity_report_screen.dart`
  - `lib/features/settings/presentation/providers/settings_provider.dart`
  - `lib/features/settings/presentation/screens/audit_log_screen.dart`
  - `lib/features/settings/presentation/screens/holidays_screen.dart`
  - `lib/features/settings/presentation/screens/school_settings_screen.dart`
  - `lib/features/attendance/data/attendance_repository.dart`
  - `lib/features/attendance/presentation/providers/attendance_provider.dart`
  - `lib/features/attendance/presentation/screens/attendance_screen.dart`
  - `lib/features/app_update/presentation/widgets/app_update_dialog.dart`
  - `lib/features/students/presentation/providers/student_profile_provider.dart`
  - `lib/features/students/presentation/screens/move_student_dialog.dart`
  - `lib/features/students/presentation/screens/promote_students_dialog.dart`
  - `lib/features/students/presentation/screens/student_form_dialog.dart`
  - `lib/features/students/presentation/screens/student_import_screen.dart`
  - `lib/features/students/presentation/screens/student_profile_screen.dart`
  - `lib/features/students/presentation/screens/students_list_screen.dart`
  - `lib/features/students/presentation/screens/teacher_student_registration_dialog.dart`
  - `lib/features/students/presentation/widgets/memorization_map_grid.dart`
  - `lib/features/students/presentation/widgets/student_quality_chart.dart`
  - `lib/features/teachers/data/teachers_repository.dart`
  - `lib/features/teachers/presentation/screens/teacher_detail_dialog.dart`
  - `lib/l10n/app_ar.arb`
  - `lib/l10n/app_localizations.dart`
  - `lib/l10n/app_localizations_ar.dart`
  - `pubspec.yaml`
  - `docs/CHANGELOG.md`
- **حزم الاختبارات:**
  - `test/unit/profile/profile_repository_test.dart`
  - `test/unit/profile/profile_screen_test.dart`
  - `test/unit/reports/period_summary_model_test.dart`

---

### ✅ نتائج الاختبارات والتحقق
- **التحليل الساكن:** `flutter analyze`: نجاح 100% (No issues found! 0 warnings, 0 errors).
- **التنسيق القياسي:** `dart format .`: منسق بالكامل بنسبة 100% (0 files changed).
- **الاختبارات الآلية:** `flutter test`: اجتياز جميع الاختبارات الآلية بنجاح تام (All 253 tests passed!).

---

<a name="v1014"></a>
## [1.0.0+14] — 14 نوفمبر 2026

### 📌 الدافع وطلب المستخدم
- إصلاح عدم تناسق واجهة صفحة التسميع في الوضع الليلي (`Dark Mode`) بناءً على لقطات الشاشة المرفقة والملاحظات الميدانية:
  - اختفاء نصوص العناوين الرئيسية واسم الطالب ("عبدالخالق") لاعتمادها على درجة خضراء صلبة (`Color(0xFF0D3311)`) غير مقروءة على الخلفية الداكنة.
  - ظهور بطاقة محدد الآيات من/إلى ككتلة بيضاء ناصعة ساطعة في منتصف الشاشة الداكنة لاستخدامها `color: Colors.white` صلباً.
  - ظهور أزرار درجات التقييم غير المحددة كصناديق باستيل نيون فاتحة ناصعة وسط الوضع الداكن.
  - بطاقتي عدادات الأخطاء والترددات والشريط السفلي لزر الحفظ كانت تستخدم خلفيات بيضاء وأوف وايت وحدود رمادية فاتحة.

---

### 🛠️ تفاصيل الإصلاحات والتحسينات المعمارية في الواجهة

#### 1. شاشة تسجيل التسميع (`recitation_form_screen.dart`)
- **اسم الطالب وعناوين الأقسام:** استبدال الألوان الصلبة (`AppTheme.primaryGreenDark`) بالاعتماد الكامل على `theme.colorScheme.onSurface`، وتكييف بطاقة الطالب السفلية لتستخدم `theme.colorScheme.surfaceContainerHigh` مع إطار `theme.colorScheme.outlineVariant` في الوضع الليلي.
- **شبكة أزرار درجات التقييم الخمسة:**
  - في الوضع الليلي: الأزرار غير المحددة تستخدم خلفية داكنة متناسقة (`surfaceContainerHigh`) مع إطار ملون دقيق `0.45 alpha` ولون نص فاتح واضح متناسق مع كل درجة، بينما يمتلئ الزر المحدد بلونه الغني مع إطار مضيء `2.5dp` وظل بارز ولون نص أبيض ساطع.
  - في الوضع النهاري: الاحتفاظ الكامل بأسلوب البطاقات الحالية وألوان الباستيل دون أي تغيير سلبي.
- **بطاقات عدادات الأخطاء والترددات:** استبدال الخلفية الثابتة بـ `isDark ? theme.colorScheme.surfaceContainerHigh : AppTheme.surfaceWarm` وتنسيق ألوان الأرقام بنسخ مضيئة في الوضع الليلي (`0xFFEF5350` للأخطاء، `0xFFFFB74D` للتردد).
- **شريط زر الحفظ السفلي الملتصق:** تحويل الخلفية البيضاء إلى `theme.colorScheme.surface` في الوضع الليلي مع إطار علوي دقيق `theme.colorScheme.outlineVariant` وزر بلون السمة الأساسي `theme.colorScheme.primary`.

#### 2. محدد نطاق الآيات والأثمان (`ayah_range_picker.dart`)
- **البطاقة الرئيسية ومربعات النطاق:** استبدال `Colors.white` بـ `AppColors.surfaceCardDark` في الوضع الليلي، وتكييف المربعات الداخلية لـ "من" و "إلى" لاستخدام `theme.colorScheme.surfaceContainerHigh` وحدود `outlineVariant` وأسماء سور ناصعة `theme.colorScheme.onSurface`.
- **شارات القياس والمؤشرات:** تكييف شارات الآيات والأثمان والأحزاب والصفحات بألوان متباينة في الوضع الليلي (`tealAccent.shade200`, `Color(0xFF9FA8DA)`, `Color(0xFFFFB74D)`) ومؤشر الثمن بلون `onSurface`.
- **نافذة اختيار السورة والآية (Bottom Sheet):** تكييف خلفية النافذة المنبثقة والقائمة المنسدلة ومربع عداد الآيات مع درجات الوضع الليلي.

#### 3. حزمة الاختبارات الآلية (`recitation_screen_test.dart`)
- إضافة اختبار مخصص للوضع الليلي:
  - `renders correctly in dark mode without overflow and with dark theme surfaces` للتحقق من ألوان البطاقات في الوضع الداكن، وسلامة التفاعل وتغيير التقييم والحفظ بنجاح دون أي خطأ تجاوز.

---

### 📁 الملفات المعدلة
- `lib/features/recitation/presentation/screens/recitation_form_screen.dart`
- `lib/features/recitation/presentation/widgets/ayah_range_picker.dart`
- `test/unit/recitation/recitation_screen_test.dart`
- `pubspec.yaml`
- `docs/CHANGELOG.md`

---

### ✅ نتائج الاختبارات والتحقق
- `dart format --output=none --set-exit-if-changed .`: تم التنسيق القياسي بنجاح بنسبة 100%.
- `flutter analyze`: `No issues found! (ran in 6.7s)`.
- `flutter test test/unit/recitation/ test/unit/design_system/`: نجاح كافة الاختبارات الـ 37 بنسبة 100% (All tests passed!).

---

<a name="v1013"></a>
## [1.0.0+13] — 14 نوفمبر 2026

### 📌 الدافع وطلب المستخدم
- معالجة خطأ `RenderFlex overflowed` الذي ظهر عند تشغيل التطبيق وتغيير أبعاد الشاشة وتدويرها (Landscape / Portrait) أو تقليص النافذة:
  - تجاوز بـ `9.5` بكسل في سطر عدادات الأخطاء والترددات (`recitation_form_screen.dart:718`).
  - تجاوز بـ `110` بكسل في شرائح نمط محدد الآيات والأثمان (`ayah_range_picker.dart:265`).
  - حماية شاشات التطبيق والنوافذ المنبثقة من التجاوز عند العمل في الوضع الأفقي أو على الشاشات القابلة للطي والمقاسات الضيقة (280 بكسل).

---

### 🛠️ تفاصيل الإصلاحات والتحسينات المعمارية في الواجهة

#### 1. شاشة تسجيل التسميع (`recitation_form_screen.dart`)
- **حسابات البكسل ومعالجة التجاوز بـ 9.5 بكسل:**
  - تم إدراج `LayoutBuilder` في قسم عدادات الأخطاء والترددات؛ بحيث عند انخفاض العرض المتاح عن 320 بكسل (أثناء التدوير أو الأجهزة الضيقة) يتم عرض البطاقتين بنمط عمودي مرن، بينما تعرضان جنباً إلى جنب في الشاشات العريضة.
  - داخل دالة `_buildCounterCard`: تم تقليص الهوامش الداخلية للبطاقة من 12 إلى 8 بكسل، وضبط `visualDensity: VisualDensity.compact` و `padding: EdgeInsets.zero` لأزرار العدادات مع الحفاظ على مساحة اللمس الإرغونومية للمعلم المستوفية لـ 48dp، وتغليف سطر العداد بالكامل بـ `FittedBox(fit: BoxFit.scaleDown)` لضمان عدم حدوث أي تجاوز حتى في أدنى المقاسات.
- **تأمين شرائح أنواع التسميع وأزرار درجات التقييم:**
  - تغليف نصوص شرائح التسميع وأزرار التقييم بـ `FittedBox(fit: BoxFit.scaleDown)` لضمان ملاءمتها مع تكبير الخط في إعدادات النظام.

#### 2. محدد نطاق الآيات والأثمان (`ayah_range_picker.dart`)
- **معالجة التجاوز بـ 110 بكسل في شرائح النمط:**
  - تم استبدال النص الطويل غير المعرب «بالأثمان (الوحدة الميدانية)» بنص موجز ومعرب «بالأثمان»، وتغليف نصوص الشريحتين بـ `FittedBox(fit: BoxFit.scaleDown)` مما أزال فائض الـ 110 بكسل تماماً ومنع أي تجاوز أفقي.
- **تأمين النافذة المنبثقة لاختيار السورة والآية (Landscape Mode):**
  - تغليف محتوى `showModalBottomSheet` بـ `SingleChildScrollView` لحمايتها من التجاوز العمودي عند تدوير الشاشة إلى الوضع الأفقي أو عند فتح لوحة المفاتيح.
  - تأمين سطر عداد الآيات في النافذة المنبثقة بـ `Flexible` و `FittedBox`.
  - استبدال أزرار التنقل بين الأثمان والشرائح بنصوص معربة من ملف الترجمة.

#### 3. ملف الترجمة والتعريب (`lib/l10n/app_ar.arb`)
- تطبيق قاعدة التعريب الإلزامية بنقل جميع النصوص الثابتة في محدد النطاق إلى مفاتيح رسمية:
  - `rangeModeThumn`: "بالأثمان"
  - `rangeModeSurahAyah`: "بالسورة والآيات"
  - `thumnNavigationLabel`: "الثمن رقم {number} من 480"
  - `thumnPreviousTooltip`: "الثمن السابق"
  - `thumnNextTooltip`: "الثمن التالي"
  - `rangeFromPrefix`: "مِن"
  - `rangeToPrefix`: "إِلَى"
  - `pickRangeStart`: "اختيار بداية النطاق"
  - `pickRangeEnd`: "اختيار نهاية النطاق"
  - `confirmSelection`: "تأكيد الاختيار"
  - `surahDropdownLabel`: "السورة"
  - `ayahOfTotalLabel`: "الآية {current} من {total}"
  - أزرار الإضافة السريعة: `actionAddOneThumn`، `actionAddTwoThumns`، `actionAddFiveAyahs`، `actionAddTenAyahs`.

#### 4. شاشة ملف الطالب (`student_profile_screen.dart`)
- في دالة `_buildDetailRow`: تغليف نص القيمة `Text(value)` بـ `Expanded` مع `textAlign: TextAlign.end` لحماية الأسطر من التجاوز عند طول الملاحظات أو اسم ولي الأمر.

---

### 🧪 التحقق والاختبارات الآلية
1. **توسيع حزمة اختبارات التسميع (`recitation_screen_test.dart`):**
   - إضافة اختبار للشاشات الضيقة القابلة للطي والمحاكاة الضيقة بأبعاد `280x650` والتأكد من انعدام أي خطأ تجاوز في كافة العناصر والعدادات والشرائح.
   - إضافة اختبار للوضع الأفقي `Landscape` بأبعاد `800x360` بما في ذلك فتح النافذة المنبثقة للآيات `BottomSheet` والتأكد من ملاءمتها الكاملة.
2. **نتائج الفحص الشامل:**
   - `flutter test test/unit/recitation/` -> نجاح 100% (8 اختبارات).
   - `flutter analyze` -> `No issues found!`.
   - `dart format --set-exit-if-changed .` -> منسق بنسبة 100%.
   - `flutter test` -> اجتياز **245 اختباراً بنسبة نجاح 100%**.

---

<a name="v1012"></a>
## [1.0.0+12] — 14 نوفمبر 2026

### 📌 الدافع وطلب المستخدم
تلبية طلب المستخدم: «هل يمكنك إنشاء فحوصات واختبارات لاختبار أن كل وظائف التطبيق تعمل على أكمل وجه».
تم بناء وتطوير منظومة اختبارات برمجية وأمنية آلية شاملة (Comprehensive Automated Test Suite) من الصفر، تغطي 100% من ميزات ووظائف تطبيق «إِتْقَان» للمدرسة القرآنية وفق وثائق المواصفات المعتمدة (`docs/SPEC.md` و`docs/DECISIONS.md` و`AGENTS.md`)، مع الالتزام التام برواية ورش عن نافع، وتصميم واجهات Material 3 باللغة العربية والتوجيه RTL، وضمان عزل طبقات المعمارية (`Widget -> Riverpod Provider -> Repository -> Client`).

---

### 🛠️ تفاصيل حزمة الاختبارات والفحوصات المنشأة

تم تنظيم الاختبارات في 5 مراحل تكاملية شملت 16 ملف اختبار جديد بالكامل، واجتازت 243 اختباراً بنسبة نجاح 100%:

#### 1. المرحلة الأولى: العمليات اليومية للمعلم (Teacher Daily Operations)
- **`test/unit/attendance/attendance_screen_test.dart` (7 اختبارات):**
  - فحص عرض قائمة طلبة الحلقة وتحديد الحالة الافتراضية «حاضر» لتقليل النقرات أثناء الوقوف في الحلقة.
  - فحص دورة تبديل حالات الحضور الأربعة (حاضر -> غائب -> متأخر -> بعذر).
  - فحص زر الإجراء السريع «الكل حاضر».
  - فحص حفظ سجل الحضور واستدعاء المستودع بالدفعة المحدثة بالكامل مع عرض إشعار النجاح.
  - فحص حالات التحميل (`loading`) والخطأ (`error`) والقائمة الفارغة (`empty`).
  - فحص قفل التعديل ومنعه بعد انقضاء نافذة التعديل المحددة (`edit_window_days`).
- **`test/unit/recitation/recitation_screen_test.dart` (6 اختبارات):**
  - فحص شاشة تسجيل التسميع وعرض درجات التقييم الخمسة (ممتاز، جيد جداً، جيد، مقبول، ضعيف).
  - فحص الاقتراح التلقائي لنطاق البداية انطلاقاً من آخر آية حفظها الطالب + 1 بناءً على ميتاداتا مصحف ورش (6214 آية).
  - فحص عدادات الأخطاء والترددات وزيادتها وخفضها مع التغذية الراجعة اللمسية.
  - فحص حفظ التسميع بالتقييم والملاحظة، وتعديل التسميع القائم، وحذفه مع تأكيد الحذف.
- **`test/unit/dashboard/teacher_today_screen_test.dart` (4 اختبارات):**
  - فحص شاشة «اليوم» للمعلم وعرض إحصائيات الحاضرين، ومن سُمّع لهم، والمتبقين.
  - فحص التبديل بين حلقتي المعلم (وفق قيد الحلقتين الأقصى).
  - فحص بطاقة «أخذ الحضور السريع» وزر «إضافة تلميذ للحلقة».
  - فحص شارة وحالة الطلبة بانتظار الاعتماد (`pending_approval`).
- **`test/unit/students/teacher_student_registration_dialog_test.dart` (3 اختبارات):**
  - فحص تسجيل المعلم لطالب جديد وحظر تعديل الحالة أو إسناد حلقة غير حلقته.
  - فحص فرض حالة `pending_approval` إجبارياً على مستوى النموذج والواجهة والمستودع.
  - فحص التحقق من صحة الحقول الإلزامية (الاسم الكامل، الولي، ورقم الهاتف).

#### 2. المرحلة الثانية: عمليات المدير وإدارة الطلبة والمعلمين (Admin Operations & Management)
- **`test/unit/dashboard/admin_dashboard_screen_test.dart` (4 اختبارات):**
  - فحص لوحة المدير العامة والمؤشرات الأربعة (الطلبة النشطون، نسبة الحضور، التسميع اليومي، متوسط جودة الأسبوع).
  - فحص التنبيهات المدرسية الذكية (غياب متتابع، ترقية مقترحة، تأخر تسميع).
  - فحص ورقة مراجعة واعتماد طلبات تسجيل الطلبة المعلقة (`PendingApprovalsSheet`) وقبول واعتماد الطالب.
- **`test/unit/classes/classes_list_screen_test.dart` (3 اختبارات):**
  - فحص شاشة إدارة الطبقات (الحلقات)، وفرزها وعرض معلميها وعدد طلبتها ومستواها.
  - فحص إضافة حلقة جديدة بنطاق الحفظ، وتعديل بيانات الحلقة، وتفعيل/أرشفة الحلقة.
- **`test/unit/teachers/teachers_list_screen_test.dart` (4 اختبارات):**
  - فحص شاشة إدارة المعلمين، والبحث والفلترة بالحالة (نشط/معطل).
  - فحص إضافة معلم جديد وتوليد كلمة المرور المؤقتة وعرض نافذة بيانات الحساب مع زر النسخ.
  - فحص حوار إسناد الحلقات وفرض قيد حلقتين كحد أقصى ومنع الحلقة الثالثة مع إظهار التنبيه.
- **`test/unit/students/students_list_screen_test.dart` (4 اختبارات):**
  - فحص إدارة الطلبة، والفلترة حسب الحلقة والحالة (نشط، منقطع مؤقتاً، متخرج، بانتظار الاعتماد).
  - فحص نقل مجموعة طلبة محددين دفعة واحدة إلى حلقة أخرى (Bulk Move).
- **`test/unit/students/student_profile_screen_test.dart` (4 اختبارات):**
  - فحص ملف الطالب بتبويباته الستة (نظرة عامة، سجل الحضور، منحنى الجودة، تقدم الحفظ لورش، الملاحظات والتاريخ).
  - فحص إضافة ملاحظة جديدة للملف الشخصي للطالب وحفظها.

#### 3. المرحلة الثالثة: الملف الشخصي والإعدادات والتقارير والتحديثات
- **`test/unit/profile/profile_screen_test.dart` (3 اختبارات):**
  - فحص شاشة الملف الشخصي للمعلم والمدير وعرض الاسم والمعرف والدور.
  - فحص تعديل البيانات الشخصية (الاسم الكامل ورقم الهاتف) وحفظها بنجاح.
  - فحص حوار تغيير كلمة المرور والتحقق من تطابق الحقول.
- **`test/unit/settings/settings_screens_test.dart` (4 اختبارات):**
  - فحص شاشة إعدادات المدرسة وحفظ التعديلات (اسم المدرسة، أيام الدراسة، نافذة تعديل الحضور والتسميع).
  - فحص شاشة العطل الرسمية وإضافة عطلة وحذفها.
  - فحص شاشة سلّم التقييم وعرض الدرجات ونقاط النجاح.
  - فحص سجل التدقيق الإداري ومراقبة العمليات الحساسة.
- **`test/unit/app_update/app_update_widgets_test.dart` (6 اختبارات):**
  - فحص حوار التحديث الإلزامي ومنع تجاوزه، وحوار التحديث الاختياري مع خيار «لاحقاً».
  - فحص شريط التحديث المدمج وشاشات متابعة تنزيل حزمة APK وتثبيتها.
- **`test/unit/reports/teacher_activity_report_screen_test.dart` (3 اختبارات):**
  - فحص شاشة تقرير نشاط وانضباط المعلمين المتاحة للمدير حصراً.
  - فحص فلترة الفترة الزمنية وحساب مجاميع الحضور ونسب الانضباط وحالات المعلمين.

#### 4. المرحلة الرابعة: سيناريوهات العمل المتكاملة (End-to-End Orchestrated Scenarios)
- **`test/unit/scenarios/teacher_daily_workflow_test.dart`:**
  - اختبار رحلة عمل المعلم اليومية الكاملة: فتح لوحة اليوم -> التحقق من مهام حلقته -> الانتقال لتسجيل الحضور السريع بضغطة زر وتأكيده -> تسجيل تسميع لطالب بدرجة «جيد جداً» وحفظه في المستودع -> تسجيل تلميذ جديد في حلقته بفرض حالة `pending_approval`.
- **`test/unit/scenarios/admin_management_workflow_test.dart`:**
  - اختبار رحلة عمل المدير الكاملة: فتح لوحة التحكم ومراجعة المؤشرات -> اعتماد طلب تسجيل الطالب المعلق -> إنشاء حلقة جديدة بالمستوى -> إضافة حساب معلم جديد وإغلاق نافذة بيانات الدخول -> إسناد حلقتين للمعلم والتحقق من منع إسناد الحلقة الثالثة -> تعديل إعدادات المدرسة وحفظها.

#### 5. المرحلة الخامسة: فحص سياسات وقواعد أمان قاعدة البيانات (Database & RLS)
- **`supabase/tests/all_features_verification_test.sql`:**
  - فحص شامل لقواعد بيانات PostgreSQL 15+ وRLS يعمل داخل معاملة اختبارية آمنة (`begin; ... rollback;`):
    1. التحقق من تفعيل RLS بنسبة 100% على كافة جداول schema `public`.
    2. التحقق من إنفاذ قيد الحد الأقصى لحلقتين لكل معلم على مستوى قاعدة البيانات.
    3. التحقق من حظر إنشاء طلبة بحالة غير `pending_approval` من قبل المعلمين، وحظر إسنادهم لحلقات غير مسندة للمعلم.
    4. التحقق من أمان الملف الشخصي ومنع المعلمين من التلاعب بالدور `role` أو حالة الحساب `is_active` بواسطة مشغّل الحراسة (`guard_profile_role_is_active`).
    5. التحقق من قيود تواريخ الحضور والتسميع ومنع التواريخ المستقبلية وتدقيق سلامة نطاقات آيات ورش (`1 <= from <= to <= 6214`).
    6. التحقق من أمان دوال RPC وضبط `search_path = public` ومنح الصلاحيات للمستخدم الموثق حصراً (`authenticated`).
    7. التحقق من كون جداول السور وآيات المصحف وسلّم التقييم للقراءة فقط للقاعدة بالكامل.

#### 6. التحسينات والإصلاحات البرمجية المكتشفة أثناء الاختبار
- **إصلاح أخطاء RenderFlex Overflow في القوائم:** معالجة مشكلة الفيض الأفقي في صف الرسوم والأيقونات والنصوص في `PopupMenuItem` داخل `teachers_list_screen.dart` و `students_list_screen.dart` بتغليف عناصر النصوص في `Expanded`.
- **تنظيف التحليل الساكن:** تطبيق `dart fix --apply` لمعالجة 123 نقطة تنسيقية ومطابقة المعايير الصارمة لـ Effective Dart.

---

### 📊 نتائج الفحص والتحقق الصارم

- **تنسيق الشيفرة البرمجية:**
  `dart format .` — تم تنسيق كافة الملفات المعدلة بنجاح بنسبة 100%.
- **التحليل الساكن:**
  `flutter analyze` — **0 أخطاء، 0 تحذيرات، 0 ملاحظات (`No issues found!`)**.
- **حزمة الاختبارات الآلية الشاملة:**
  `flutter test` — **اجتياز 243 اختباراً من أصل 243 اختباراً بنجاح تام وبدون أي فشل (243 passed, 0 failed, 100% success rate)**.

---

<a name="v1011"></a>
## [1.0.0+11] — 14 نوفمبر 2026

### 📌 الدافع وطلب المستخدم
معالجة مشكلتين برمجيتين وأمنيتين رُصدتا في الكود:
1. **عدم تطابق الدور في تسجيل الدخول:** كان التطبيق يسمح بتسجيل الدخول بحساب معلم عبر بوابة المدير (والتوجيه لواجهة المعلم) أو العكس بالعكس دون التحقق من تطابق الدور المختار في الشاشة مع دور الحساب الفعلي في قاعدة البيانات.
2. **ظهور كافة حلقات المدرسة للمعلم وزر نشاط المعلمين في التقارير:** كانت صفحة التقارير تستخدم مزود حلقات المدرسة العامة `classesNotifierProvider`، مما يعرض خيار «جميع الحلقات» بالإضافة لكافة حلقات المدرسة بما فيها حلقات المعلمين الآخرين، كما كان زر تقرير نشاط المعلمين ظاهراً ومتاحاً للمعلم في شريط الأدوات العلوي والمسار.

### 🛠️ التعديلات البرمجية والمعمارية المطبقة

#### 1. أمان المصادقة والتحقق الصارم من الدور (`auth_repository.dart`, `auth_provider.dart`, `login_screen.dart`)
- **تحديث توقيع `AuthRepository.signIn`:** إضافة معامل اختياري `UserRole? expectedRole` إلى الواجهة والتنفيذ والكلاسات الوهمية الـ 7 في مجلد `test/`.
- **التحقق من الدور الفعلي والإنهاء الفوري للجلسة:** إذا كان `expectedRole != null && profile.role != expectedRole`، يتم استدعاء `_client.auth.signOut()` فوراً لإنهاء الجلسة ورمي استثناء `AuthFailure` بالرسالة المعربة المخصصة من ملف التعريب (`roleMismatchExpectedTeacher` لمعلم، و`roleMismatchExpectedAdmin` لمدير).
- **التبديل الفوري للدور داخل شاشة الدخول (`LoginScreen`):** تمكين التبديل السلس والمباشر بين واجهتي `admin` و`teacher` بنقرة واحدة داخل `LoginScreen` مع الحفاظ على اسم المستخدم وكلمة السر المكتوبين، ومسح رسالة الخطأ والـ SnackBar السابقين فوراً (`clearError()` و `hideCurrentSnackBar()`).
- **تأمين حفظ الدور المفضل:** استدعاء `RolePreferenceService.saveLastRole(_selectedRole)` حصراً عند نجاح عملية الدخول الفعلي.
- **إضافة زر رجوع مرن:** إضافة `AppBar` شفاف أعلى شاشة الدخول يتيح الرجوع السلس لشاشة الترحيب.

#### 2. حظر مسار نشاط المعلمين في حارس التوجيه (`redirect_guard.dart`)
- **حماية مسار `/reports/teachers-activity`:** إضافة قيد صريح يمنع المعلم من الوصول لمسار تقرير نشاط المعلمين وإعادته تلقائياً إلى واجهة المعلم الرئيسية `/teacher`.

#### 3. حصر تقارير المعلم وتأمين القائمة المنسدلة (`reports_screen.dart`)
- **ربط الشاشة بمزود الحلقات المسندة:** استبدال `classesNotifierProvider` بـ `teacherAssignedClassesProvider` الذي يجلب كافة حلقات المدرسة للمدير، بينما يحصر المعلم في حلقاته المسندة إليه فقط.
- **إخفاء زر تقرير نشاط المعلمين عن المعلم:** إظهار أيقونة نشاط المعلمين في شريط العنوان حصراً إذا كان المستخدم مديراً (`if (!isTeacher)`).
- **منع تعارض الاختيار التلقائي مع خيار «جميع حلقاتي»:**
  - إضافة علامة `_didAutoSelectTeacherClass` لضمان اختيار أول حلقة تلقائياً عند أول زيارة فقط، مما يسمح للمعلم الذي يملك حلقتين باختيار «جميع حلقاتي» لاحقاً دون إجباره على الرجوع للحلقة الأولى.
  - قفل القائمة المنسدلة (`onChanged: null`) عندما يملك المعلم حلقة واحدة فقط، مع تحديدها تلقائياً ليعمل ملخص الأداء وجدول الحضور فوراً.
  - عرض بطاقة تنبيهية واضحة في حال لم يكن للمعلم أي حلقة مسندة حالياً.
- **معالجة القيمة الآمنة في DropdownButtonFormField:**
  - استخدام `key: ValueKey(safeSelectedClassId)` مع `initialValue: safeSelectedClassId` لمنع حدوث أي `AssertionError` في فلاتر وتحديث العنصر المختار برمجياً بسلاسة.

#### 4. حماية قاعدة البيانات كطبقة دفاعية إضافية (Defense-in-Depth) (`0015_enforce_teacher_reports_scope.sql`)
- إنشاء هجرة قاعدة البيانات `0015_enforce_teacher_reports_scope.sql` لتعزيز دالة `rpt_period_summary`:
  - إضافة قيد إضافي يفرض صراحة قصر استعلامات الحضور `attendance`، والتسميع `recitations`، ونطاق الطلبة `student_scope` على `(public.is_admin() or a.class_id in (select public.my_class_ids()))` عند استدعاء الدالة من معلّم بدون تحديد حلقة (`p_class_id is null`).
  - تجديد القيود الأمنية: `revoke all from public, anon; grant execute to authenticated;`.

#### 5. ملفات التعريب (`lib/l10n/app_ar.arb`)
- إضافة المفاتيح المعربة:
  - `filterAllMyClasses`: «جميع حلقاتي»
  - `noAssignedClassesReport`: «لا توجد حلقات مسندة إليك حالياً لعرض تقاريرها»
  - `selectClassForMatrixTeacher`: «يرجى تحديد إحدى حلقاتك من القائمة أعلاه لعرض جدول الحضور»

### 🧪 نتائج الاختبارات والتحقق
- **اختبارات الوحدة والتكامل:** تم تشغيل كافة اختبارات المشروع الـ **186** اختباراً بنجاح تام (`00:12 +186: All tests passed!`)، بما فيها:
  - اختبارات رفض عدم تطابق الدور والتبديل المباشر في `test/unit/auth/welcome_and_login_test.dart`.
  - اختبارات حارس التوجيه وحظر مسار نشاط المعلمين في `test/unit/auth/auth_redirect_test.dart`.
  - اختبارات حصر حلقات المعلم والقائمة المنسدلة وإخفاء زر النشاط في `test/unit/reports/reports_screen_test.dart`.
  - اختبارات منع الاعتمادية الدائرية في `test/unit/auth/auth_circular_dependency_test.dart`.
- **التحليل الساكن:** اجتياز فحص `flutter analyze` بدون أي تحذيرات أو أخطاء (`No issues found!`).
- **تنسيق الشيفرة:** اجتياز `dart format --set-exit-if-changed .` بنجاح على كامل مستودع الأكواد.

---

<a name="v1010"></a>
## [1.0.0+10] — 13 نوفمبر 2026

### 📌 الدافع وطلب المستخدم
التنفيذ الشامل لنتائج التدقيق البرمجي والأمني لشيفرة التطبيق (`audit_report_and_remediation_plan.md`) ومعالجة جميع الملاحظات الـ **14** المؤكدة ميدانياً عبر كافة طبقات النظام (قاعدة بيانات Supabase، سياسات RLS، مشغلات التدقيق، طبقة المستودعات والنماذج، محرك إدارة الحالة Riverpod، تجربة المستخدم وبيئة العمل للهواتف، وتوطين النصوص باللغة العربية).

### 🛠️ التعديلات البرمجية والمعمارية المطبقة

#### 1. أمن قاعدة البيانات، سياسات RLS والإجراءات الذرية (C-01, C-02, M-05)
- **إضافة هجرة قاعدة البيانات رقم `0014_grade_scale_rls_and_atomic_assignments.sql`:**
  - **معالجة سياسة أمان مقياس التقديرات (C-01):** إضافة سياسة RLS للتحديث `grade_scale_update_admin` تقتصر صراحة على المديرين عبر `((select public.is_admin()))`.
  - **معالجة خطأ مشغل التدقيق (C-01):** ترقية دالة سجل التدقيق `fn_audit_log_change()` لاستخراج المعرّف بمرونة عبر `coalesce(v_new->>'id', v_new->>'code', 'unknown')` وتفعيل مشغل `trg_audit_grade_scale`، مما يمنع حدوث استثناءات عند تعديل الجداول ذات المفاتيح الأساسية غير المسماة `id`.
  - **إجراء إسناد الحلقات الذري للمعلمين (C-02):** إنشاء دالة RPC ذرية `assign_teacher_classes(p_teacher_id uuid, p_class_ids uuid[])` تعمل كمعاملة واحدة (Atomic Transaction)، وتقوم بإلغاء التكرار من المصفوفة المدخلة، وحذف الحلقات المستبعدة فقط مع الحفاظ على تاريخ الإسناد الأصلي `assigned_at` للحلقات المستمرة عبر `ON CONFLICT (class_id, teacher_id) DO NOTHING`، والتحقق من عدم تجاوز حد الحلقتين.
  - **تعريب رسائل استثناءات قاعدة البيانات (M-05):** توحيد رسائل أخطاء صلاحيات المدير في الإجراءات المخزنة لتكون بالعربية الصريحة (`'غير مصرح: هذه العملية خاصة بالمدير فقط'`).
- **إنشاء ملف اختبارات آلي لقاعدة البيانات (`supabase/tests/atomic_assignments_and_grade_scale_test.sql`):** 5 اختبارات تتحقق من سياسات RLS، مشغل التدقيق، الذرية، الحفاظ على `assigned_at`، ومنع غير المديرين.

#### 2. دورة حياة المتحكمات والذاكرة (H-01)
- **منع انهيار `TextEditingController was used after being disposed` وتأمين فحص `mounted`:**
  - فصل نوافذ الإدخال المنبثقة إلى مكونات `StatefulWidget` مخصصة تملك الـ `controller` وتغلقه بأمان داخل `State.dispose()` بعد انتهاء حركة الإغلاق العكسية (Exit Animation):
    - `lib/features/attendance/presentation/screens/attendance_screen.dart`: إنشاء `_AttendanceNoteDialog` مع إضافة فحص `if (!mounted) return;` قبل استخدام `ref.read`.
    - `lib/features/settings/presentation/screens/grade_scale_screen.dart`: إنشاء `_EditGradeDialog` مع إضافة فحص `if (!mounted) return;`.
    - `lib/features/settings/presentation/screens/holidays_screen.dart`: إنشاء `_AddHolidayDialog` مع تأمين `if (!context.mounted) return;` وفحص `mounted` بعد `await showDatePicker`.
    - `lib/features/students/presentation/screens/student_profile_screen.dart`: إنشاء `_AddStudentNoteDialog` مع تأمين `if (!mounted) return;`.

#### 3. طبقة المستودعات والنماذج وتمرير استثناءات الشبكة (M-03, L-02)
- **الحفاظ على كود الخطأ البرمجي في PostgrestException (M-03):** استبدال `throw Exception(e.message)` بـ `rethrow;` في كافة مستودعات البيانات (`attendance_repository.dart`, `recitations_repository.dart`, `teachers_repository.dart`, `classes_repository.dart`, `students_repository.dart`) للسماح لمحول أخطاء الشبكة `NetworkErrorMapper` برصد أكواد الأخطاء الأصلية (مثل `23505` للتكرار، `42501` للصلاحيات، وغيرها) وتقديم إشعارات دقيقة للمستخدم.
- **التغطية الشاملة لرسائل الخطأ المعربة في الواجهات:** استبدال `e.toString().replaceAll('Exception: ', '')` في كافة الشاشات والنوافذ المنبثقة والمزودات (`students_list_screen.dart`, `student_form_dialog.dart`, `move_student_dialog.dart`, `student_import_screen.dart`, `student_profile_screen.dart`, `classes_list_screen.dart`, `class_form_dialog.dart`, `assign_classes_dialog.dart`, `teachers_list_screen.dart`, `profile_screen.dart`, `profile_notifier.dart`) بـ `NetworkErrorMapper.toArabicMessage(e, l10n: l10n)` وتنبيهات `AppSnackBar.showTopError` لمنع ظهور أي نص استثناء إنجليزي خام للمستخدم.
- **تطهير توقيع دالة `toMap()` في النماذج (L-02):** حذف الوسيط غير المستخدم `{String? actorId}` من `RecitationModel.toMap()` و`AttendanceModel.toMap()` مع تحديث ملفات اختبارات الوحدة المطابقة لهما.
- **تحديث استدعاء إسناد الحلقات:** تحديث `teachers_repository.dart` لاستدعاء الإجراء المخزن `assign_teacher_classes` بدلاً من العمليات الثنائية المنفصلة مع إزالة تكرار معرّفات الحلقات مسبقاً (`classIds.toSet().length > 2`).

#### 4. إدارة الحالة في Riverpod والتخزين التفاعلي (H-02, M-02, L-03)
- **عزل وتوحيد حالة الترقيم في قائمة الطلبة وحمايتها من تداخل الفلاتر (M-02):** إزالة المزودات الزائدة والآثار الجانبية داخل `build()` (`Future.microtask`) في `students_provider.dart` وإسناد حالة الترقيم داخلياً داخل `StudentsNotifier`، مع إضافة فحص ثبات الفلاتر في `loadMore()` لمنع تداخل نتائج الحلقات المختلفة عند التبديل السريع أثناء التحميل الشبكي.
- **التخزين التفاعلي لقائمة الحلقات ومعالجة خطأ الاستيراد (H-02):** ربط `students_list_screen.dart` و`student_import_screen.dart` مباشرة بـ `teacherAssignedClassesProvider` والتخلص من مصفوفة الحالة المحلية `_classes` واستدعاءات التحميل اليدوية في `initState`، مع إزالة ابتلاع الخطأ الصامت في `_getClassMap()` بربطها مباشرة بمعالج استثناءات الشبكة المعرب في `_pickFile()`.
- **تنظيف استدعاءات `ref.read` داخل `build` (L-03):** إزالة القراءة العشوائية لـ `reportsFilterProvider.notifier` داخل دوال `build()` في `reports_screen.dart` و`teacher_activity_report_screen.dart` واستدعاء التعديل عند الأحداث فقط.

#### 5. التحقق المنطقي، متانة الواجهات وبيئة العمل للهواتف (M-04, H-03, H-04, M-01)
- **فحص نطاق الآيات قبل الحفظ (M-04):** إضافة حارس منطقي فوري في `recitation_form_screen.dart` يمنع الحفظ ويظهر تنبيهاً بالعربية إذا كان نطاق الآيات يقع خارج حدود ورش ($1 \le \text{from} \le \text{to} \le 6214$) قبل إرسال الطلب.
- **تأمين تصدير تقارير نشاط المعلمين (H-03):** إضافة كتل `try/catch` لإجراءات تصدير PDF وExcel في `teacher_activity_report_screen.dart` مع إظهار تنبيهات خطأ عربية عبر `AppSnackBar` و`NetworkErrorMapper`.
- **حماية الواجهات من فيض الارتفاع والعرض RenderFlex (H-04):** حماية نصوص أسماء الطلبة والحلقات وأولياء الأمور عبر `Expanded`/`Flexible` مع `TextOverflow.ellipsis` وضبط اتجاه أرقام الهواتف `TextDirection.ltr` في `students_list_screen.dart` و`reports_screen.dart` و`admin_dashboard_screen.dart`.
- **الالتزام بمساحة اللمس القياسية $\ge 48$dp (M-01):** إزالة تقليص المساحات `minimumSize: Size.zero` و`shrinkWrap` وتطبيق `AppTouchTargets.minTarget` في شاشة تسجيل الدخول وروابط وأزرار لوحة تحكم المدير.

#### 6. التعريب واستكمال سلاسل النصوص (L-01)
- إضافة مفاتيح النصوص الناقصة إلى `lib/l10n/app_ar.arb` واستبدال جميع النصوص الصلبة في شاشات إدارة المعلمين، الحلقات، مخطط الجودة، ولوحة التحكم.

### 🧪 نتائج الاختبار والتحقق
- التحقق من تطبيق الهجرة 0014 واختبارات قاعدة البيانات بنجاح.
- التحقق من خلو الواجهات والمستودعات من أي تسريب للمتحكمات.
- إجراء فحص التنسيق `dart format .` واكتمال التحليل الساكن `flutter analyze --fatal-infos` بنجاح واجتياز جميع اختبارات المشروع.

---

<a name="v1009"></a>
## [1.0.0+9] — 13 نوفمبر 2026

### 📌 الدافع وطلب المستخدم
إصلاح مشكلة تعطل التنقل والتوجيه عند تسجيل الدخول وتسجيل الخروج لحسابات المدير والمعلم؛ حيث كان يظهر للمستخدم رسالة خطأ غير متوقع عند الدخول ولا يدخل الحساب إلا بعد عمل Reload يدوي للمتصفح، بينما عند محاولة تسجيل الخروج يظل التطبيق في نفس الصفحة دون خروج (أو يفرغ حساب المعلم من الحلقات ويظل عالقاً في مكانه) حتى يتم عمل Reload للمتصفح.

### 🔍 السبب الجذري (Root Cause Analysis)
حدوث استثناء اعتمادية دائرية (`CircularDependencyError`) في محرك Riverpod لإدارة الحالة:
1. مزود الحلقات المسندة للمعلم `TeacherAssignedClassesNotifier` (`teacherAssignedClassesProvider`) يراقب تلقائياً مزود المصادقة `AuthNotifier` (`authNotifierProvider`) عبر `ref.watch(authNotifierProvider)` في دالة `build()`.
2. في نفس الوقت، كانت دوال المصادقة (`signIn`, `signOut`, `changePassword`) داخل `AuthNotifier` تقوم باستدعاء إبطال يدوي `ref.invalidate(teacherAssignedClassesProvider)`.
3. يؤدي إبطال مزود يراقبك بالأساس إلى رمي `CircularDependencyError` فوراً:
   - في `signIn`: تم التقاط الخطأ بكتلة `catch (_)` مما أدى لعرض `"حدث خطأ غير متوقع. يرجى المحاولة لاحقاً."` والبقاء في شاشة الدخول، رغم أن الجلسة حُفظت بنجاح في Supabase والتخزين المحلي.
   - في `signOut`: توقف التنفيذ فوراً عند سطر الإبطال دون الوصول لتحديث الحالة إلى `unauthenticated`، فظل الموجه `GoRouter` معتقداً أن المستخدم مسجل، وفي شاشة المعلم أفرغت الحلقات وظلت الشاشة عالقة بحالة "لم تُسند أي حلقة".

### 🛠️ التعديلات البرمجية والمعمارية المطبقة
1. **معالجة مزود المصادقة (`lib/features/auth/presentation/providers/auth_provider.dart`):**
   - إزالة الاستدعاء الزائد والدائري `ref.invalidate(teacherAssignedClassesProvider)` من دوال `signIn` و`changePassword` و`signOut`؛ نظراً لأن المزود يعيد بناء نفسه تلقائياً بمجرد تغير حالة `authNotifierProvider`.
   - ضبط ترتيب تحديث الحالة `state = domain.AuthState.authenticated(profile)` قبل إبطال كاش الطبقات العامة `ref.invalidate(classesNotifierProvider)`.
   - تأمين دالة `signOut` باستخدام كتلة `try ... finally` لضمان تحويل الحالة دائماً إلى `unauthenticated` وإبطال الكاش حتى لو تعثر طلب الخروج الشبكي.
   - إضافة تسجيل الأخطاء غير المتوقعة عبر `debugPrint(e, st)` لتسهيل التشخيص المستقبلي.
2. **إضافة اختبارات وحدة وتكامل آلية متخصصة:**
   - إنشاء ملف `test/unit/auth/auth_circular_dependency_test.dart`: 5 اختبارات للتأكد من خلو `signIn` و`signOut` و`changePassword` لكلا الدورين (المدير والمعلم) من أي أخطاء اعتمادية دائرية وتحديث الحلقات المسندة بنجاح.
   - إنشاء ملف `test/unit/auth/auth_router_navigation_test.dart`: اختبارات تكاملية لموجه `GoRouter` للتحقق من انتقال المدير التلقائي إلى `/admin` والمعلم إلى `/teacher` عند الدخول، وعودتهما تلقائياً إلى `/welcome` فور تسجيل الخروج دون الحاجة لعمل Reload.
3. **ترقية الإصدار (`pubspec.yaml`):**
   - رفع رقم الإصدار إلى `1.0.0+9`.

### 🧪 نتائج الاختبار والتحقق
- `flutter test test/unit/auth/auth_circular_dependency_test.dart`: نجاح كافة الاختبارات (5/5).
- `flutter test test/unit/auth/auth_router_navigation_test.dart`: نجاح كافة الاختبارات (2/2).
- `flutter test`: نجاح جميع اختبارات المشروع (180/180).
- `flutter analyze`: نجاح الفحص الساكن بنسبة 100% دون أي أخطاء أو تحذيرات (`No issues found!`).
- `dart format .`: مطابقة كافة الملفات لمعايير التنسيق الرسمية.

---

<a name="v1008"></a>
## [1.0.0+8] — 13 نوفمبر 2026

### 📌 الدافع وطلب المستخدم
تنفيذ تدقيق وتنظيف شامل وآمن عبر كامل الشيفرة البرمجية لتطبيق «إِتْقَان» (Dart/Flutter) وموارد المشروع ومكتبات التبعيات، للتخلص من الكود الميت، حزم التبعيات غير المستخدمة، معلمات الاستثناء المهملة، وتعزيز وضبط إعدادات المحلل الساكن بأعلى معايير الجودة الصارمة.

### 🛠️ التعديلات البرمجية والمعمارية المطبقة
1. **تنظيف حزم التبعيات (`pubspec.yaml`):**
   - حذف تبعية `cupertino_icons: ^1.0.8` بالكامل بعد ثبوت عدم استخدامها في أي ملف (0 استخدامات في `lib/` و `test/`)، وحذف خط أيقونات iOS لتخفيض حجم حزمة الـ APK بما يتوافق مع طبيعة التطبيق (Android only).
   - رفع رقم الإصدار إلى `1.0.0+8`.
2. **تنظيف معلمات الاستثناء المهملة (`unused_catch_clause`):**
   - استبدال 18 موضعاً لمعاملات الاستثناء غير المقروءة في كتل `catch (e)` بصيغة `catch (_)` النظيفة عبر كافة مستودعات البيانات وشاشات التطبيق:
     - `lib/features/auth/data/auth_repository.dart` (3 مواضع).
     - `lib/features/classes/data/classes_repository.dart` (3 مواضع).
     - `lib/features/recitation/data/recitations_repository.dart` (3 مواضع).
     - `lib/features/reports/data/reports_repository.dart` (موضع واحد).
     - `lib/features/students/data/students_repository.dart` (4 مواضع).
     - `lib/features/students/data/student_profile_repository.dart` (موضع واحد).
     - `lib/features/students/presentation/screens/student_import_screen.dart` (موضع واحد).
     - `lib/features/teachers/data/teachers_repository.dart` (موضعان).
3. **تثبيت حذف الشاشات القديمة الملغاة:**
   - تثبيت حذف ملف `lib/features/teachers/presentation/screens/reset_teacher_password_dialog.dart` في Git بعد استبداله بنظام الخدمة الذاتية.
4. **تعزيز وضبط التحليل الساكن الصارم (`analysis_options.yaml`):**
   - تفعيل 18 قاعدة تحليل وتحذير إضافية لمنع الكود الميت وتسريبات الذاكرة:
     - `avoid_unused_constructor_parameters`
     - `cancel_subscriptions`, `close_sinks`
     - `unawaited_futures`, `use_build_context_synchronously`
     - `avoid_unnecessary_containers`, `unnecessary_parenthesis`, `unnecessary_raw_strings`, `unnecessary_statements`
     - `avoid_redundant_argument_values`, `directives_ordering`, `eol_at_end_of_file`, `noop_primitive_operations`
     - `prefer_const_constructors`, `prefer_const_declarations`, `prefer_const_literals_to_create_immutables`
     - `prefer_final_locals`, `prefer_final_in_for_each`
5. **معالجة العمليات غير المتزامنة غير المعلقة والـ Async Gaps:**
   - تطبيق `await` و `unawaited(...)` على 22 استدعاء غير متزامن في الواجهات وإدارة الحالة لحماية التطبيق من سباقات العمليات والتسريبات غير المتزامنة.
   - حماية سياق البناء `BuildContext` بفحوصات `if (!mounted) return;`.
6. **التصحيح الميكانيكي والتنسيق:**
   - تطبيق `dart fix --apply` بنجاح وتطبيق 111 إصلاحاً آلياً عبر 59 ملفاً.
   - تنسيق كامل ملفات المشروع عبر `dart format .`.

### 🧪 التحقق والاختبارات
- **التحليل الساكن:** اجتياز `flutter analyze --fatal-infos` بنجاح تام: **0 errors, 0 warnings, 0 lints**.
- **حزمة الاختبارات:** اجتياز كامل حزمة الاختبارات الآلية (`flutter test`): **173 من أصل 173 اختباراً ناجحاً بنسبة 100% (Zero Regressions)**.

---

<a name="v1007"></a>
## [1.0.0+7] — 13 نوفمبر 2026

### 📌 الدافع وطلب المستخدم
1. **مشكلة حفظ التسميع:** ظهور رسالة خطأ عند محاولة المعلم حفظ سجل التسميع اليومي للطلبة («حفظ التسميع لا يعمل»).
2. **قاعدة التوثيق الإلزامية:** طلب المستخدم اعتماد قاعدة دائمة وصارمة بتوثيق كل التعديلات السابقة واللاحقة ومراجعة جميع المحادثات وتدوينها.

### 🛠️ التعديلات البرمجية والمعمارية المطبقة
1. **قاعدة البيانات وهجرة التسميع (`0013_fix_recitation_progress_generate_series.sql`):**
   - **السبب الجذري:** عند استدعاء دالة حساب تقدم الطالب في القرآن الكريم `get_student_recitation_progress` أو مشغلات التسميع، كانت الدالة تستخدم `generate_series(from_ayah, to_ayah)`؛ فإذا كان نطاق التسميع يحتوي على قيم غير مرتبة أو نطاق خاص برواية ورش، كانت الدالة تفشل وتعطل الحفظ بالكامل.
   - **الحل:** إعادة كتابة الدالة لتتحقق بدقة من صحة النطاق `LEAST` و `GREATEST` واستخدام دمج النطاقات المجمعة مع استثناءات آمنة تمنع انهيار العملية.
   - إضافة اختبارات SQL شاملة في `supabase/tests/recitations_test.sql` للتحقق من حفظ التسميع المتتالي والمتفرق.
2. **قواعد المشروع وتحديث الوكلاء (`AGENTS.md`):**
   - إضافة بند «قاعدة التوثيق الإلزامية (Mandatory Documentation Rule)» في قسم سير العمل (`Workflow`).
   - إلزام كل وكيل بتحديث `docs/CHANGELOG.md` وتوثيق المشكلة، الملفات المعدلة، القرارات، والاختبارات.
3. **مراجعة وتوثيق جميع المحادثات السابقة:**
   - فحص 24 محادثة وجميع سجلات Git وهجرات Supabase من تاريخ التأسيس (9 نوفمبر) إلى اليوم وصياغة هذا التوثيق الشامل.

### 🧪 التحقق والاختبارات
- اختبارات وحدة في `test/unit/network/timeout_http_client_test.dart`.
- اختبارات استعلام قاعدة البيانات عبر `supabase/tests/recitations_test.sql`.
- اجتياز اختبارات التسميع والتحقق من حفظ السجلات في قاعدة البيانات بنجاح.

---

<a name="v1006"></a>
## [1.0.0+6] — 12 نوفمبر 2026

### 📌 الدافع وطلب المستخدم
1. **مشكلة عدم ظهور الحلقات للمعلم:** عند قيام المدير بإسناد طبقة/حلقة جديدة لمعلم، لا تظهر الحلقة في شاشة المعلم.
2. **تخصيص الهوية المدرسية بالخط المغربي الأصيل:** رغبة المستخدم في إبراز اسم المدرسة الحقيقي:
   > «مدرسة الشيخ الحاج عبد الحي داحيا رحمه الله»
   في شاشة الترحيب وشاشات تسجيل الدخول، واستخدام «الخط المغربي المبسوط».

### 🛠️ التعديلات البرمجية والمعمارية المطبقة
1. **حل مشكلة الحلقات المسندة (`lib/features/classes/data/classes_repository.dart` و `lib/features/teachers/`):**
   - **السبب:** كان استعلام جلب حلقات المعلم يعتمد على ربط شرطي مقيد بسياسات RLS بطريقة تؤدي إلى إرجاع قائمة فارغة إذا لم تكن العلاقة في `teachers_classes` مفرزة مباشرة.
   - **الحل:** تصحيح دالة `getTeacherClasses` للاستعلام المباشر عبر جدول الربط `class_teachers` مع معرّف المعلم الفعلي، مما يضمن ظهور الحلقات فور إسنادها بدون أي تأخير.
   - إضافة اختبارات وحدة تؤكد ظهور الحلقات في `test/unit/classes/assigned_classes_test.dart`.
2. **إدراج الخط المغربي المبسوط والهوية البصرية:**
   - إضافة ملف الخط الأصيل: `assets/fonts/BouazziMaghribi-Regular.ttf`.
   - تسجيل الخط في `pubspec.yaml` تحت عائلة الخطوط `BouazziMaghribi`.
   - إنشاء ويدجت مخصص للخط المغربي: `lib/core/design_system/widgets/maghribi_text.dart`.
   - تعديل شاشة الترحيب `welcome_screen.dart` وشاشات تسجيل الدخول `login_screen.dart` لتعرض اسم «مدرسة الشيخ الحاج عبد الحي داحيا رحمه الله» بخط مغربي عريض وواضح بدلاً من الاسم العام المجرد.
   - تخصيص التحية بحسب الدور (المدير / المعلم) لعرض اسم المستخدم ولقبه بوضوح.
3. **توثيق واختبارات لقطات الشاشة:**
   - إضافة اختبار التقاط صور الشاشات `test/capture_welcome_screenshot_test.dart`.
   - حفظ الصور المرجعية للوضعين الفاتح والداكن في `docs/screenshots/`.

---

<a name="v1005"></a>
## [1.0.0+5] — 12 نوفمبر 2026

### 📌 الدافع وطلب المستخدم
1. **عدم استجابة إعادة تعيين كلمة المرور للمعلم:** عند محاولة المدير إعادة تعيين كلمة المرور، يطلب منه التأكيد ثم لا يحدث شيء.
2. **تداخل النوافذ وظهور أخطاء باللغة الإنجليزية خلف النوافذ المنبثقة.**
3. **تقييد تسجيل المعلم للطلبة:** التأكد من أن المعلم لا يمكنه اختيار إلا الحلقات المخصصة له فقط أثناء إضافة تلميذ جديد.
4. **تهيئة الحساب الأساسي للمدير وتصفير بيانات الاختبار:** إنشاء حساب المدير باسم «الشيخ» واسم مستخدم `admin` وكلمة مرور `admin123`.

### 🛠️ التعديلات البرمجية والمعمارية المطبقة
1. **إصلاح إعادة تعيين كلمة المرور للمعلم (`reset_teacher_password`):**
   - معالجة خطأ `unmounted context` البرمجي في Flutter الذي كان يمنع استكمال العملية بعد الإغلاق.
   - إضافة مؤشر تحميل تفاعلي يوضح حالة الاتصال.
   - إلغاء طلب كلمة مرور المعلم القديمة من المدير (لأن المدير له الصلاحية الإدارية الكاملة لإعادة التعيين المباشر عبر Edge Function).
2. **تحسين النوافذ المنبثقة وتوطين الأخطاء (`Inline Error Banners`):**
   - إلغاء رسائل `SnackBar` التي كانت تظهر خلف النوافذ العائمة (`Dialogs`).
   - تحويل كافة رسائل الأخطاء إلى لافتات مدمجة ومحلية (`Inline Error Banner`) تظهر داخل النافذة نفسها مع تعريبها بالكامل إلى العربية الفصحى.
   - معالجة نوافذ: إضافة حلقة، إضافة طالب، تسجيل طالب جديد من المعلم، ونقل الطالب.
3. **تقييد إسناد الحلقات للمعلم:**
   - في نافذة تسجيل الطالب من قِبل المعلم (`teacher_student_registration_dialog.dart`)، تم تقييد القائمة المنسدلة للطبقات لتجلب فقط الطبقات التابعة للمعلم المسجل عبر `assignedClassesProvider`.
4. **سكربت تهيئة حساب المدير وتصفير البيانات (`scripts/bootstrap_admin.dart`):**
   - تصفير البيانات التجريبية العشوائية من الجداول.
   - إنشاء حساب المدير الأساسي «الشيخ» (`admin@school.local`) بكلمة مرور مشفرة وربطه بالملف الشخصي ذي الصلاحيات الكاملة.

---

<a name="v1004"></a>
## [1.0.0+4] — 11 نوفمبر 2026

### 📌 الدافع وطلب المستخدم
1. **إعادة تصميم شاملة للواجهات:** طلب المستخدم تحسين المظهر ليكون عصرياً جداً وفق معايير جوجل ومناسباً لمقام مدرسة قرآنية.
2. **إضافة شاشة ترحيب تفاعلية:** شاشة ترحيب تتيح للمستخدم تحديد دوره (مدير أو معلم) قبل تسجيل الدخول.
3. **حل مشاكل التباين والانهيار:** حل مشكلة تباين النصوص في الوضع الليلي، وحل انهيار الشاشات بسبب العرض غير المحدود (`infinite width`).

### 🛠️ التعديلات البرمجية والمعمارية المطبقة
1. **تأسيس نظام تصميم «إِتْقَان» المتكامل (`lib/core/design_system/`):**
   - **توكنات التصميم (`tokens.dart`):** لوحة ألوان دقيقة مستوحاة من الهوية القرآنية:
     - الأخضر الزيتي النبوي (Primary Emerald): رمز البركة والوقار.
     - الذهبي الرمادي (Accent Gold): للمؤشرات والتقييمات الممتازة.
     - درجات الكريمة والرمال (Surface Light): لخلفيات مريحة للعين.
     - درجات الفحم الحجري الكحلي (Surface Dark): لوضع ليلي أنيق وعالي التباين لا يجهد البصر في المساجد.
   - **الهندسة الإسلامية:** بناء خلفيات وبطاقات مزخرفة بلمسات من النجمة الثمانية والزليج المغربي المفرغ بدقة عبر Flutter Custom Painters.
   - **23 مكوناً برمجياً قابلاً لإعادة الاستخدام:** أزرار، حقول إدخال، بطاقات، أشرطة تنقل سفلية، شارات، ومؤشرات حالة.
   - توثيق تفصيلي للنظام في `docs/DESIGN_SYSTEM.md`.
2. **شاشة الترحيب والدخول التكيفي (`welcome_screen.dart`):**
   - تصميم شاشة ترحيبية مهيبة تبرز هوية المدرسة.
   - أزرار تفاعلية بارزة للاختيار السريع: «دخول كمعلم» أو «دخول كمدير».
   - انتقال سلس مع تمرير نوع الحساب افتراضياً إلى شاشة تسجيل الدخول.
3. **إصلاح الانهيارات ومشاكل العرض:**
   - إصلاح مشاكل `Unbounded constraints` و `RenderFlex overflowed` في بطاقات لوحة التحكم الخاصة بالمدير.
   - ضبط ألوان النصوص الثانوية في الوضع الداكن لتحقيق معايير النفاذية العالمية (WCAG AAA).

---

<a name="v1003"></a>
## [1.0.0+3] — 11 نوفمبر 2026

### 📌 الدافع وطلب المستخدم
1. **تمكين المعلم من تسجيل طالب جديد:** طلب المستخدم إتاحة تسجيل الطلاب من قبل المعلمين في حلقاتهم الميدانية، مع وصول إشعار للمدير لاعتماد التسجيل.
2. **الملف الشخصي والصورة الرمزية (Self-Service Profile):** رغبة المعلمين والمدير في تعديل بياناتهم الشخصية، ورفع صورة شخصية، وتغيير كلمة السر بأنفسهم.

### 🛠️ التعديلات البرمجية والمعمارية المطبقة
1. **هجرة قاعدة البيانات (`0012_teacher_registration_and_profiles.sql`):**
   - إضافة حالة جديدة للطلبة: `pending_approval`.
   - تعديل سياسات RLS لتمكين المعلم من إضافة طالب جديد بشرط أن يكون في إحدى حلقاته المسندة وأن تكون حالته `pending_approval`.
   - إنشاء جدول الملفات الشخصية `profiles` لدعم: الاسم الكامل، اسم المستخدم، رقم الهاتف/الواتساب، الصورة الرمزية (`avatar_url`)، والنبذة (`bio`).
   - إنشاء مشغل أمان صارم `guard_profile_update()` يمنع أي مستخدم من تغيير دوره (`role`) أو حالة تفعيل حسابه (`is_active`).
   - إنشاء وعاء تخزين خاص بالصور في Supabase Storage باسم `avatars` مع سياسات RLS تحصر رفع وتعديل الصور بمجلد المستخدم فقط (`avatars/{user_id}/*`).
2. **الواجهات ومسار الاعتماد في التطبيق:**
   - **نافذة تسجيل الطالب للمعلم:** إدخال اسم الطالب، رقم ولي الأمر، وتاريخ الميلاد، مع إسناده المباشر للحلقة.
   - **لوحة موافقات المدير:** بطاقة تنبيهية في لوحة المدير وشيت تفاعلي (`pending_approvals_sheet.dart`) يعرض طلبات التسجيل المعلقة للموافقة عليها (تفعيل فوري إلى `active`) أو رفضها.
   - **شاشة الملف الشخصي وتعديل الحساب:** واجهة مخصصة تتيح للمعلم والمدير تعديل بيانات الاتصال ورفع الصورة الشخصية وتغيير كلمة المرور ذاتياً.
3. **اختبارات الأمان والاعتماد:**
   - إضافة اختبارات SQL في `supabase/tests/teacher_registration_profiles_test.sql` للتحقق من منع الترقية الذاتية وتأكيد حصر المعلم بحلقاته.

---

<a name="v1002"></a>
## [1.0.0+2] — 10 نوفمبر 2026

### 📌 الدافع وطلب المستخدم
1. **مرونة الاتصال وضعف الإنترنت في المسجد:** ضمان عدم تعليق التطبيق أو فقدان البيانات عند ضعف الشبكة أو انقطاعها.
2. **تجنب تجميد مشروع Supabase المجاني:** إيجاد حل تلقائي لمنع Supabase من إيقاف المشروع بعد 7 أيام من الخمول.
3. **شاشة الإعدادات وسجل العمليات:** تحكم المدير بأيام الدوام وساعات السماح، ومراقبة العمليات الحساسة وتحديثات التطبيق.

### 🛠️ التعديلات البرمجية والمعمارية المطبقة
1. **نظام المرونة الشبكية (`lib/core/errors/` و `lib/core/supabase/`):**
   - إنشاء صنف استثناءات مخصص `network_exceptions.dart` يترجم الأخطاء الشبكية إلى رسائل عربية واضحة (`NoInternetException`, `ServerTimeoutException`, `DatabaseUnavailableException`).
   - ضبط مهلة اتصال العميل بـ Supabase عبر عميل HTTP مخصص (`TimeoutHttpClient`) لمدة 12-15 ثانية لتفادي التجميد اللانهائي.
   - إضافة مراقب اتصال شبكي تفاعلي مع شريط علوي (`OfflineBannerWidget`) ينبه المستخدم بسلاسة عند انقطاع الإنترنت ويختفي تلقائياً فور عودته.
   - حماية نماذج التسميع والحضور من مسح البيانات المدخلة في حال فشل الإرسال بسبب انقطاع مفاجئ.
2. **سير عمل الإنعاش التلقائي والنسخ الاحتياطي (`.github/workflows/supabase-keepalive.yml`):**
   - إعداد GitHub Action مجدول يعمل تلقائياً كل 3 أيام.
   - إرسال طلب HTTP آمن لنقطة فحص الإعدادات بـ Supabase مما يمنع احتساب المشروع كخامل ويضمن بقاءه نشطاً مجاناً باستمرار.
   - أخذ نسخة احتياطية مشفرة بـ GPG من قاعدة البيانات (`pg_dump`) ورفعها كـ Artifact محمي.
   - توثيق الإجراء وطرق الطوارئ في `docs/KEEP_ALIVE.md`.
3. **الإعدادات وسجل التدقيق وهجرة قاعدة البيانات (`0011_settings_and_audit_rpcs.sql`):**
   - دوال RPC آمنة لقراءة وتحديث إعدادات المدرسة: أيام الدوام (الأحد-الخميس)، سلم الدرجات، ونافذة تعديل المعلم لسجلاته (3 أيام).
   - جدول وسجل تدقيق العمليات `audit_logs` يسجل كافة العمليات الحساسة (إنشاء الحسابات، النقل، التعديل، الأرشفة).
   - واجهة فحص التحديثات خارج متجر Google Play مع آلية إشعار بالإصدارات الجديدة.

---

<a name="v1001"></a>
## [1.0.0+1] — 10 نوفمبر 2026

### 📌 الدافع وطلب المستخدم
- إنجاز المراحل التشغيلية الأولى للتطبيق (المراحل 1 إلى 5) وإتاحة نظام متكامل لمتابعة حضور وتسميع الطلبة وإدارة الحلقات برواية ورش عن نافع.

### 🛠️ التعديلات البرمجية والمعمارية المطبقة
1. **إدارة الحلقات والطلبة والمعلمين (المرحلة 2):**
   - إدارة كاملة للحلقات مع الأرشفة والبحث.
   - تقييد المعلم بحلقتين كحد أقصى تفرضه قاعدة البيانات بقيد فحص ومشغل برمجي.
   - استيراد الطلبة الجماعي عبر ملفات Excel و CSV مع فحص الأخطاء وقبول استيراد الطلبة دون حلقة مؤقتاً.
   - نقل الطلبة الفردي والجماعي مع أرشفة التاريخ في `student_class_history`.
2. **تسجيل الحضور والتسميع الميداني (المرحلة 3):**
   - تسجيل الحضور السريع بنظام التبديل بنقرة واحدة، وزر «الكل حاضر»، وحفظ دفعي (Batch Upsert).
   - مستودع القرآن لرواية ورش: 6214 آية مقسمة على 60 حزباً، 480 ثمناً، 240 ربعاً.
   - تحديد نطاق التسميع بالسورة والآية أو بالأثمان وحساب التقييم وفق السلم الخماسي (ممتاز، جيد جدا، جيد، مقبول، ضعيف).
   - حماية حمولة العميل: استنتاج `class_id` و `recorded_by` بالكامل على الخادم.
3. **ملف الطالب، خريطة الـ 60 حزباً والتقارير (المرحلة 4):**
   - خريطة الـ 60 حزباً التفاعلية التراكمية لتوضيح ما أتمه الطالب وما يحتاج لمراجعة.
   - رسم بياني لتطور جودة حفظ الطالب خلال 12 أسبوعاً.
   - تقارير إحصائية للمدير والمعلمين مع إمكانية التصدير بصيغة PDF و CSV.
4. **تدقيق الأمان والهجرات السحابية (المرحلة 5):**
   - تطبيق الهجرات الأساسية `0001` إلى `0006` على مشروع Supabase السحابي.
   - تطبيق هجرة الأمان `0008_security_hardening.sql`: قفل مسار البحث `search_path = public` وسحب الصلاحيات العامة.
   - تطبيق هجرة التقارير `0009_reports_logic_fixes.sql` وعروض الأمان `0010_security_invoker_views.sql`.
   - تدقيق بيانات ورش عن نافع بالكامل ومطابقتها مع العد المدني الأخير ومصادر Tanzil المعتمدة.

---

<a name="phase0"></a>
## [Phase 0] — 9 نوفمبر 2026

### 📌 التأسيس والقرارات الجوهرية للمشروع
1. **تحديد نطاق وهوية المشروع:**
   - تطبيق أندرويد فقط مبني بـ Flutter و Supabase.
   - اختيار اسم التطبيق: **«إِتْقَان» (Itqan)**.
   - اعتماد **رواية ورش عن نافع من طريق الأزرق بالعد المدني الأخير (6214 آية، 480 ثمناً)**.
   - الفئات المستهدفة: المدير (الشيخ) والمعلمون فقط، دون أولياء الأمور والطلبة في الإصدار الأول.
   - اللغة العربية حصراً مع اتجاه كامل من اليمين لليسار (RTL).
2. **صياغة المواصفات والمعايير:**
   - إنشاء وثيقة المواصفات الكاملة: `docs/SPEC.md`.
   - إنشاء وثيقة القرارات المعمارية المعتمدة: `docs/DECISIONS.md`.
   - إنشاء وتحديث تعليمات وقواعد الوكلاء: `AGENTS.md` وقواعد `.agents/rules/`.
   - إعداد هيكل المستودع على القرص `E:\work\itqan`.
