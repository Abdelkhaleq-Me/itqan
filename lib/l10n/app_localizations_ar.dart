// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'إِتْقَان';

  @override
  String get appSubtitle => 'متابعة الحفظ — المدرسة القرآنية';

  @override
  String get loginTitle => 'تسجيل الدخول';

  @override
  String get loginSubtitle => 'أدخل اسم المستخدم وكلمة السر للمتابعة';

  @override
  String get usernameLabel => 'اسم المستخدم';

  @override
  String get usernameHint => 'مثال: ahmed';

  @override
  String get passwordLabel => 'كلمة السر';

  @override
  String get passwordHint => '••••••••';

  @override
  String get loginButton => 'تسجيل الدخول';

  @override
  String get loggingIn => 'جاري تسجيل الدخول...';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get loggingOut => 'جاري تسجيل الخروج...';

  @override
  String get changePasswordTitle => 'تغيير كلمة السر';

  @override
  String get changePasswordRequiredNotice =>
      'يجب تغيير كلمة السر المؤقتة قبل المتابعة واستخدام التطبيق لتأمين حسابك.';

  @override
  String get newPasswordLabel => 'كلمة السر الجديدة';

  @override
  String get newPasswordHint => '8 أحرف على الأقل';

  @override
  String get confirmPasswordLabel => 'تأكيد كلمة السر الجديدة';

  @override
  String get confirmPasswordHint => 'أعد إدخال كلمة السر';

  @override
  String get changePasswordButton => 'تحديث كلمة السر والمتابعة';

  @override
  String get updatingPassword => 'جاري تحديث كلمة السر...';

  @override
  String get passwordChangedSuccess => 'تم تغيير كلمة السر بنجاح';

  @override
  String get errorRequiredField => 'هذا الحقل مطلوب';

  @override
  String get errorPasswordTooShort => 'كلمة السر يجب ألا تقل عن 8 أحرف';

  @override
  String get errorPasswordsDoNotMatch => 'كلمتا السر غير متطابقتين';

  @override
  String get errorInvalidCredentials => 'اسم المستخدم أو كلمة السر غير صحيحة';

  @override
  String get errorAccountDisabled =>
      'هذا الحساب معطّل. يرجى مراجعة إدارة المدرسة.';

  @override
  String get errorConnection =>
      'تعذّر الاتصال بالخادم. يرجى التحقق من اتصال الإنترنت وإعادة المحاولة.';

  @override
  String get errorUnknown => 'حدث خطأ غير متوقع. يرجى المحاولة لاحقاً.';

  @override
  String get adminDashboardTitle => 'لوحة متابعة المدير';

  @override
  String get teacherTodayTitle => 'تسميع اليوم';

  @override
  String welcomeUser(String name) {
    return 'مرحباً، $name';
  }

  @override
  String get roleAdmin => 'المدير';

  @override
  String get roleTeacher => 'معلم';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get emptyStateMessage => 'لا توجد بيانات حالياً';

  @override
  String get classesManagement => 'إدارة الطبقات';

  @override
  String get addClass => 'إضافة طبقة';

  @override
  String get editClass => 'تعديل الطبقة';

  @override
  String get archiveClass => 'أرشفة الطبقة';

  @override
  String get restoreClass => 'استرجاع الطبقة';

  @override
  String get className => 'اسم الطبقة';

  @override
  String get classNameHint => 'مثال: حلقة الإمام نافع';

  @override
  String get levelOrder => 'ترتيب المستوى';

  @override
  String get levelOrderHint => '1، 2، 3...';

  @override
  String get classDescription => 'الوصف';

  @override
  String get classDescriptionHint => 'وصف مختصر لنطاق الحفظ أو الفئة العمرية';

  @override
  String get assignedTeachers => 'المعلمون المشرفون';

  @override
  String get noAssignedTeachers => 'لا يوجد معلم معين';

  @override
  String studentsCountLabel(int count) {
    return '$count طالب';
  }

  @override
  String get activeClasses => 'النشطة';

  @override
  String get allClasses => 'الكل';

  @override
  String get archivedClasses => 'المؤرشفة';

  @override
  String get searchClassHint => 'ابحث باسم الطبقة...';

  @override
  String get emptyClassesTitle => 'لا توجد طبقات مسجلة';

  @override
  String get emptyClassesSubtitle =>
      'لم يتم العثور على أي طبقات مطابقة للبحث أو الفلتر المختار.';

  @override
  String get confirmArchiveClassTitle => 'أرشفة الطبقة';

  @override
  String confirmArchiveClassMessage(String name) {
    return 'هل أنت متأكد من أرشفة طبقة \"$name\"؟ لن تظهر للمعلمين في التسميع اليومي.';
  }

  @override
  String get confirmRestoreClassTitle => 'استرجاع الطبقة';

  @override
  String confirmRestoreClassMessage(String name) {
    return 'هل تريد إعادة تفعيل طبقة \"$name\" لتصبح نشطة مجدداً؟';
  }

  @override
  String get save => 'حفظ';

  @override
  String get cancel => 'إلغاء';

  @override
  String get confirm => 'تأكيد';

  @override
  String get classSavedSuccess => 'تم حفظ بيانات الطبقة بنجاح';

  @override
  String get classArchivedSuccess => 'تمت أرشفة الطبقة بنجاح';

  @override
  String get classRestoredSuccess => 'تم استرجاع الطبقة بنجاح';
}
