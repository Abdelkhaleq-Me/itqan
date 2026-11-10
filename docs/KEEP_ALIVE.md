# آلية تنشيط Supabase ومنع التجميد والنسخ الاحتياطي (Keep-Alive & Backup Guide)

*تطبيق «إِتْقَان» للمدرسة القرآنية · نوفمبر 2026*

---

## 1. خلفية وأهمية التنشيط الدوري (Why Keep-Alive is Required)

تطبّق منصة **Supabase** في خطتها المجانية (Free Tier) سياسة إيقاف مؤقت للمشاريع (Project Pausing) إذا مرّت **7 أيام متتالية** دون تسجيل أي نشاط لواجهة البرمجة (REST / GraphQL API) أو تسجيل دخول إلى لوحة التحكم.

في بيئة المدارس القرآنية، تتوقف الدراسة خلال:
- العطل المدرسية والفصلية (15 يوماً).
- عطلة الصيف والأعياد.
- فترات التوقف الطارئة.

إذا تم تجميد المشروع، سيفشل التطبيق في فتح البيانات للمعلمين أو المدير عند العودة حتى يقوم المشرف بتسجيل الدخول يدوياً في لوحة Supabase وإلغاء التجميد (Unpause) الذي يستغرق بضع دقائق.

لتفادي ذلك نهائياً، يوفر المشروع **آليتين مجانيتين بالكامل**:
1. **GitHub Actions (موصى به):** ينشط المشروع كل 3 أيام ويأخذ نسخة احتياطية مشفرة بقوة AES-256.
2. **خدمات Web Ping السحابية (بديل سريع دون إعداد مستودع):** مثل cron-job.org أو UptimeRobot.

---

## 2. الطريقة الأولى: GitHub Actions المجدول والنسخ المشفر (الموصى بها)

يحتوي المشروع على سير عمل جاهز في المسار:
`.github/workflows/supabase-keepalive.yml`

### أ. جدول التشغيل
- يعمل تلقائياً كل 3 أيام عند الساعة 04:00 صباحاً بتوقيت غرينتش (`cron: '0 4 */3 * *'`).
- يدعم التشغيل اليدوي الفوري (`workflow_dispatch`) من تبويب **Actions** داخل GitHub.

### ب. خطوات سير العمل
1. **طلب التنشيط (Activity Ping):** يرسل طلب GET إلى جدول إعدادات المدرسة `/rest/v1/school_settings?select=id`، ويعيد HTTP 200 مما يسجل نشاطاً رسمياً لدى Supabase ويصفر عداد الخمول للـ 7 أيام.
2. **استخراج النسخة الاحتياطية:** يستخدم `pg_dump` لتصدير مخطط `public` بصيغة ثنائية مضغوطة (`--format=custom`).
3. **التشفير القوي بـ GPG:** يُشفّر الملف بنظام AES-256 بكلمة سر قوية خاصة بك.
4. **حفظ النسخة في GitHub Artifacts:** تُرفع النسخة المشفرة تلقائياً وتُحفظ لمدة 30 يوماً.

---

## 3. الأسرار المطلوبة في GitHub (Repository Secrets)

توجه إلى مستودع المشروع على GitHub ثم:
`Settings -> Secrets and variables -> Actions -> New repository secret`

أضف المتغيرات الأربعة التالية بدقة:

| اسم السر (Secret Name) | الوصف | مثال |
| :--- | :--- | :--- |
| `SUPABASE_URL` | رابط مشروع Supabase الخاص بك | `https://abcdefghijklm.supabase.co` |
| `SUPABASE_ANON_KEY` | المفتاح العام (Anon/Publishable Key) | `eyJhbGciOi...` |
| `SUPABASE_DB_URL` | رابط اتصال Postgres المباشر أو الـ Pooler | `postgres://postgres.xxx:[PASSWORD]@aws-0-eu-central-1.pooler.supabase.com:5432/postgres` |
| `BACKUP_PASSPHRASE` | كلمة سر معقدة لتشفير ملف النسخة الاحتياطية بـ GPG | `MyStrongPassphrase!2026#Quran` |

> [!TIP]
> **كيف تحصل على `SUPABASE_DB_URL`؟**
> 1. افتح لوحة تحكم المشروع في Supabase.
> 2. انتقل إلى `Project Settings` -> `Database`.
> 3. انزل إلى قسم `Connection string` واختر تبويب `URI`، ثم اختر `Session Pooler` (منفذ 5432) أو `Direct Connection`.
> 4. استبدل `[YOUR-PASSWORD]` بكلمة مرور قاعدة البيانات التي عينتها عند إنشاء المشروع.

---

## 4. كيفية استعادة النسخة الاحتياطية المشفرة (Restore Procedure)

عند الحاجة لاستعادة البيانات من نسخة محفوظة في GitHub Artifacts:

### الخطوة 1: تنزيل الملف وفك التشفير
قم بفك تشفير الملف باستخدام أداة GPG وكلمة السر `BACKUP_PASSPHRASE`:
```bash
gpg --decrypt --batch --passphrase "YOUR_BACKUP_PASSPHRASE" itqan_backup_20261110_040000.dump.gpg > itqan_backup.dump
```

### الخطوة 2: الاستعادة إلى قاعدة البيانات
باستخدام أداة `pg_restore`:
```bash
pg_restore \
  --clean \
  --if-exists \
  --no-owner \
  --no-privileges \
  --dbname="YOUR_SUPABASE_DB_URL" \
  itqan_backup.dump
```

---

## 5. الطريقة الثانية: بديل مجاني دون كود (Zero-Config Web Ping)

إذا لم ترغب في استخدام GitHub Actions أو أردت طبقة أمان إضافية موازية، يمكنك استخدام أي خدمة جدولة سحابية مجانية:

### الخيار أ: عبر [cron-job.org](https://cron-job.org) (مجاني 100%)
1. أنشئ حساباً مجانياً على [cron-job.org](https://cron-job.org).
2. أنشئ مهمة جديدة (`Create Cronjob`):
   - **Title:** `Itqan Supabase Keep-Alive`
   - **URL:** `https://<PROJECT-REF>.supabase.co/rest/v1/school_settings?select=id`
   - **Schedule:** كل 3 أيام (Every 3 days) أو يومياً.
   - **HTTP Headers:** أضف الترويسة التالية:
     - Header Name: `apikey`
     - Header Value: `<YOUR_SUPABASE_ANON_KEY>`
3. احفظ المهمة (`Create`). ستتولى الخدمة إرسال الطلب تلقائياً في الموعد المحدد.

### الخيار ب: عبر [UptimeRobot](https://uptimerobot.com)
1. أنشئ شاشة مراقبة جديدة (`Add New Monitor`):
   - **Monitor Type:** `HTTP(s)`
   - **Friendly Name:** `Itqan Keep Alive`
   - **URL (or IP):** `https://<PROJECT-REF>.supabase.co/rest/v1/school_settings?select=id`
   - **Monitoring Interval:** كل يوم أو كل بضع ساعات.
   - **Custom HTTP Headers:**
     - `apikey`: `<YOUR_SUPABASE_ANON_KEY>`
2. احفظ الشاشة.
