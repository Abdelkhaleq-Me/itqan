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
}
