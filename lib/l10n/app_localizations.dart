import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('ar')];

  /// اسم التطبيق
  ///
  /// In ar, this message translates to:
  /// **'إِتْقَان'**
  String get appName;

  /// وصف التطبيق المختصر
  ///
  /// In ar, this message translates to:
  /// **'متابعة الحفظ — المدرسة القرآنية'**
  String get appSubtitle;

  /// عنوان شاشة تسجيل الدخول
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get loginTitle;

  /// وصف فرعي في شاشة الدخول
  ///
  /// In ar, this message translates to:
  /// **'أدخل اسم المستخدم وكلمة السر للمتابعة'**
  String get loginSubtitle;

  /// تسمية حقل اسم المستخدم
  ///
  /// In ar, this message translates to:
  /// **'اسم المستخدم'**
  String get usernameLabel;

  /// تلميح حقل اسم المستخدم
  ///
  /// In ar, this message translates to:
  /// **'مثال: ahmed'**
  String get usernameHint;

  /// تسمية حقل كلمة السر
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر'**
  String get passwordLabel;

  /// تلميح حقل كلمة السر
  ///
  /// In ar, this message translates to:
  /// **'••••••••'**
  String get passwordHint;

  /// زر تسجيل الدخول
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get loginButton;

  /// نص أثناء تسجيل الدخول
  ///
  /// In ar, this message translates to:
  /// **'جاري تسجيل الدخول...'**
  String get loggingIn;

  /// زر تسجيل الخروج
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get logout;

  /// نص أثناء تسجيل الخروج
  ///
  /// In ar, this message translates to:
  /// **'جاري تسجيل الخروج...'**
  String get loggingOut;

  /// عنوان شاشة تغيير كلمة السر
  ///
  /// In ar, this message translates to:
  /// **'تغيير كلمة السر'**
  String get changePasswordTitle;

  /// تنبيه إجباري لتغيير كلمة السر
  ///
  /// In ar, this message translates to:
  /// **'يجب تغيير كلمة السر المؤقتة قبل المتابعة واستخدام التطبيق لتأمين حسابك.'**
  String get changePasswordRequiredNotice;

  /// تسمية حقل كلمة السر الجديدة
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر الجديدة'**
  String get newPasswordLabel;

  /// تلميح كلمة السر الجديدة
  ///
  /// In ar, this message translates to:
  /// **'8 أحرف على الأقل'**
  String get newPasswordHint;

  /// تسمية حقل تأكيد كلمة السر
  ///
  /// In ar, this message translates to:
  /// **'تأكيد كلمة السر الجديدة'**
  String get confirmPasswordLabel;

  /// تلميح تأكيد كلمة السر
  ///
  /// In ar, this message translates to:
  /// **'أعد إدخال كلمة السر'**
  String get confirmPasswordHint;

  /// زر تغيير كلمة السر
  ///
  /// In ar, this message translates to:
  /// **'تحديث كلمة السر والمتابعة'**
  String get changePasswordButton;

  /// نص أثناء تحديث كلمة السر
  ///
  /// In ar, this message translates to:
  /// **'جاري تحديث كلمة السر...'**
  String get updatingPassword;

  /// رسالة نجاح تغيير كلمة السر
  ///
  /// In ar, this message translates to:
  /// **'تم تغيير كلمة السر بنجاح'**
  String get passwordChangedSuccess;

  /// رسالة حقل مطلوب
  ///
  /// In ar, this message translates to:
  /// **'هذا الحقل مطلوب'**
  String get errorRequiredField;

  /// رسالة قصر كلمة السر
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر يجب ألا تقل عن 8 أحرف'**
  String get errorPasswordTooShort;

  /// رسالة عدم تطابق كلمتي السر
  ///
  /// In ar, this message translates to:
  /// **'كلمتا السر غير متطابقتين'**
  String get errorPasswordsDoNotMatch;

  /// رسالة بيانات الدخول غير صحيحة
  ///
  /// In ar, this message translates to:
  /// **'اسم المستخدم أو كلمة السر غير صحيحة'**
  String get errorInvalidCredentials;

  /// رسالة الحساب المعطل
  ///
  /// In ar, this message translates to:
  /// **'هذا الحساب معطّل. يرجى مراجعة إدارة المدرسة.'**
  String get errorAccountDisabled;

  /// رسالة خطأ الاتصال
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الاتصال بالخادم. يرجى التحقق من اتصال الإنترنت وإعادة المحاولة.'**
  String get errorConnection;

  /// رسالة انقطاع الاتصال بالإنترنت
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال بالإنترنت، يُرجى التحقق من الشبكة'**
  String get errorNoInternet;

  /// رسالة انتهاء مهلة الخادم
  ///
  /// In ar, this message translates to:
  /// **'استغرق الخادم وقتاً أطول من المعتاد للاستجابة، جارٍ إعادة المحاولة...'**
  String get errorServerTimeout;

  /// رسالة تعذر الوصول لقاعدة البيانات أو الخادم
  ///
  /// In ar, this message translates to:
  /// **'تعذر الوصول إلى الخادم، يُرجى المحاولة لاحقاً'**
  String get errorDatabaseUnavailable;

  /// رسالة توقف مشروع Supabase المجاني بسبب عدم النشاط
  ///
  /// In ar, this message translates to:
  /// **'قاعدة البيانات متوقفة مؤقتاً بسبب عدم النشاط لأكثر من 7 أيام. يرجى من المدير فتح لوحة Supabase والضغط على استئناف (Restore) لإعادة تفعيلها.'**
  String get errorProjectPaused;

  /// نص الشريط العلوي عند انقطاع الإنترنت
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال بالإنترنت (وضع عدم الاتصال)'**
  String get offlineBannerMessage;

  /// زر إعادة الإرسال الفوري
  ///
  /// In ar, this message translates to:
  /// **'إعادة الإرسال'**
  String get resendAction;

  /// زر إغلاق الإشعار
  ///
  /// In ar, this message translates to:
  /// **'إغلاق'**
  String get dismiss;

  /// رسالة خطأ عام
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ غير متوقع. يرجى المحاولة لاحقاً.'**
  String get errorUnknown;

  /// عنوان شاشة المدير
  ///
  /// In ar, this message translates to:
  /// **'لوحة متابعة المدير'**
  String get adminDashboardTitle;

  /// عنوان شاشة المعلم
  ///
  /// In ar, this message translates to:
  /// **'تسميع اليوم'**
  String get teacherTodayTitle;

  /// رسالة ترحيب بالمستخدم
  ///
  /// In ar, this message translates to:
  /// **'مرحباً، {name}'**
  String welcomeUser(String name);

  /// اسم دور المدير
  ///
  /// In ar, this message translates to:
  /// **'المدير'**
  String get roleAdmin;

  /// اسم دور المعلم
  ///
  /// In ar, this message translates to:
  /// **'معلم'**
  String get roleTeacher;

  /// زر إعادة المحاولة
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get retry;

  /// رسالة الحالة الفارغة
  ///
  /// In ar, this message translates to:
  /// **'لا توجد بيانات حالياً'**
  String get emptyStateMessage;

  /// عنوان شاشة إدارة الطبقات
  ///
  /// In ar, this message translates to:
  /// **'إدارة الطبقات'**
  String get classesManagement;

  /// زر إضافة طبقة جديدة
  ///
  /// In ar, this message translates to:
  /// **'إضافة طبقة'**
  String get addClass;

  /// زر تعديل بيانات الطبقة
  ///
  /// In ar, this message translates to:
  /// **'تعديل الطبقة'**
  String get editClass;

  /// زر أرشفة الطبقة
  ///
  /// In ar, this message translates to:
  /// **'أرشفة الطبقة'**
  String get archiveClass;

  /// زر استرجاع الطبقة المؤرشفة
  ///
  /// In ar, this message translates to:
  /// **'استرجاع الطبقة'**
  String get restoreClass;

  /// تسمية حقل اسم الطبقة
  ///
  /// In ar, this message translates to:
  /// **'اسم الطبقة'**
  String get className;

  /// تلميح اسم الطبقة
  ///
  /// In ar, this message translates to:
  /// **'مثال: حلقة الإمام نافع'**
  String get classNameHint;

  /// تسمية حقل ترتيب المستوى
  ///
  /// In ar, this message translates to:
  /// **'ترتيب المستوى'**
  String get levelOrder;

  /// تلميح حقل ترتيب المستوى
  ///
  /// In ar, this message translates to:
  /// **'1، 2، 3...'**
  String get levelOrderHint;

  /// تسمية حقل وصف الطبقة
  ///
  /// In ar, this message translates to:
  /// **'الوصف'**
  String get classDescription;

  /// تلميح حقل وصف الطبقة
  ///
  /// In ar, this message translates to:
  /// **'وصف مختصر لنطاق الحفظ أو الفئة العمرية'**
  String get classDescriptionHint;

  /// تسمية المعلمين المشرفين
  ///
  /// In ar, this message translates to:
  /// **'المعلمون المشرفون'**
  String get assignedTeachers;

  /// نص عند عدم تعيين أي معلم
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد معلم معين'**
  String get noAssignedTeachers;

  /// عدد الطلبة في الطبقة
  ///
  /// In ar, this message translates to:
  /// **'{count} طالب'**
  String studentsCountLabel(int count);

  /// فلتر الطبقات النشطة
  ///
  /// In ar, this message translates to:
  /// **'النشطة'**
  String get activeClasses;

  /// فلتر جميع الطبقات
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get allClasses;

  /// فلتر الطبقات المؤرشفة
  ///
  /// In ar, this message translates to:
  /// **'المؤرشفة'**
  String get archivedClasses;

  /// تلميح البحث في الطبقات
  ///
  /// In ar, this message translates to:
  /// **'ابحث باسم الطبقة...'**
  String get searchClassHint;

  /// عنوان الحالة الفارغة للطبقات
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طبقات مسجلة'**
  String get emptyClassesTitle;

  /// وصف الحالة الفارغة للطبقات
  ///
  /// In ar, this message translates to:
  /// **'لم يتم العثور على أي طبقات مطابقة للبحث أو الفلتر المختار.'**
  String get emptyClassesSubtitle;

  /// عنوان تأكيد أرشفة الطبقة
  ///
  /// In ar, this message translates to:
  /// **'أرشفة الطبقة'**
  String get confirmArchiveClassTitle;

  /// رسالة تأكيد أرشفة الطبقة
  ///
  /// In ar, this message translates to:
  /// **'هل أنت متأكد من أرشفة طبقة \"{name}\"؟ لن تظهر للمعلمين في التسميع اليومي.'**
  String confirmArchiveClassMessage(String name);

  /// عنوان تأكيد استرجاع الطبقة
  ///
  /// In ar, this message translates to:
  /// **'استرجاع الطبقة'**
  String get confirmRestoreClassTitle;

  /// رسالة تأكيد استرجاع الطبقة
  ///
  /// In ar, this message translates to:
  /// **'هل تريد إعادة تفعيل طبقة \"{name}\" لتصبح نشطة مجدداً؟'**
  String confirmRestoreClassMessage(String name);

  /// زر حفظ
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get save;

  /// زر إلغاء
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancel;

  /// زر تأكيد
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get confirm;

  /// رسالة نجاح حفظ الطبقة
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ بيانات الطبقة بنجاح'**
  String get classSavedSuccess;

  /// رسالة نجاح أرشفة الطبقة
  ///
  /// In ar, this message translates to:
  /// **'تمت أرشفة الطبقة بنجاح'**
  String get classArchivedSuccess;

  /// رسالة نجاح استرجاع الطبقة
  ///
  /// In ar, this message translates to:
  /// **'تم استرجاع الطبقة بنجاح'**
  String get classRestoredSuccess;

  /// عنوان شاشة إدارة المعلمين
  ///
  /// In ar, this message translates to:
  /// **'إدارة المعلمين'**
  String get teachersManagement;

  /// زر إضافة معلم جديد
  ///
  /// In ar, this message translates to:
  /// **'إضافة معلم'**
  String get addTeacher;

  /// زر تعديل المعلم
  ///
  /// In ar, this message translates to:
  /// **'تعديل بيانات المعلم'**
  String get editTeacher;

  /// زر تعيين الطبقات للمعلم
  ///
  /// In ar, this message translates to:
  /// **'تعيين الطبقات'**
  String get assignClasses;

  /// زر إعادة تعيين كلمة السر
  ///
  /// In ar, this message translates to:
  /// **'إعادة تعيين كلمة السر'**
  String get resetPassword;

  /// زر تعطيل الحساب
  ///
  /// In ar, this message translates to:
  /// **'تعطيل الحساب'**
  String get disableAccount;

  /// زر تفعيل الحساب
  ///
  /// In ar, this message translates to:
  /// **'تفعيل الحساب'**
  String get enableAccount;

  /// تسمية حقل اسم المعلم
  ///
  /// In ar, this message translates to:
  /// **'الاسم الكامل'**
  String get teacherName;

  /// تلميح اسم المعلم
  ///
  /// In ar, this message translates to:
  /// **'مثال: الشيخ أحمد البشير'**
  String get teacherNameHint;

  /// تسمية حقل اسم المستخدم
  ///
  /// In ar, this message translates to:
  /// **'اسم المستخدم'**
  String get teacherUsername;

  /// تلميح اسم المستخدم
  ///
  /// In ar, this message translates to:
  /// **'أحرف لاتينية وأرقام (مثال: ahmed)'**
  String get teacherUsernameHint;

  /// تسمية حقل رقم الهاتف
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف'**
  String get teacherPhone;

  /// تلميح رقم الهاتف
  ///
  /// In ar, this message translates to:
  /// **'مثال: 0555123456'**
  String get teacherPhoneHint;

  /// تسمية كلمة السر المؤقتة
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر المؤقتة (اختياري)'**
  String get tempPassword;

  /// تلميح كلمة السر المؤقتة
  ///
  /// In ar, this message translates to:
  /// **'تترك فارغة لتوليد كلمة سر عشوائية تلقائياً'**
  String get tempPasswordHint;

  /// فلتر المعلمين النشطين
  ///
  /// In ar, this message translates to:
  /// **'النشطون'**
  String get activeTeachers;

  /// فلتر كل المعلمين
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get allTeachers;

  /// فلتر المعلمين المعطلين
  ///
  /// In ar, this message translates to:
  /// **'المعطلون'**
  String get disabledTeachers;

  /// تلميح البحث في المعلمين
  ///
  /// In ar, this message translates to:
  /// **'ابحث بالاسم أو اسم المستخدم...'**
  String get searchTeacherHint;

  /// عنوان الحالة الفارغة للمعلمين
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد معلمون مسجلون'**
  String get emptyTeachersTitle;

  /// وصف الحالة الفارغة للمعلمين
  ///
  /// In ar, this message translates to:
  /// **'لم يتم العثور على أي معلمين مطابقين للبحث أو الفلتر المختار.'**
  String get emptyTeachersSubtitle;

  /// نص عند عدم إسناد أي طبقة للمعلم
  ///
  /// In ar, this message translates to:
  /// **'لم تُسند أي طبقة بعد'**
  String get noClassesAssigned;

  /// عنوان قائمة الحلقات المسندة
  ///
  /// In ar, this message translates to:
  /// **'الحلقات المسندة'**
  String get assignedClassesTitle;

  /// وصف نافذة تعيين الطبقات
  ///
  /// In ar, this message translates to:
  /// **'يمكن للمعلم الإشراف على طبقة واحدة أو طبقتين كحد أقصى ({count}/2).'**
  String assignedClassesSubtitle(int count);

  /// رسالة خطأ تجاوز حد طبقات المعلم
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن للمعلم أن يتولى أكثر من طبقتين في نفس الوقت'**
  String get errorMaxClassesExceeded;

  /// رسالة نجاح حفظ المعلم
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ بيانات المعلم بنجاح'**
  String get teacherSavedSuccess;

  /// رسالة نجاح إنشاء المعلم
  ///
  /// In ar, this message translates to:
  /// **'تم إنشاء حساب المعلم بنجاح'**
  String get teacherCreatedSuccess;

  /// رسالة نجاح تعيين الطبقات
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث تعيين الطبقات بنجاح'**
  String get classesAssignedSuccess;

  /// رسالة نجاح إعادة تعيين كلمة السر
  ///
  /// In ar, this message translates to:
  /// **'تمت إعادة تعيين كلمة السر بنجاح'**
  String get passwordResetSuccess;

  /// رسالة نجاح تعديل حالة الحساب
  ///
  /// In ar, this message translates to:
  /// **'تم تعديل حالة الحساب بنجاح'**
  String get statusUpdatedSuccess;

  /// عنوان نافذة بيانات الدخول
  ///
  /// In ar, this message translates to:
  /// **'بيانات حساب المعلم الجديد'**
  String get credentialsDialogTitle;

  /// رسالة نافذة بيانات الدخول
  ///
  /// In ar, this message translates to:
  /// **'تم إنشاء الحساب بنجاح. يرجى تزويد المعلم بهذه البيانات للدخول لأول مرة:'**
  String get credentialsDialogMessage;

  /// زر نسخ بيانات الدخول
  ///
  /// In ar, this message translates to:
  /// **'نسخ بيانات الدخول'**
  String get copyCredentials;

  /// رسالة نجاح نسخ بيانات الدخول
  ///
  /// In ar, this message translates to:
  /// **'تم نسخ بيانات الدخول إلى الحافظة'**
  String get credentialsCopied;

  /// زر إغلاق
  ///
  /// In ar, this message translates to:
  /// **'إغلاق'**
  String get close;

  /// عنوان شاشة إدارة الطلبة
  ///
  /// In ar, this message translates to:
  /// **'إدارة الطلبة'**
  String get studentsManagement;

  /// زر إضافة طالب جديد
  ///
  /// In ar, this message translates to:
  /// **'إضافة طالب'**
  String get addStudent;

  /// زر تعديل بيانات الطالب
  ///
  /// In ar, this message translates to:
  /// **'تعديل بيانات الطالب'**
  String get editStudent;

  /// زر نقل الطالب لطبقة أخرى
  ///
  /// In ar, this message translates to:
  /// **'نقل الطالب'**
  String get moveStudent;

  /// زر نقل الطلبة المحددين دفعة واحدة
  ///
  /// In ar, this message translates to:
  /// **'نقل المحددين إلى طبقة أخرى'**
  String get moveStudentsBulk;

  /// تسمية حقل اسم الطالب
  ///
  /// In ar, this message translates to:
  /// **'اسم الطالب الكامل'**
  String get studentFullName;

  /// تلميح اسم الطالب
  ///
  /// In ar, this message translates to:
  /// **'مثال: عبد الرحمن محمد'**
  String get studentFullNameHint;

  /// تسمية حقل تاريخ الميلاد
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الميلاد'**
  String get birthDate;

  /// تلميح تاريخ الميلاد
  ///
  /// In ar, this message translates to:
  /// **'اختر تاريخ الميلاد'**
  String get birthDateHint;

  /// تسمية حقل اسم الولي
  ///
  /// In ar, this message translates to:
  /// **'اسم الولي'**
  String get guardianName;

  /// تلميح اسم الولي
  ///
  /// In ar, this message translates to:
  /// **'مثال: محمد عبد الرحمن'**
  String get guardianNameHint;

  /// تسمية حقل هاتف الولي
  ///
  /// In ar, this message translates to:
  /// **'هاتف الولي'**
  String get guardianPhone;

  /// تلميح هاتف الولي
  ///
  /// In ar, this message translates to:
  /// **'مثال: 0666123456'**
  String get guardianPhoneHint;

  /// تسمية حقل الطبقة
  ///
  /// In ar, this message translates to:
  /// **'الطبقة'**
  String get studentClass;

  /// نص الطالب غير المسند لطبقة
  ///
  /// In ar, this message translates to:
  /// **'غير مسند لطبقة'**
  String get unassignedClass;

  /// تسمية اختيار الحلقة المستهدفة
  ///
  /// In ar, this message translates to:
  /// **'اختر الحلقة المستهدفة'**
  String get selectTargetClass;

  /// تسمية حقل حالة الطالب
  ///
  /// In ar, this message translates to:
  /// **'حالة الطالب'**
  String get studentStatus;

  /// تسمية حقل الملاحظات
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات'**
  String get notes;

  /// تلميح حقل الملاحظات
  ///
  /// In ar, this message translates to:
  /// **'أي ملاحظات إضافية حول الطالب'**
  String get notesHint;

  /// رسالة نجاح حفظ الطالب
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ بيانات الطالب بنجاح'**
  String get studentSavedSuccess;

  /// رسالة نجاح نقل الطالب
  ///
  /// In ar, this message translates to:
  /// **'تم نقل الطالب إلى الطبقة الجديدة بنجاح'**
  String get studentMovedSuccess;

  /// رسالة نجاح النقل الجماعي للطلبة
  ///
  /// In ar, this message translates to:
  /// **'تم نقل {count} طالباً بنجاح'**
  String studentsBulkMovedSuccess(int count);

  /// رسالة نجاح تحديث حالة الطالب
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث حالة الطالب بنجاح'**
  String get statusChangedSuccess;

  /// تلميح البحث في الطلبة
  ///
  /// In ar, this message translates to:
  /// **'ابحث باسم الطالب أو رقمه أو ولي أمره...'**
  String get searchStudentHint;

  /// عنوان الحالة الفارغة للطلبة
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد طلبة مسجلون'**
  String get emptyStudentsTitle;

  /// وصف الحالة الفارغة للطلبة
  ///
  /// In ar, this message translates to:
  /// **'لم يتم العثور على أي طلبة مطابقين للبحث أو الفلتر المختار.'**
  String get emptyStudentsSubtitle;

  /// نص عدد العناصر المحددة
  ///
  /// In ar, this message translates to:
  /// **'تم تحديد {count}'**
  String selectedCount(int count);

  /// زر تحديد جميع العناصر
  ///
  /// In ar, this message translates to:
  /// **'تحديد الكل'**
  String get selectAll;

  /// زر إلغاء التحديد
  ///
  /// In ar, this message translates to:
  /// **'إلغاء التحديد'**
  String get clearSelection;

  /// زر استيراد الطلبة
  ///
  /// In ar, this message translates to:
  /// **'استيراد من Excel/CSV'**
  String get importStudents;

  /// رقم الطالب مع الرمز
  ///
  /// In ar, this message translates to:
  /// **'رقم الطالب #{no}'**
  String studentNoPrefix(int no);

  /// عنوان شاشة استيراد الطلبة
  ///
  /// In ar, this message translates to:
  /// **'استيراد الطلبة من ملف'**
  String get importScreenTitle;

  /// زر اختيار ملف
  ///
  /// In ar, this message translates to:
  /// **'اختيار ملف Excel أو CSV'**
  String get selectFileButton;

  /// زر تغيير الملف المختار
  ///
  /// In ar, this message translates to:
  /// **'تغيير الملف'**
  String get changeFile;

  /// عنوان بطاقة تعليمات الاستيراد
  ///
  /// In ar, this message translates to:
  /// **'تعليمات ملف الاستيراد'**
  String get importInstructionsTitle;

  /// نص تعليمات الاستيراد
  ///
  /// In ar, this message translates to:
  /// **'يدعم التطبيق ملفات Excel (.xlsx, .xls) و CSV (.csv). يجب أن يحتوي السطر الأول على ترويسة الأعمدة التالية:'**
  String get importInstructionsBody;

  /// وصف عمود الاسم
  ///
  /// In ar, this message translates to:
  /// **'1. الاسم الكامل (إلزامي)'**
  String get colFullNameDesc;

  /// وصف عمود الميلاد
  ///
  /// In ar, this message translates to:
  /// **'2. تاريخ الميلاد (اختياري، بصيغة: 2015-05-15 أو 15/05/2015)'**
  String get colBirthDateDesc;

  /// وصف عمود الولي
  ///
  /// In ar, this message translates to:
  /// **'3. اسم الولي (اختياري)'**
  String get colGuardianNameDesc;

  /// وصف عمود الهاتف
  ///
  /// In ar, this message translates to:
  /// **'4. هاتف الولي (اختياري)'**
  String get colGuardianPhoneDesc;

  /// وصف عمود الطبقة
  ///
  /// In ar, this message translates to:
  /// **'5. الطبقة (اختياري، يطابق اسم طبقة مسجلة، أو يُترك فارغاً)'**
  String get colClassNameDesc;

  /// إجمالي الصفوف
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي: {count}'**
  String totalRows(int count);

  /// الصفوف الصالحة
  ///
  /// In ar, this message translates to:
  /// **'صالحة: {count}'**
  String validRows(int count);

  /// الصفوف غير الصالحة
  ///
  /// In ar, this message translates to:
  /// **'تحتوي أخطاء: {count}'**
  String invalidRows(int count);

  /// فلتر عرض الكل في المعاينة
  ///
  /// In ar, this message translates to:
  /// **'الكل ({count})'**
  String filterAll(int count);

  /// فلتر عرض الصالح في المعاينة
  ///
  /// In ar, this message translates to:
  /// **'الصالح فقط ({count})'**
  String filterValid(int count);

  /// فلتر عرض الأخطاء في المعاينة
  ///
  /// In ar, this message translates to:
  /// **'الأخطاء فقط ({count})'**
  String filterErrors(int count);

  /// زر تأكيد الاستيراد
  ///
  /// In ar, this message translates to:
  /// **'تأكيد استيراد ({count}) طالباً'**
  String confirmImportButton(int count);

  /// نص أثناء استيراد الطلبة
  ///
  /// In ar, this message translates to:
  /// **'جاري استيراد الطلبة...'**
  String get importingInProgress;

  /// عنوان نجاح الاستيراد
  ///
  /// In ar, this message translates to:
  /// **'اكتمل الاستيراد بنجاح'**
  String get importSuccessDialogTitle;

  /// رسالة نجاح الاستيراد
  ///
  /// In ar, this message translates to:
  /// **'تم استيراد {count} طالباً بنجاح وإضافتهم إلى قاعدة بيانات المدرسة.'**
  String importSuccessDialogMessage(int count);

  /// رسالة عند عدم اختيار ملف
  ///
  /// In ar, this message translates to:
  /// **'يرجى اختيار ملف Excel أو CSV للمتابعة'**
  String get noFileSelected;

  /// رسالة خطأ تحليل الملف
  ///
  /// In ar, this message translates to:
  /// **'تعذّر قراءة الملف المحدد. يرجى التأكد من سلامة الملف وصيغته.'**
  String get errorParsingFile;

  /// رقم السطر في المعاينة
  ///
  /// In ar, this message translates to:
  /// **'السطر {number}'**
  String rowNumberLabel(int number);

  /// عنوان شاشة الحضور
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الحضور'**
  String get attendanceTitle;

  /// خيار عرض جميع الطلاب في القائمة المنسدلة لتسجيل الحضور
  ///
  /// In ar, this message translates to:
  /// **'جميع الطلاب'**
  String get allStudentsFilter;

  /// تسمية تاريخ الحصة
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الحصة'**
  String get attendanceDate;

  /// رقم الحصة اليومية
  ///
  /// In ar, this message translates to:
  /// **'الحصة {number}'**
  String attendanceSession(int number);

  /// زر تعيين الكل حاضر
  ///
  /// In ar, this message translates to:
  /// **'الكل حاضر'**
  String get allPresentButton;

  /// زر حفظ الحضور
  ///
  /// In ar, this message translates to:
  /// **'حفظ الحضور'**
  String get saveAttendance;

  /// نص أثناء حفظ الحضور
  ///
  /// In ar, this message translates to:
  /// **'جاري حفظ الحضور...'**
  String get savingAttendance;

  /// رسالة نجاح حفظ الحضور
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ سجل الحضور بنجاح'**
  String get attendanceSavedSuccess;

  /// تنبيه انتهاء نافذة التعديل للمعلم
  ///
  /// In ar, this message translates to:
  /// **'انتهت مهلة السماح بتعديل الحضور لهذا التاريخ ({days} أيام). التعديل متاح للمدير فقط.'**
  String editWindowExpiredNotice(int days);

  /// حالة حاضر
  ///
  /// In ar, this message translates to:
  /// **'حاضر'**
  String get attendanceStatusPresent;

  /// حالة غائب
  ///
  /// In ar, this message translates to:
  /// **'غائب'**
  String get attendanceStatusAbsent;

  /// حالة متأخر
  ///
  /// In ar, this message translates to:
  /// **'متأخر'**
  String get attendanceStatusLate;

  /// حالة بعذر
  ///
  /// In ar, this message translates to:
  /// **'بعذر'**
  String get attendanceStatusExcused;

  /// إجمالي الطلبة في الحضور
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي: {count}'**
  String attendanceSummaryTotal(int count);

  /// عدد الحاضرين
  ///
  /// In ar, this message translates to:
  /// **'حاضر: {count}'**
  String attendanceSummaryPresent(int count);

  /// عدد الغائبين
  ///
  /// In ar, this message translates to:
  /// **'غائب: {count}'**
  String attendanceSummaryAbsent(int count);

  /// عدد المتأخرين
  ///
  /// In ar, this message translates to:
  /// **'متأخر: {count}'**
  String attendanceSummaryLate(int count);

  /// عدد المعذورين
  ///
  /// In ar, this message translates to:
  /// **'بعذر: {count}'**
  String attendanceSummaryExcused(int count);

  /// زر الانتقال لليوم
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get todayButton;

  /// زر الانتقال لليوم السابق
  ///
  /// In ar, this message translates to:
  /// **'اليوم السابق'**
  String get previousDay;

  /// زر الانتقال لليوم التالي
  ///
  /// In ar, this message translates to:
  /// **'اليوم التالي'**
  String get nextDay;

  /// عنوان نافذة إضافة ملاحظة حضور
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة الحضور للطالب'**
  String get attendanceNoteDialogTitle;

  /// تلميح حقل ملاحظة الحضور
  ///
  /// In ar, this message translates to:
  /// **'سبب الغياب أو التأخر (اختياري)...'**
  String get attendanceNoteHint;

  /// زر إضافة ملاحظة
  ///
  /// In ar, this message translates to:
  /// **'إضافة ملاحظة'**
  String get addNote;

  /// زر تعديل الملاحظة
  ///
  /// In ar, this message translates to:
  /// **'تعديل الملاحظة'**
  String get editNote;

  /// رسالة عدم وجود طلبة في الطبقة
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد طلبة مسجلون في هذه الطبقة'**
  String get noStudentsInClass;

  /// رسالة خطأ تحميل الحضور
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ أثناء تحميل سجل الحضور'**
  String get errorLoadingAttendance;

  /// رسالة خطأ حفظ الحضور
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ أثناء حفظ سجل الحضور'**
  String get errorSavingAttendance;

  /// عنوان بطاقة الحضور في الرئيسية
  ///
  /// In ar, this message translates to:
  /// **'أخذ الحضور السريع'**
  String get takeAttendanceCardTitle;

  /// وصف بطاقة الحضور في الرئيسية
  ///
  /// In ar, this message translates to:
  /// **'تسجيل حضور وغياب طلبة الطبقة بنقرة واحدة'**
  String get takeAttendanceCardSubtitle;

  /// عنوان شاشة تسجيل التسميع
  ///
  /// In ar, this message translates to:
  /// **'تسجيل التسميع'**
  String get recitationTitle;

  /// عنوان شاشة تعديل التسميع
  ///
  /// In ar, this message translates to:
  /// **'تعديل التسميع'**
  String get editRecitationTitle;

  /// نوع التسميع
  ///
  /// In ar, this message translates to:
  /// **'نوع التسميع'**
  String get recitationKindLabel;

  /// حفظ جديد
  ///
  /// In ar, this message translates to:
  /// **'حفظ جديد'**
  String get recitationKindNew;

  /// مراجعة قريبة
  ///
  /// In ar, this message translates to:
  /// **'مراجعة قريبة'**
  String get recitationKindNearReview;

  /// مراجعة بعيدة
  ///
  /// In ar, this message translates to:
  /// **'مراجعة بعيدة'**
  String get recitationKindFarReview;

  /// تسمية درجة التقييم
  ///
  /// In ar, this message translates to:
  /// **'درجة التقييم'**
  String get gradeLabel;

  /// عدد الأخطاء
  ///
  /// In ar, this message translates to:
  /// **'الأخطاء'**
  String get mistakesLabel;

  /// عدد الترددات
  ///
  /// In ar, this message translates to:
  /// **'التردد'**
  String get hesitationsLabel;

  /// تسمية الملاحظات
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات'**
  String get notesLabel;

  /// زر حفظ التسميع
  ///
  /// In ar, this message translates to:
  /// **'حفظ التسميع'**
  String get saveRecitation;

  /// نص أثناء حفظ التسميع
  ///
  /// In ar, this message translates to:
  /// **'جاري حفظ التسميع...'**
  String get savingRecitation;

  /// رسالة نجاح حفظ التسميع
  ///
  /// In ar, this message translates to:
  /// **'تم تسجيل التسميع بنجاح'**
  String get recitationSavedSuccess;

  /// رسالة نجاح تحديث التسميع
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث التسميع بنجاح'**
  String get recitationUpdatedSuccess;

  /// رسالة انتهاء نافذة التعديل للتسميع
  ///
  /// In ar, this message translates to:
  /// **'انتهت مهلة تعديل التسميع لهذا التاريخ ({days} أيام). التعديل متاح للمدير فقط.'**
  String recitationEditWindowExpired(int days);

  /// آخر موضع حفظ للطالب
  ///
  /// In ar, this message translates to:
  /// **'آخر موضع حفظ: {position}'**
  String studentLastPosition(String position);

  /// زر بدء تسميع طالب
  ///
  /// In ar, this message translates to:
  /// **'تسميع'**
  String get startRecitation;

  /// شارة تم التسميع اليوم
  ///
  /// In ar, this message translates to:
  /// **'سُمّع اليوم'**
  String get recitedToday;

  /// شارة لم يُسمّع اليوم
  ///
  /// In ar, this message translates to:
  /// **'لم يُسمّع اليوم'**
  String get notRecitedToday;

  /// عنوان قائمة التسميع اليومية
  ///
  /// In ar, this message translates to:
  /// **'سجل تسميع اليوم'**
  String get todayRecitationsTitle;

  /// عنوان شاشة التقارير
  ///
  /// In ar, this message translates to:
  /// **'تقارير المدرسة'**
  String get reportsTitle;

  /// تبويب التقرير اليومي
  ///
  /// In ar, this message translates to:
  /// **'يومي'**
  String get tabDay;

  /// تبويب التقرير الأسبوعي
  ///
  /// In ar, this message translates to:
  /// **'أسبوعي'**
  String get tabWeek;

  /// تبويب التقرير الشهري
  ///
  /// In ar, this message translates to:
  /// **'شهري'**
  String get tabMonth;

  /// تبويب التقرير المخصص
  ///
  /// In ar, this message translates to:
  /// **'مخصص'**
  String get tabCustom;

  /// تصفية الحلقة
  ///
  /// In ar, this message translates to:
  /// **'الحلقة'**
  String get filterClass;

  /// خيار جميع الحلقات
  ///
  /// In ar, this message translates to:
  /// **'جميع الحلقات'**
  String get filterAllClasses;

  /// تصفية الطالب
  ///
  /// In ar, this message translates to:
  /// **'الطالب'**
  String get filterStudent;

  /// خيار جميع الطلبة
  ///
  /// In ar, this message translates to:
  /// **'جميع الطلبة'**
  String get filterAllStudents;

  /// عرض ملخص الفترة
  ///
  /// In ar, this message translates to:
  /// **'ملخص الأداء'**
  String get periodSummaryView;

  /// عرض مصفوفة الحضور
  ///
  /// In ar, this message translates to:
  /// **'جدول الحضور'**
  String get attendanceMatrixView;

  /// زر تصدير بي دي اف
  ///
  /// In ar, this message translates to:
  /// **'تصدير PDF'**
  String get exportPdf;

  /// زر تصدير إكسل
  ///
  /// In ar, this message translates to:
  /// **'تصدير Excel'**
  String get exportExcel;

  /// نسبة الحضور
  ///
  /// In ar, this message translates to:
  /// **'نسبة الحضور'**
  String get kpiAttendanceRate;

  /// عدد التسميعات
  ///
  /// In ar, this message translates to:
  /// **'عدد التسميعات'**
  String get kpiRecitationsCount;

  /// الآيات الجديدة
  ///
  /// In ar, this message translates to:
  /// **'الآيات المحفوظة'**
  String get kpiNewAyahs;

  /// متوسط درجات التقييم
  ///
  /// In ar, this message translates to:
  /// **'متوسط التقييم'**
  String get kpiAvgScore;

  /// عمود رقم الطالب
  ///
  /// In ar, this message translates to:
  /// **'الرقم'**
  String get colStudentNo;

  /// عمود اسم الطالب
  ///
  /// In ar, this message translates to:
  /// **'اسم الطالب'**
  String get colStudentName;

  /// عمود الحلقة
  ///
  /// In ar, this message translates to:
  /// **'الحلقة'**
  String get colClass;

  /// عمود الحضور
  ///
  /// In ar, this message translates to:
  /// **'الحضور'**
  String get colAttendance;

  /// عمود التسميع
  ///
  /// In ar, this message translates to:
  /// **'التسميع'**
  String get colRecitations;

  /// عمود الحفظ الجديد
  ///
  /// In ar, this message translates to:
  /// **'الحفظ الجديد'**
  String get colMemorized;

  /// عمود المعدل
  ///
  /// In ar, this message translates to:
  /// **'المعدل'**
  String get colAvgGrade;

  /// عمود الأخطاء
  ///
  /// In ar, this message translates to:
  /// **'الأخطاء'**
  String get colMistakes;

  /// عمود التردد
  ///
  /// In ar, this message translates to:
  /// **'التردد'**
  String get colHesitations;

  /// عنوان شاشة ملف الطالب
  ///
  /// In ar, this message translates to:
  /// **'ملف الطالب'**
  String get studentProfileTitle;

  /// تبويب نظرة عامة
  ///
  /// In ar, this message translates to:
  /// **'نظرة عامة'**
  String get tabOverview;

  /// تبويب خريطة الحفظ
  ///
  /// In ar, this message translates to:
  /// **'خريطة الحفظ'**
  String get tabMemorizationMap;

  /// تبويب منحنى الجودة
  ///
  /// In ar, this message translates to:
  /// **'منحنى الجودة'**
  String get tabQualityChart;

  /// تبويب سجل التسميع
  ///
  /// In ar, this message translates to:
  /// **'سجل التسميع'**
  String get tabRecitations;

  /// تبويب سجل الحضور
  ///
  /// In ar, this message translates to:
  /// **'سجل الحضور'**
  String get tabAttendance;

  /// تبويب الملاحظات وتاريخ التنقل
  ///
  /// In ar, this message translates to:
  /// **'الملاحظات والتاريخ'**
  String get tabNotesAndHistory;

  /// بطاقة بيانات الطالب
  ///
  /// In ar, this message translates to:
  /// **'البيانات الأساسية'**
  String get studentInfoCard;

  /// عنوان تقدم الحفظ
  ///
  /// In ar, this message translates to:
  /// **'إنجاز الحفظ لورش'**
  String get memorizationProgress;

  /// الأحزاب المحفوظة
  ///
  /// In ar, this message translates to:
  /// **'الأحزاب المكتملة'**
  String get memorizedHizbs;

  /// الأرباع المحفوظة
  ///
  /// In ar, this message translates to:
  /// **'الأرباع'**
  String get memorizedRubs;

  /// الأثمان المحفوظة
  ///
  /// In ar, this message translates to:
  /// **'الأثمان'**
  String get memorizedThumns;

  /// الآيات المحفوظة
  ///
  /// In ar, this message translates to:
  /// **'الآيات'**
  String get memorizedAyahs;

  /// عدد الصفحات المقطوعة
  ///
  /// In ar, this message translates to:
  /// **'الصفحات المقطوعة'**
  String get pagesTouched;

  /// آخر آية سُمّعت
  ///
  /// In ar, this message translates to:
  /// **'آخر آية سُمّعت'**
  String get lastRecitedAyah;

  /// تاريخ آخر تسميع
  ///
  /// In ar, this message translates to:
  /// **'تاريخ آخر تسميع'**
  String get lastRecitedDate;

  /// مستوى الجودة العام
  ///
  /// In ar, this message translates to:
  /// **'مستوى الجودة العام'**
  String get overallQualityTier;

  /// عنوان رسم بياني الجودة
  ///
  /// In ar, this message translates to:
  /// **'منحنى تطور التقييم (12 أسبوعاً)'**
  String get chartWeeksTitle;

  /// عنوان نافذة إضافة ملاحظة
  ///
  /// In ar, this message translates to:
  /// **'إضافة ملاحظة على الطالب'**
  String get addNoteTitle;

  /// تلميح كتابة الملاحظة
  ///
  /// In ar, this message translates to:
  /// **'اكتب الملاحظة التربوية أو الإدارية هنا...'**
  String get noteBodyHint;

  /// رسالة نجاح إضافة الملاحظة
  ///
  /// In ar, this message translates to:
  /// **'تمت إضافة الملاحظة بنجاح'**
  String get noteAddedSuccess;

  /// كاتب الملاحظة
  ///
  /// In ar, this message translates to:
  /// **'الكاتب'**
  String get authorLabel;

  /// تاريخ تنقل الطالب
  ///
  /// In ar, this message translates to:
  /// **'تاريخ التنقل بين الحلقات'**
  String get classHistoryTitle;

  /// رسالة نقل الطالب بين الحلقات
  ///
  /// In ar, this message translates to:
  /// **'تم النقل من {fromClass} إلى {toClass}'**
  String promotedFromTo(String fromClass, String toClass);

  /// إجراء ترقية أو نقل طالب
  ///
  /// In ar, this message translates to:
  /// **'ترقية / نقل الطالب'**
  String get promoteStudentAction;

  /// عنوان نافذة ترقية الطلبة
  ///
  /// In ar, this message translates to:
  /// **'ترقية الطلبة إلى حلقة جديدة'**
  String get promoteStudentsTitle;

  /// زر تأكيد الترقية
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الترقية'**
  String get confirmPromote;

  /// رسالة نجاح ترقية الطلبة
  ///
  /// In ar, this message translates to:
  /// **'تمت ترقية {count} طالب بنجاح'**
  String studentsPromotedSuccess(int count);

  /// عنوان مؤشرات اليوم
  ///
  /// In ar, this message translates to:
  /// **'مؤشرات اليوم'**
  String get todaySummary;

  /// عدد الطلبة النشطين
  ///
  /// In ar, this message translates to:
  /// **'الطلبة النشطون'**
  String get activeStudentsCount;

  /// نسبة حضور اليوم
  ///
  /// In ar, this message translates to:
  /// **'نسبة حضور اليوم'**
  String get todayAttendanceRate;

  /// عدد الذين سمّعوا اليوم
  ///
  /// In ar, this message translates to:
  /// **'سمّعوا اليوم'**
  String get todayRecitedCount;

  /// متوسط درجات الأسبوع
  ///
  /// In ar, this message translates to:
  /// **'متوسط جودة الأسبوع'**
  String get weekAvgQuality;

  /// عنوان قسم التنبيهات
  ///
  /// In ar, this message translates to:
  /// **'التنبيهات والمتابعة الدورية'**
  String get alertsSectionTitle;

  /// رسالة عدم وجود تنبيهات
  ///
  /// In ar, this message translates to:
  /// **'لا توجد تنبيهات حالياً، جميع الطلبة في حالة متابعة منتظمة'**
  String get noAlerts;

  /// زر عرض ملف الطالب
  ///
  /// In ar, this message translates to:
  /// **'عرض الملف'**
  String get viewProfile;

  /// زر ترقية
  ///
  /// In ar, this message translates to:
  /// **'ترقية'**
  String get promoteAction;

  /// عنوان حالة الحلقات
  ///
  /// In ar, this message translates to:
  /// **'حالة الحلقات اليوم'**
  String get classesStatusTitle;

  /// نسبة الحضور كأرقام
  ///
  /// In ar, this message translates to:
  /// **'{present} من {total} حاضر'**
  String presentVsTotal(int present, int total);

  /// اسم الحزب
  ///
  /// In ar, this message translates to:
  /// **'الحزب {number}'**
  String hizbNumber(int number);

  /// اسم الثمن
  ///
  /// In ar, this message translates to:
  /// **'الثمن {number}'**
  String thumnNumber(int number);

  /// اسم الربع
  ///
  /// In ar, this message translates to:
  /// **'الربع {number}'**
  String rubNumber(int number);

  /// عنوان نافذة تفاصيل الحزب
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل الحزب {number} لورش'**
  String hizbDetailsTitle(int number);

  /// شارة تم الحفظ
  ///
  /// In ar, this message translates to:
  /// **'تم حفظه'**
  String get thumnMemorized;

  /// شارة متبقي
  ///
  /// In ar, this message translates to:
  /// **'متبقٍّ'**
  String get thumnRemaining;

  /// إجمالي تقدم الأحزاب
  ///
  /// In ar, this message translates to:
  /// **'المحفوظ: {hizbs} حزباً و{thumns} أثمان من أصل 60 حزباً'**
  String totalHizbsProgress(int hizbs, int thumns);

  /// رسالة إعداد ملف بي دي اف
  ///
  /// In ar, this message translates to:
  /// **'جاري إعداد ملف PDF...'**
  String get exportingPdf;

  /// رسالة إنشاء ملف إكسل
  ///
  /// In ar, this message translates to:
  /// **'جاري إنشاء جدول Excel...'**
  String get exportingExcel;

  /// رسالة نجاح إنشاء الملف
  ///
  /// In ar, this message translates to:
  /// **'تم إنشاء الملف بنجاح'**
  String get exportSuccess;

  /// رسالة فشل التصدير
  ///
  /// In ar, this message translates to:
  /// **'فشل تصدير الملف'**
  String get exportFailed;

  /// زر مشاركة التقرير
  ///
  /// In ar, this message translates to:
  /// **'مشاركة التقرير'**
  String get shareReport;

  /// زر التحديث
  ///
  /// In ar, this message translates to:
  /// **'تحديث'**
  String get refresh;

  /// رسالة عدم وجود بيانات
  ///
  /// In ar, this message translates to:
  /// **'لا توجد بيانات متاحة'**
  String get noDataAvailable;

  /// رسالة منع تسجيل بيانات في تاريخ مستقبلي
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن تسجيل الحضور أو التسميع لتاريخ في المستقبل. يرجى اختيار تاريخ اليوم أو تاريخ سابق ضمن فترة السماح.'**
  String get errorFutureDate;

  /// عنوان حوار تأكيد حذف التسميع
  ///
  /// In ar, this message translates to:
  /// **'تأكيد حذف التسميع'**
  String get confirmDeleteRecitationTitle;

  /// نص تأكيد حذف سجل التسميع
  ///
  /// In ar, this message translates to:
  /// **'هل أنت متأكد من حذف سجل التسميع هذا؟ لا يمكن التراجع عن هذا الإجراء.'**
  String get confirmDeleteRecitationMessage;

  /// زر حذف التسميع
  ///
  /// In ar, this message translates to:
  /// **'حذف التسميع'**
  String get deleteRecitation;

  /// رسالة نجاح حذف التسميع
  ///
  /// In ar, this message translates to:
  /// **'تم حذف سجل التسميع بنجاح'**
  String get recitationDeletedSuccess;

  /// عنوان حوار تأكيد حذف الحضور
  ///
  /// In ar, this message translates to:
  /// **'تأكيد حذف سجل الحضور'**
  String get confirmDeleteAttendanceTitle;

  /// نص تأكيد حذف سجل حضور الطالب
  ///
  /// In ar, this message translates to:
  /// **'هل أنت متأكد من حذف سجل حضور الطالب {studentName}؟'**
  String confirmDeleteAttendanceMessage(String studentName);

  /// زر حذف الحضور
  ///
  /// In ar, this message translates to:
  /// **'حذف الحضور'**
  String get deleteAttendance;

  /// رسالة نجاح حذف الحضور
  ///
  /// In ar, this message translates to:
  /// **'تم حذف سجل الحضور بنجاح'**
  String get attendanceDeletedSuccess;

  /// عنوان تنبيه الحلقات المتأخرة عن الحضور
  ///
  /// In ar, this message translates to:
  /// **'حلقات لم تسجل الحضور اليوم'**
  String get classesWithoutAttendanceAlertTitle;

  /// وصف تنبيه الحلقات المتأخرة عن الحضور
  ///
  /// In ar, this message translates to:
  /// **'الحلقات التالية لديها دوام اليوم ولم يتم أخذ حضور طلبتها بعد'**
  String get classesWithoutAttendanceAlertSubtitle;

  /// شارة تدل على تسجيل حضور الحلقة اليوم
  ///
  /// In ar, this message translates to:
  /// **'سُجِّل الحضور ({count})'**
  String attendanceTakenBadge(int count);

  /// شارة تدل على عدم أخذ حضور الحلقة اليوم
  ///
  /// In ar, this message translates to:
  /// **'لم يُسجَّل الحضور'**
  String get attendanceNotTakenBadge;

  /// عنوان شاشة الإعدادات
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get settingsTitle;

  /// عنوان إعدادات المدرسة
  ///
  /// In ar, this message translates to:
  /// **'إعدادات المدرسة'**
  String get schoolSettingsTitle;

  /// وصف إعدادات المدرسة
  ///
  /// In ar, this message translates to:
  /// **'ضبط اسم المدرسة، أيام الدوام، فترات التعديل والتنبيهات'**
  String get schoolSettingsSubtitle;

  /// حقل اسم المدرسة القرآنية
  ///
  /// In ar, this message translates to:
  /// **'اسم المدرسة القرآنية'**
  String get schoolNameLabel;

  /// تلميح حقل اسم المدرسة
  ///
  /// In ar, this message translates to:
  /// **'مثال: مدرسة الإتقان القرآنية'**
  String get schoolNameHint;

  /// تسمية أيام الدوام الأسبوعي
  ///
  /// In ar, this message translates to:
  /// **'أيام الدوام الأسبوعي'**
  String get schoolDaysLabel;

  /// تسمية بداية الأسبوع
  ///
  /// In ar, this message translates to:
  /// **'بداية الأسبوع الدراسي'**
  String get weekStartLabel;

  /// تسمية مدة سماح التعديل
  ///
  /// In ar, this message translates to:
  /// **'مدة سماح تعديل المعلم لسجلاته (أيام)'**
  String get editWindowDaysLabel;

  /// عتبة تنبيه الغياب المتتابع
  ///
  /// In ar, this message translates to:
  /// **'عتبة تنبيه الغياب المتتابع (أيام)'**
  String get absenceAlertStreakLabel;

  /// عتبة تنبيه الانقطاع عن التسميع
  ///
  /// In ar, this message translates to:
  /// **'عتبة تنبيه الانقطاع عن التسميع (أيام)'**
  String get noRecitationAlertDaysLabel;

  /// خيار احتساب الغياب بعذر
  ///
  /// In ar, this message translates to:
  /// **'احتساب الغياب بعذر كغياب في الإحصائيات'**
  String get excusedCountsAsAbsentLabel;

  /// رسالة نجاح حفظ الإعدادات
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ الإعدادات بنجاح'**
  String get settingsSavedSuccess;

  /// زر حفظ الإعدادات
  ///
  /// In ar, this message translates to:
  /// **'حفظ الإعدادات'**
  String get saveSettings;

  /// نص أثناء حفظ الإعدادات
  ///
  /// In ar, this message translates to:
  /// **'جاري حفظ الإعدادات...'**
  String get savingSettings;

  /// عنوان شاشة العطل والإجازات
  ///
  /// In ar, this message translates to:
  /// **'العطل والإجازات'**
  String get holidaysTitle;

  /// وصف شاشة العطل
  ///
  /// In ar, this message translates to:
  /// **'إدارة قائمة الإجازات الرسمية والعطل المدرسية'**
  String get holidaysSubtitle;

  /// زر إضافة عطلة
  ///
  /// In ar, this message translates to:
  /// **'إضافة عطلة'**
  String get addHoliday;

  /// تسمية تاريخ العطلة
  ///
  /// In ar, this message translates to:
  /// **'تاريخ العطلة'**
  String get holidayDateLabel;

  /// تسمية اسم العطلة
  ///
  /// In ar, this message translates to:
  /// **'اسم أو مناسبة العطلة'**
  String get holidayLabel;

  /// تلميح اسم العطلة
  ///
  /// In ar, this message translates to:
  /// **'مثال: عيد الفطر المبارك'**
  String get holidayLabelHint;

  /// عنوان حوار تأكيد حذف العطلة
  ///
  /// In ar, this message translates to:
  /// **'تأكيد حذف العطلة'**
  String get confirmDeleteHolidayTitle;

  /// رسالة تأكيد حذف العطلة
  ///
  /// In ar, this message translates to:
  /// **'هل أنت متأكد من حذف عطلة «{label}» بتاريخ {date}؟'**
  String confirmDeleteHolidayMessage(String label, String date);

  /// رسالة نجاح حذف العطلة
  ///
  /// In ar, this message translates to:
  /// **'تم حذف العطلة بنجاح'**
  String get holidayDeletedSuccess;

  /// رسالة نجاح إضافة العطلة
  ///
  /// In ar, this message translates to:
  /// **'تمت إضافة العطلة بنجاح'**
  String get holidayAddedSuccess;

  /// عنوان خلو قائمة العطل
  ///
  /// In ar, this message translates to:
  /// **'لا توجد عطل مسجلة'**
  String get noHolidaysFound;

  /// وصف خلو قائمة العطل
  ///
  /// In ar, this message translates to:
  /// **'يمكنك إضافة أيام الإجازات لتستثنى من حسابات الدوام والحضور'**
  String get noHolidaysFoundSubtitle;

  /// خيار عطلة ليوم واحد
  ///
  /// In ar, this message translates to:
  /// **'يوم واحد'**
  String get holidayTypeSingleDay;

  /// خيار عطلة لعدة أيام متتالية
  ///
  /// In ar, this message translates to:
  /// **'عدة أيام متتالية'**
  String get holidayTypeMultiDay;

  /// تسمية تاريخ بداية العطلة
  ///
  /// In ar, this message translates to:
  /// **'تاريخ البداية'**
  String get holidayStartDate;

  /// تسمية تاريخ نهاية العطلة
  ///
  /// In ar, this message translates to:
  /// **'تاريخ النهاية'**
  String get holidayEndDate;

  /// عنوان خيار العطلة السنوية المتكررة
  ///
  /// In ar, this message translates to:
  /// **'عطلة سنوية متكررة'**
  String get holidayIsAnnual;

  /// وصف خيار العطلة السنوية المتكررة
  ///
  /// In ar, this message translates to:
  /// **'تتكرر تلقائياً كل عام في نفس التاريخ (مثل الأعياد الوطنية)'**
  String get holidayIsAnnualSubtitle;

  /// شارة العطلة السنوية المتكررة
  ///
  /// In ar, this message translates to:
  /// **'سنوية متكررة'**
  String get holidayAnnualBadge;

  /// شارة العطلة الممتدة لعدة أيام
  ///
  /// In ar, this message translates to:
  /// **'عطلة ممتدة ({count} أيام)'**
  String holidayExtendedBadge(int count);

  /// شارة العطلة ليوم واحد
  ///
  /// In ar, this message translates to:
  /// **'يوم واحد'**
  String get holidaySingleDayBadge;

  /// عنوان قسم الاقتراحات السريعة للمناسبات
  ///
  /// In ar, this message translates to:
  /// **'مناسبات واقتراحات شائعة'**
  String get holidayQuickPresets;

  /// اقتراح سريع لعيد الفطر
  ///
  /// In ar, this message translates to:
  /// **'عيد الفطر المبارك'**
  String get holidayPresetEidFitr;

  /// اقتراح سريع لعيد الأضحى
  ///
  /// In ar, this message translates to:
  /// **'عيد الأضحى المبارك'**
  String get holidayPresetEidAdha;

  /// اقتراح سريع لعيد الاستقلال
  ///
  /// In ar, this message translates to:
  /// **'عيد الاستقلال (5 جويلية)'**
  String get holidayPresetIndependence;

  /// اقتراح سريع لذكرى الثورة
  ///
  /// In ar, this message translates to:
  /// **'ذكرى اندلاع الثورة (1 نوفمبر)'**
  String get holidayPresetRevolution;

  /// اقتراح سريع لعيد العمال
  ///
  /// In ar, this message translates to:
  /// **'عيد العمال (1 ماي)'**
  String get holidayPresetLabor;

  /// اقتراح سريع لرأس السنة الميلادية
  ///
  /// In ar, this message translates to:
  /// **'رأس السنة الميلادية (1 جانفي)'**
  String get holidayPresetNewYear;

  /// اقتراح سريع لرأس السنة الأمازيغية
  ///
  /// In ar, this message translates to:
  /// **'رأس السنة الأمازيغية (12 جانفي)'**
  String get holidayPresetYennayer;

  /// اقتراح سريع للمولد النبوي الشريف
  ///
  /// In ar, this message translates to:
  /// **'المولد النبوي الشريف'**
  String get holidayPresetMawlid;

  /// عرض عدد أيام العطلة المتتالية
  ///
  /// In ar, this message translates to:
  /// **'{count} أيام متتالية'**
  String holidayDurationDays(int count);

  /// عرض مدة العطلة ليوم واحد
  ///
  /// In ar, this message translates to:
  /// **'يوم واحد'**
  String get holidayDurationSingle;

  /// نص توضيحي لتكرار العطلة السنوية
  ///
  /// In ar, this message translates to:
  /// **'تتكرر سنوياً في {date}'**
  String holidayAnnualEveryYear(String date);

  /// رسالة تأكيد حذف عطلة ممتدة
  ///
  /// In ar, this message translates to:
  /// **'هل أنت متأكد من حذف عطلة «{label}» الممتدة من {start} إلى {end} ({days} أيام)؟'**
  String confirmDeleteHolidayMessageRange(
    String label,
    String start,
    String end,
    int days,
  );

  /// رسالة تأكيد حذف عطلة سنوية
  ///
  /// In ar, this message translates to:
  /// **'هل أنت متأكد من حذف العطلة السنوية «{label}» بتاريخ {date}؟'**
  String confirmDeleteHolidayMessageAnnual(String label, String date);

  /// عنوان شاشة سلم التقييم
  ///
  /// In ar, this message translates to:
  /// **'سلّم التقييم'**
  String get gradeScaleTitle;

  /// وصف سلم التقييم
  ///
  /// In ar, this message translates to:
  /// **'ضبط الدرجات المعيارية وعتبات النجاح لمستويات التسميع'**
  String get gradeScaleSubtitle;

  /// تسمية الدرجة المستحقة
  ///
  /// In ar, this message translates to:
  /// **'الدرجة المستحقة (من 100)'**
  String get minScoreLabel;

  /// تسمية خيار النجاح
  ///
  /// In ar, this message translates to:
  /// **'مستوى ناجح (يحتسب في تقدم الحفظ)'**
  String get isPassingLabel;

  /// رسالة نجاح حفظ سلم التقييم
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث مستوى التقييم بنجاح'**
  String get gradeScaleSavedSuccess;

  /// عنوان شاشة سجل التدقيق
  ///
  /// In ar, this message translates to:
  /// **'سجل التدقيق والعمليات'**
  String get auditLogTitle;

  /// وصف سجل التدقيق
  ///
  /// In ar, this message translates to:
  /// **'تتبع كافة التعديلات وعمليات الحذف التي تمت على النظام'**
  String get auditLogSubtitle;

  /// تسمية تصفية الجداول
  ///
  /// In ar, this message translates to:
  /// **'تصفية حسب السجل'**
  String get filterByTable;

  /// خيار كل الجداول
  ///
  /// In ar, this message translates to:
  /// **'جميع الجداول'**
  String get allTables;

  /// جدول الحضور
  ///
  /// In ar, this message translates to:
  /// **'سجل الحضور'**
  String get tableAttendance;

  /// جدول التسميع
  ///
  /// In ar, this message translates to:
  /// **'سجل التسميع'**
  String get tableRecitations;

  /// جدول الطلبة
  ///
  /// In ar, this message translates to:
  /// **'الطلبة'**
  String get tableStudents;

  /// جدول الطبقات
  ///
  /// In ar, this message translates to:
  /// **'الطبقات'**
  String get tableClasses;

  /// إجراء التعديل
  ///
  /// In ar, this message translates to:
  /// **'تعديل'**
  String get actionUpdate;

  /// إجراء الحذف
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get actionDelete;

  /// إجراء الإضافة
  ///
  /// In ar, this message translates to:
  /// **'إضافة'**
  String get actionInsert;

  /// تسمية القائم بالعملية
  ///
  /// In ar, this message translates to:
  /// **'القائم بالعملية: {name}'**
  String actorLabel(String name);

  /// تسمية توقيت العملية
  ///
  /// In ar, this message translates to:
  /// **'التوقيت: {time}'**
  String auditTimeLabel(String time);

  /// عنوان نافذة تفاصيل التدقيق
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل العملية والمقارنة'**
  String get auditDetailsTitle;

  /// تسمية الحقل المتغير
  ///
  /// In ar, this message translates to:
  /// **'الحقل المعدّل'**
  String get changedField;

  /// تسمية القيمة السابقة
  ///
  /// In ar, this message translates to:
  /// **'القيمة السابقة'**
  String get oldValue;

  /// تسمية القيمة الجديدة
  ///
  /// In ar, this message translates to:
  /// **'القيمة الجديدة'**
  String get newValue;

  /// تنبيه عدم وجود فروق
  ///
  /// In ar, this message translates to:
  /// **'لا توجد حقول متغيرة مسجلة'**
  String get noChangesDetected;

  /// عنوان خلو سجل التدقيق
  ///
  /// In ar, this message translates to:
  /// **'لا توجد عمليات مسجلة'**
  String get noAuditRecords;

  /// وصف خلو سجل التدقيق
  ///
  /// In ar, this message translates to:
  /// **'لم يتم العثور على سجلات تدقيق تطابق معايير التصفية المحددة'**
  String get noAuditRecordsSubtitle;

  /// زر تصفية الفترة الزمنية
  ///
  /// In ar, this message translates to:
  /// **'الفترة الزمنية'**
  String get filterByDateRange;

  /// عنوان تنبيه التحديث الاختياري
  ///
  /// In ar, this message translates to:
  /// **'تحديث جديد متوفر'**
  String get updateAvailableTitle;

  /// عنوان تنبيه التحديث الإجباري
  ///
  /// In ar, this message translates to:
  /// **'تحديث إلزامي مطلوب'**
  String get updateRequiredTitle;

  /// زر التحديث الآن
  ///
  /// In ar, this message translates to:
  /// **'تحديث الآن'**
  String get updateNowButton;

  /// زر تأجيل التحديث
  ///
  /// In ar, this message translates to:
  /// **'لاحقاً'**
  String get updateLaterButton;

  /// عنوان ملاحظات الإصدار
  ///
  /// In ar, this message translates to:
  /// **'ما الجديد في هذا التحديث:'**
  String get whatsNewInUpdate;

  /// تسمية الإصدار الحالي
  ///
  /// In ar, this message translates to:
  /// **'الإصدار الحالي: {version}'**
  String currentVersionLabel(String version);

  /// تسمية الإصدار الجديد
  ///
  /// In ar, this message translates to:
  /// **'الإصدار الجديد: {version}'**
  String newVersionLabel(String version);

  /// تنبيه التحديث الإجباري
  ///
  /// In ar, this message translates to:
  /// **'هذا التحديث ضروري لمواصلة استخدام التطبيق بأمان واستقرار.'**
  String get updateMandatoryNotice;

  /// عنوان تقرير نشاط المعلمين
  ///
  /// In ar, this message translates to:
  /// **'نشاط وانضباط المعلمين'**
  String get teacherActivityTitle;

  /// وصف تقرير نشاط المعلمين
  ///
  /// In ar, this message translates to:
  /// **'متابعة انتظام أخذ الحضور وعمليات التسميع المسجلة لكل معلم'**
  String get teacherActivitySubtitle;

  /// نسبة انتظام الحضور
  ///
  /// In ar, this message translates to:
  /// **'انتظام الحضور: {recorded} من {expected} يوم دوام'**
  String attendanceRegularity(int recorded, int expected);

  /// عدد عمليات التسميع
  ///
  /// In ar, this message translates to:
  /// **'عمليات التسميع: {count}'**
  String recitationsTotalCount(int count);

  /// حالة منتظم للمعلم
  ///
  /// In ar, this message translates to:
  /// **'منتظم'**
  String get statusRegular;

  /// حالة متأخر للمعلم
  ///
  /// In ar, this message translates to:
  /// **'متأخر في الحضور'**
  String get statusDelayed;

  /// حالة منقطع للمعلم
  ///
  /// In ar, this message translates to:
  /// **'منقطع'**
  String get statusInactive;

  /// تاريخ آخر نشاط للمعلم
  ///
  /// In ar, this message translates to:
  /// **'آخر نشاط: {date}'**
  String lastActiveDate(String date);

  /// عنوان خلو نشاط المعلمين
  ///
  /// In ar, this message translates to:
  /// **'لا توجد بيانات نشاط'**
  String get noTeacherActivity;

  /// وصف خلو نشاط المعلمين
  ///
  /// In ar, this message translates to:
  /// **'لم يتم تسجيل أي حضور أو تسميع من قِبل المعلمين في الفترة المحددة'**
  String get noTeacherActivitySubtitle;

  /// عنوان عام للحالة الفارغة
  ///
  /// In ar, this message translates to:
  /// **'لا توجد بيانات'**
  String get emptyStateGenericTitle;

  /// وصف عام للحالة الفارغة
  ///
  /// In ar, this message translates to:
  /// **'لم يتم العثور على أية عناصر لعرضها حالياً'**
  String get emptyStateGenericSubtitle;

  /// عنوان خلو قائمة الطلبة
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد طلبة مسجلون'**
  String get emptyStudentsList;

  /// وصف خلو قائمة الطلبة
  ///
  /// In ar, this message translates to:
  /// **'أضف طلبة جدد أو قم باستيرادهم من ملف إكسل للبدء'**
  String get emptyStudentsListSubtitle;

  /// عنوان خلو البحث
  ///
  /// In ar, this message translates to:
  /// **'لا توجد نتائج مطابقة'**
  String get emptySearchTitle;

  /// وصف خلو البحث
  ///
  /// In ar, this message translates to:
  /// **'تأكد من صحة كلمات البحث أو قم بإعادة ضبط الفلاتر'**
  String get emptySearchSubtitle;

  /// عنوان خلو سجل حضور الطالب
  ///
  /// In ar, this message translates to:
  /// **'لا توجد سجلات حضور سابقة'**
  String get emptyAttendanceHistory;

  /// وصف خلو سجل حضور الطالب
  ///
  /// In ar, this message translates to:
  /// **'لم تسجل أية جلسات حضور سابقة لهذا الطالب حتى الآن'**
  String get emptyAttendanceHistorySubtitle;

  /// عنوان خلو سجل تسميع الطالب
  ///
  /// In ar, this message translates to:
  /// **'لا توجد سجلات تسميع سابقة'**
  String get emptyRecitationHistory;

  /// وصف خلو سجل تسميع الطالب
  ///
  /// In ar, this message translates to:
  /// **'لم يتم تسجيل أية مقاطع تسميع سابقة لهذا الطالب'**
  String get emptyRecitationHistorySubtitle;

  /// زر أو مؤشر تحميل المزيد
  ///
  /// In ar, this message translates to:
  /// **'تحميل المزيد...'**
  String get loadMore;

  /// إشعار اكتمال تحميل القائمة
  ///
  /// In ar, this message translates to:
  /// **'تم عرض جميع السجلات'**
  String get allLoaded;

  /// عنوان شاشة الملف الشخصي
  ///
  /// In ar, this message translates to:
  /// **'الملف الشخصي'**
  String get profileTitle;

  /// رسالة نجاح تحديث الصورة الرمزية
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث الصورة الشخصية بنجاح'**
  String get avatarUpdatedSuccess;

  /// خيار التقاط صورة
  ///
  /// In ar, this message translates to:
  /// **'التقاط صورة بالكاميرا'**
  String get takePhotoAction;

  /// خيار اختيار صورة من المعرض
  ///
  /// In ar, this message translates to:
  /// **'اختيار من المعرض'**
  String get chooseFromGalleryAction;

  /// عنوان شاشة قص الصورة الشخصية
  ///
  /// In ar, this message translates to:
  /// **'قص الصورة الشخصية'**
  String get cropImageTitle;

  /// تلميح توضيحي لقص الصورة المربعة
  ///
  /// In ar, this message translates to:
  /// **'اسحب وحدد الجزء المربع المطلوب إظهاره من الصورة'**
  String get cropImageHint;

  /// زر تأكيد قص الصورة
  ///
  /// In ar, this message translates to:
  /// **'تأكيد القص'**
  String get confirmCropAction;

  /// رسالة معالجة قص الصورة
  ///
  /// In ar, this message translates to:
  /// **'جاري معالجة الصورة...'**
  String get cropProcessing;

  /// رسالة خطأ عند فشل قص الصورة
  ///
  /// In ar, this message translates to:
  /// **'تعذر قص الصورة، يرجى المحاولة مرة أخرى'**
  String get cropFailedError;

  /// زر إعادة ضبط مساحة القص
  ///
  /// In ar, this message translates to:
  /// **'إعادة التعيين'**
  String get resetCropAction;

  /// رسالة نجاح حفظ الملف الشخصي
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ تعديلات الملف الشخصي بنجاح'**
  String get profileSavedSuccess;

  /// زر حفظ تعديلات الملف الشخصي
  ///
  /// In ar, this message translates to:
  /// **'حفظ التغييرات'**
  String get saveProfileChangesButton;

  /// عنوان قسم البيانات الشخصية
  ///
  /// In ar, this message translates to:
  /// **'البيانات الشخصية'**
  String get personalInfoSection;

  /// عنوان قسم الأمان
  ///
  /// In ar, this message translates to:
  /// **'الأمان وكلمة السر'**
  String get securitySectionTitle;

  /// تسمية حقل الواتساب
  ///
  /// In ar, this message translates to:
  /// **'رقم الواتساب'**
  String get whatsappLabel;

  /// تسمية حقل النبذة
  ///
  /// In ar, this message translates to:
  /// **'النبذة التعريفية'**
  String get bioLabel;

  /// تلميح حقل النبذة
  ///
  /// In ar, this message translates to:
  /// **'اكتب نبذة مختصرة عنك...'**
  String get bioHint;

  /// رسالة خطأ تنسيق اسم المستخدم
  ///
  /// In ar, this message translates to:
  /// **'اسم المستخدم يجب أن يتكون من 3-30 حرفاً إنجليزياً أو أرقاماً أو _'**
  String get errorInvalidUsernameFormat;

  /// تسمية الحلقة المسندة
  ///
  /// In ar, this message translates to:
  /// **'الحلقة المسندة'**
  String get assignedClassLabel;

  /// عنوان حوار تسجيل تلميذ جديد
  ///
  /// In ar, this message translates to:
  /// **'تسجيل تلميذ جديد في الحلقة'**
  String get registerStudentDialogTitle;

  /// زر إضافة تلميذ للحلقة
  ///
  /// In ar, this message translates to:
  /// **'إضافة تلميذ للحلقة'**
  String get registerStudentButton;

  /// تسمية اسم التلميذ الكامل
  ///
  /// In ar, this message translates to:
  /// **'اسم التلميذ الكامل'**
  String get studentFullNameLabel;

  /// رسالة قصر الاسم
  ///
  /// In ar, this message translates to:
  /// **'الاسم يجب ألا يقل عن 3 أحرف'**
  String get errorNameTooShort;

  /// تسمية تاريخ الميلاد
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الميلاد'**
  String get birthDateLabel;

  /// تلميح اختيار التاريخ
  ///
  /// In ar, this message translates to:
  /// **'اختر التاريخ'**
  String get selectDateHint;

  /// تسمية اسم ولي الأمر
  ///
  /// In ar, this message translates to:
  /// **'اسم ولي الأمر'**
  String get guardianNameLabel;

  /// تسمية هاتف ولي الأمر
  ///
  /// In ar, this message translates to:
  /// **'هاتف ولي الأمر'**
  String get guardianPhoneLabel;

  /// تنبيه تسجيل الطالب المعلق
  ///
  /// In ar, this message translates to:
  /// **'سيتم إرسال طلب تسجيل التلميذ إلى الشيخ المدير للاعتماد قبل تفعيله في الحلقة.'**
  String get pendingApprovalNotice;

  /// زر إرسال طلب التسجيل
  ///
  /// In ar, this message translates to:
  /// **'إرسال طلب التسجيل'**
  String get submitRegistrationButton;

  /// عنوان نجاح إرسال طلب التسجيل
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال الطلب'**
  String get registrationSubmittedTitle;

  /// نص رسالة نجاح إرسال طلب التسجيل
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال طلب تسجيل التلميذ بنجاح. سيتم تفعيله فور اعتماد الشيخ المدير.'**
  String get registrationSubmittedMessage;

  /// عنوان شاشة مراجعة طلبات التسجيل المعلقة
  ///
  /// In ar, this message translates to:
  /// **'طلبات التسجيل المعلقة'**
  String get pendingApprovalsSheetTitle;

  /// وصف شاشة طلبات التسجيل المعلقة
  ///
  /// In ar, this message translates to:
  /// **'مراجعة واعتماد طلبات تسجيل الطلبة المرفوعة من المعلمين'**
  String get pendingApprovalsSheetSubtitle;

  /// عنوان خلو طلبات التسجيل المعلقة
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طلبات معلقة'**
  String get noPendingApprovalsTitle;

  /// وصف خلو طلبات التسجيل المعلقة
  ///
  /// In ar, this message translates to:
  /// **'تمت معالجة كافة طلبات تسجيل الطلبة بنجاح'**
  String get noPendingApprovalsSubtitle;

  /// رسالة نجاح اعتماد الطالب
  ///
  /// In ar, this message translates to:
  /// **'تم اعتماد تسجيل الطالب {name} بنجاح'**
  String studentApprovedSuccess(String name);

  /// إشعار رفض تسجيل الطالب
  ///
  /// In ar, this message translates to:
  /// **'تم رفض طلب تسجيل الطالب {name}'**
  String studentRejectedNotice(String name);

  /// عنوان حوار رفض طلب التسجيل
  ///
  /// In ar, this message translates to:
  /// **'رفض طلب التسجيل'**
  String get rejectRegistrationDialogTitle;

  /// رسالة تأكيد رفض تسجيل التلميذ
  ///
  /// In ar, this message translates to:
  /// **'هل أنت متأكد من رفض تسجيل التلميذ {name}؟'**
  String rejectRegistrationDialogMessage(String name);

  /// زر الرفض
  ///
  /// In ar, this message translates to:
  /// **'رفض'**
  String get rejectButton;

  /// زر القبول
  ///
  /// In ar, this message translates to:
  /// **'قبول واعتماد'**
  String get approveButton;

  /// شارة بانتظار الاعتماد
  ///
  /// In ar, this message translates to:
  /// **'بانتظار الاعتماد'**
  String get pendingApprovalBadge;

  /// تلميح زر الاتصال
  ///
  /// In ar, this message translates to:
  /// **'اتصال'**
  String get callPhone;

  /// تسمية تاريخ تقديم الطلب
  ///
  /// In ar, this message translates to:
  /// **'تاريخ تقديم الطلب'**
  String get registrationDateLabel;

  /// عنوان تنبيه الطلبات المعلقة
  ///
  /// In ar, this message translates to:
  /// **'طلبات تسجيل معلقة ({count})'**
  String pendingRegistrationsAlertTitle(int count);

  /// وصف تنبيه الطلبات المعلقة
  ///
  /// In ar, this message translates to:
  /// **'يوجد طلبات تسجيل جديدة بحاجة إلى مراجعتك واعتمادها'**
  String get pendingRegistrationsAlertSubtitle;

  /// زر مراجعة الطلبات
  ///
  /// In ar, this message translates to:
  /// **'مراجعة الطلبات'**
  String get reviewRequestsButton;

  /// عدد الطلبة بانتظار الاعتماد
  ///
  /// In ar, this message translates to:
  /// **'طلبة بانتظار الاعتماد ({count})'**
  String pendingApprovalStudentsCount(int count);

  /// زر الاتصال بالمعلم
  ///
  /// In ar, this message translates to:
  /// **'اتصال هاتفياً'**
  String get callTeacherButton;

  /// زر مراسلة المعلم على الواتساب
  ///
  /// In ar, this message translates to:
  /// **'مراسلة واتساب'**
  String get whatsappButton;

  /// خيار عرض بيانات تواصل المعلم
  ///
  /// In ar, this message translates to:
  /// **'بيانات التواصل'**
  String get viewTeacherContact;

  /// تسمية حقل الاسم الكامل
  ///
  /// In ar, this message translates to:
  /// **'الاسم الكامل'**
  String get fullName;

  /// تسمية حقل رقم الهاتف
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف'**
  String get phone;

  /// رسالة خطأ تحميل البيانات
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ أثناء تحميل البيانات'**
  String get errorLoadingData;

  /// شعار شاشة الترحيب
  ///
  /// In ar, this message translates to:
  /// **'متابعة الحفظ بإتقان'**
  String get welcomeTagline;

  /// زر الدخول كمدير
  ///
  /// In ar, this message translates to:
  /// **'الدخول كمدير'**
  String get loginAsAdmin;

  /// وصف بطاقة الدخول كمدير
  ///
  /// In ar, this message translates to:
  /// **'لوحة المتابعة والتقارير وإدارة الحلقات'**
  String get loginAsAdminSubtitle;

  /// زر الدخول كمعلم
  ///
  /// In ar, this message translates to:
  /// **'الدخول كمعلم'**
  String get loginAsTeacher;

  /// وصف بطاقة الدخول كمعلم
  ///
  /// In ar, this message translates to:
  /// **'الحضور والتسميع وطلبة حلقتك'**
  String get loginAsTeacherSubtitle;

  /// رابط تغيير الدور
  ///
  /// In ar, this message translates to:
  /// **'تغيير الدور'**
  String get changeRole;

  /// رسالة توجيهية عند نسيان كلمة السر
  ///
  /// In ar, this message translates to:
  /// **'نسيت كلمة السر؟ تواصل مع المدير لإعادة تعيينها'**
  String get forgotPasswordContactAdmin;

  /// تنبيه عدم تطابق الدور: الحساب معلم
  ///
  /// In ar, this message translates to:
  /// **'هذا الحساب مسجَّل كمعلم، اختر «الدخول كمعلم»'**
  String get roleMismatchExpectedTeacher;

  /// تنبيه عدم تطابق الدور: الحساب مدير
  ///
  /// In ar, this message translates to:
  /// **'هذا الحساب مسجَّل كمدير، اختر «الدخول كمدير»'**
  String get roleMismatchExpectedAdmin;

  /// رقم إصدار التطبيق
  ///
  /// In ar, this message translates to:
  /// **'الإصدار {version}'**
  String appVersionLabel(String version);

  /// عنوان شاشة معرض نظام التصميم
  ///
  /// In ar, this message translates to:
  /// **'معرض نظام التصميم'**
  String get designGalleryTitle;

  /// المظهر الفاتح
  ///
  /// In ar, this message translates to:
  /// **'المظهر الفاتح'**
  String get themeModeLight;

  /// المظهر الداكن
  ///
  /// In ar, this message translates to:
  /// **'المظهر الداكن'**
  String get themeModeDark;

  /// مظهر النظام التلقائي
  ///
  /// In ar, this message translates to:
  /// **'حسب النظام'**
  String get themeModeSystem;

  /// زر تراجع في الرسائل
  ///
  /// In ar, this message translates to:
  /// **'تراجع'**
  String get undoAction;

  /// زر تأكيد
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get confirmAction;

  /// زر تأكيد إجراء تدميري
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الإجراء'**
  String get destructiveConfirmAction;

  /// شريط لم يسجل الحضور
  ///
  /// In ar, this message translates to:
  /// **'لم يُسجَّل الحضور'**
  String get attendanceNotRecorded;

  /// عنوان الطلبة الذين لم يسمعوا اليوم
  ///
  /// In ar, this message translates to:
  /// **'لم يسمّع بعد'**
  String get studentsNotRecitedTitle;

  /// عنوان الطلبة الذين سمعوا اليوم
  ///
  /// In ar, this message translates to:
  /// **'سمّع اليوم'**
  String get studentsRecitedTodayTitle;

  /// زر ابدأ من حيث انتهى
  ///
  /// In ar, this message translates to:
  /// **'ابدأ من حيث انتهى'**
  String get startFromWhereHeStopped;

  /// ملخص نطاق الآيات
  ///
  /// In ar, this message translates to:
  /// **'{ayahCount} آية · {thumnCount} أثمان · الحزب {hizb}'**
  String ayahRangeSummary(int ayahCount, int thumnCount, int hizb);

  /// تسمية بداية النطاق
  ///
  /// In ar, this message translates to:
  /// **'من سورة / آية'**
  String get recitationFromLabel;

  /// تسمية نهاية النطاق
  ///
  /// In ar, this message translates to:
  /// **'إلى سورة / آية'**
  String get recitationToLabel;

  /// درجة التقييم
  ///
  /// In ar, this message translates to:
  /// **'{score} درجة'**
  String gradeScoreLabel(int score);

  /// تبويب اليوم
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get navTeacherToday;

  /// تبويب الحضور
  ///
  /// In ar, this message translates to:
  /// **'الحضور'**
  String get navTeacherAttendance;

  /// تبويب التسميع
  ///
  /// In ar, this message translates to:
  /// **'التسميع'**
  String get navTeacherRecitation;

  /// تبويب طلبتي
  ///
  /// In ar, this message translates to:
  /// **'طلبتي'**
  String get navTeacherStudents;

  /// تبويب التقارير
  ///
  /// In ar, this message translates to:
  /// **'التقارير'**
  String get navReports;

  /// تبويب الرئيسية للمدير
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get navAdminHome;

  /// تبويب الطلبة للمدير
  ///
  /// In ar, this message translates to:
  /// **'الطلبة'**
  String get navAdminStudents;

  /// تبويب الطبقات للمدير
  ///
  /// In ar, this message translates to:
  /// **'الطبقات'**
  String get navAdminClasses;

  /// تبويب المزيد
  ///
  /// In ar, this message translates to:
  /// **'المزيد'**
  String get navAdminMore;

  /// خيار إدارة المعلمين
  ///
  /// In ar, this message translates to:
  /// **'إدارة المعلمين'**
  String get adminMoreTeachers;

  /// خيار إعدادات المدرسة
  ///
  /// In ar, this message translates to:
  /// **'إعدادات المدرسة'**
  String get adminMoreSettings;

  /// خيار العطل
  ///
  /// In ar, this message translates to:
  /// **'العطل والإجازات'**
  String get adminMoreHolidays;

  /// خيار سلم التقييم
  ///
  /// In ar, this message translates to:
  /// **'سلّم التقييم'**
  String get adminMoreGrades;

  /// خيار سجل العمليات
  ///
  /// In ar, this message translates to:
  /// **'سجل العمليات'**
  String get adminMoreAuditLog;

  /// خيار نشاط المعلمين
  ///
  /// In ar, this message translates to:
  /// **'نشاط المعلمين'**
  String get adminMoreTeacherActivity;

  /// خيار استيراد الطلبة
  ///
  /// In ar, this message translates to:
  /// **'استيراد الطلبة'**
  String get adminMoreStudentImport;

  /// خيار حسابي
  ///
  /// In ar, this message translates to:
  /// **'حسابي والملف الشخصي'**
  String get adminMoreProfile;

  /// خيار المظهر
  ///
  /// In ar, this message translates to:
  /// **'المظهر والعرض'**
  String get adminMoreTheme;

  /// اسم المدرسة في الشاشة الترحيبية
  ///
  /// In ar, this message translates to:
  /// **'مدرسة الشيخ الحاج عبد الحي داحيا'**
  String get welcomeSchoolName;

  /// الترحم على الشيخ الحاج عبد الحي داحيا
  ///
  /// In ar, this message translates to:
  /// **'رحمه الله تعالى'**
  String get welcomeSchoolHonorific;

  /// الوصف الترحيبي للمدرسة القرآنية
  ///
  /// In ar, this message translates to:
  /// **'للتعليم القرآني — رواية ورش عن نافع'**
  String get welcomeSchoolSubtitle;

  /// تسمية قسم إسناد الحلقات عند إنشاء معلم جديد
  ///
  /// In ar, this message translates to:
  /// **'إسناد الحلقات للمعلم (اختياري، حد أقصى حلقتين)'**
  String get assignClassesWhenCreatingLabel;

  /// تنبيه للمعلم عند عدم وجود حلقة مسندة له
  ///
  /// In ar, this message translates to:
  /// **'لم يتم إسناد أي حلقة لحسابك بعد. يرجى مراجعة إدارة المدرسة لإسناد حلقة قبل تسجيل الطلبة.'**
  String get noAssignedClassWarning;

  /// رسالة تأكيد إعادة تعيين كلمة سر المعلم
  ///
  /// In ar, this message translates to:
  /// **'هل تريد إنشاء كلمة سر مؤقتة جديدة للمعلم: {name}؟ سيُلزم بتغييرها عند أول دخول.'**
  String confirmResetTeacherPassword(String name);

  /// مؤشر إعادة تعيين كلمة سر المعلم
  ///
  /// In ar, this message translates to:
  /// **'جاري إعادة تعيين كلمة السر...'**
  String get resettingTeacherPassword;

  /// عنوان كلمة السر المؤقتة الجديدة
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر المؤقتة الجديدة:'**
  String get newTempPasswordLabel;

  /// تلميح زر خيارات المعلم
  ///
  /// In ar, this message translates to:
  /// **'خيارات المعلم'**
  String get teacherOptionsTooltip;

  /// تسمية اسم المعلم متبوعة بنقطتين
  ///
  /// In ar, this message translates to:
  /// **'اسم المعلم: '**
  String get teacherNameColonLabel;

  /// تسمية اسم المستخدم متبوعة بنقطتين
  ///
  /// In ar, this message translates to:
  /// **'اسم المستخدم: '**
  String get usernameColonLabel;

  /// تسمية كلمة السر المؤقتة متبوعة بنقطتين
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر المؤقتة: '**
  String get tempPasswordColonLabel;

  /// نص مشاركة بيانات حساب المعلم الجديد
  ///
  /// In ar, this message translates to:
  /// **'بيانات دخول تطبيق إتقان:\nالمعلم: {name}\nاسم المستخدم: {username}\nكلمة السر المؤقتة: {password}'**
  String credentialsShareBody(String name, String username, String password);

  /// خطأ تحقق صيغة اسم المستخدم
  ///
  /// In ar, this message translates to:
  /// **'يجب أن يكون 3-30 حرفاً إنجليزياً أو أرقام'**
  String get usernameAlphanumericError;

  /// رسالة عدم كفاية البيانات لرسم منحنى الجودة
  ///
  /// In ar, this message translates to:
  /// **'لا توجد بيانات كافية لرسم منحنى الجودة لهذا الطالب'**
  String get insufficientQualityData;

  /// رسالة عدم وجود تسميعات مسجلة في الأسبوع المحدد
  ///
  /// In ar, this message translates to:
  /// **'لا توجد تسميعات مسجلة في هذا الأسبوع'**
  String get noRecitationsThisWeek;

  /// عنوان قسم الإدارة المدرسية في لوحة التحكم
  ///
  /// In ar, this message translates to:
  /// **'الإدارة المدرسية'**
  String get schoolManagementTitle;

  /// وصف خيار التقارير في الإدارة المدرسية
  ///
  /// In ar, this message translates to:
  /// **'تقارير يومية، أسبوعية وشاملة'**
  String get schoolManagementSubtitleReports;

  /// وصف خيار الحلقات في الإدارة المدرسية
  ///
  /// In ar, this message translates to:
  /// **'إدارة الحلقات والطبقات ومستوياتها'**
  String get schoolManagementSubtitleClasses;

  /// وصف خيار المعلمين في الإدارة المدرسية
  ///
  /// In ar, this message translates to:
  /// **'إدارة حسابات المعلمين، وتعيين الحلقات'**
  String get schoolManagementSubtitleTeachers;

  /// زر تحديث البيانات
  ///
  /// In ar, this message translates to:
  /// **'تحديث البيانات'**
  String get refreshDataAction;

  /// رسالة عدم وجود طلبة في الحلقة المحددة
  ///
  /// In ar, this message translates to:
  /// **'لم يتم تعيين أي طلبة لهذه الحلقة بعد'**
  String get noStudentsAssignedToClass;

  /// نص المستوى مع رقم المستوى
  ///
  /// In ar, this message translates to:
  /// **'المستوى {level}'**
  String levelOrderText(int level);

  /// تلميح زر خيارات الحلقة
  ///
  /// In ar, this message translates to:
  /// **'خيارات'**
  String get classOptionsTooltip;

  /// رسالة خطأ عند اختيار نطاق آيات غير سليم
  ///
  /// In ar, this message translates to:
  /// **'نطاق الآيات غير صحيح (يجب أن يكون بين 1 و 6214 وآية البداية تسبق النهاية)'**
  String get invalidAyahRangeError;

  /// خيار فلترة يشمل جميع الحلقات المسندة للمعلم الحالي
  ///
  /// In ar, this message translates to:
  /// **'جميع حلقاتي'**
  String get filterAllMyClasses;

  /// تنبيه يظهر في صفحة التقارير للمعلم الذي لا يملك حلقات مسندة
  ///
  /// In ar, this message translates to:
  /// **'لا توجد حلقات مسندة إليك حالياً لعرض تقاريرها'**
  String get noAssignedClassesReport;

  /// رسالة تنبيه في مصفوفة الحضور عندما لا يكون المعلم قد حدد حلقة
  ///
  /// In ar, this message translates to:
  /// **'يرجى تحديد إحدى حلقاتك من القائمة أعلاه لعرض جدول الحضور'**
  String get selectClassForMatrixTeacher;

  /// نمط اختيار النطاق بالأثمان
  ///
  /// In ar, this message translates to:
  /// **'بالأثمان'**
  String get rangeModeThumn;

  /// نمط اختيار النطاق بالسورة والآيات
  ///
  /// In ar, this message translates to:
  /// **'بالسورة والآيات'**
  String get rangeModeSurahAyah;

  /// نص شريط التنقل بين الأثمان
  ///
  /// In ar, this message translates to:
  /// **'الثمن رقم {number} من 480'**
  String thumnNavigationLabel(int number);

  /// تلميح زر الثمن السابق
  ///
  /// In ar, this message translates to:
  /// **'الثمن السابق'**
  String get thumnPreviousTooltip;

  /// تلميح زر الثمن التالي
  ///
  /// In ar, this message translates to:
  /// **'الثمن التالي'**
  String get thumnNextTooltip;

  /// بادئة بداية النطاق
  ///
  /// In ar, this message translates to:
  /// **'مِن'**
  String get rangeFromPrefix;

  /// بادئة نهاية النطاق
  ///
  /// In ar, this message translates to:
  /// **'إِلَى'**
  String get rangeToPrefix;

  /// عنوان اختيار بداية النطاق
  ///
  /// In ar, this message translates to:
  /// **'اختيار بداية النطاق'**
  String get pickRangeStart;

  /// عنوان اختيار نهاية النطاق
  ///
  /// In ar, this message translates to:
  /// **'اختيار نهاية النطاق'**
  String get pickRangeEnd;

  /// زر تأكيد الاختيار في النافذة المنبثقة
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الاختيار'**
  String get confirmSelection;

  /// تسمية حقل اختيار السورة
  ///
  /// In ar, this message translates to:
  /// **'السورة'**
  String get surahDropdownLabel;

  /// تسمية عداد الآيات في السورة
  ///
  /// In ar, this message translates to:
  /// **'الآية {current} من {total}'**
  String ayahOfTotalLabel(int current, int total);

  /// زر إضافة ثمن واحد
  ///
  /// In ar, this message translates to:
  /// **'+ ثُمُن واحد'**
  String get actionAddOneThumn;

  /// زر إضافة ربع (ثمنان)
  ///
  /// In ar, this message translates to:
  /// **'+ رُبُع (ثمنان)'**
  String get actionAddTwoThumns;

  /// زر إضافة 5 آيات
  ///
  /// In ar, this message translates to:
  /// **'+ 5 آيات'**
  String get actionAddFiveAyahs;

  /// زر إضافة 10 آيات
  ///
  /// In ar, this message translates to:
  /// **'+ 10 آيات'**
  String get actionAddTenAyahs;

  /// دليل خريطة الحفظ: حزب مكتمل
  ///
  /// In ar, this message translates to:
  /// **'مكتمل (8/8)'**
  String get mapLegendCompleted;

  /// دليل خريطة الحفظ: حزب قيد الحفظ
  ///
  /// In ar, this message translates to:
  /// **'قيد الحفظ (1-7)'**
  String get mapLegendInProgress;

  /// دليل خريطة الحفظ: حزب غير مبدوء
  ///
  /// In ar, this message translates to:
  /// **'غير مبدوء'**
  String get mapLegendNotStarted;

  /// وحدة الآية
  ///
  /// In ar, this message translates to:
  /// **'آية'**
  String get unitAyah;

  /// وحدة الثمن
  ///
  /// In ar, this message translates to:
  /// **'ثمن'**
  String get unitThumn;

  /// وحدة الحزب
  ///
  /// In ar, this message translates to:
  /// **'حزب'**
  String get unitHizb;

  /// وحدة الصفحة
  ///
  /// In ar, this message translates to:
  /// **'صفحة'**
  String get unitPage;

  /// زر المسح
  ///
  /// In ar, this message translates to:
  /// **'مسح'**
  String get clearAction;

  /// تلميح زر الإغلاق
  ///
  /// In ar, this message translates to:
  /// **'إغلاق'**
  String get closeTooltip;

  /// نص تلميح البحث
  ///
  /// In ar, this message translates to:
  /// **'بحث...'**
  String get searchHint;

  /// تلميح إظهار كلمة السر
  ///
  /// In ar, this message translates to:
  /// **'إظهار كلمة السر'**
  String get showPasswordTooltip;

  /// تلميح إخفاء كلمة السر
  ///
  /// In ar, this message translates to:
  /// **'إخفاء كلمة السر'**
  String get hidePasswordTooltip;

  /// المظهر التلقائي مختصر
  ///
  /// In ar, this message translates to:
  /// **'تلقائي'**
  String get themeModeAutoShort;

  /// المظهر الفاتح مختصر
  ///
  /// In ar, this message translates to:
  /// **'فاتح'**
  String get themeModeLightShort;

  /// المظهر الداكن مختصر
  ///
  /// In ar, this message translates to:
  /// **'داكن'**
  String get themeModeDarkShort;

  /// تسمية ولي الأمر
  ///
  /// In ar, this message translates to:
  /// **'ولي الأمر'**
  String get guardianLabel;

  /// تسمية تاريخ التسجيل
  ///
  /// In ar, this message translates to:
  /// **'تاريخ التسجيل'**
  String get enrollmentDate;

  /// عرض معدل الطالب في التقارير
  ///
  /// In ar, this message translates to:
  /// **'معدل: {score}'**
  String reportAverageScore(String score);

  /// عرض نسبة الحضور في التقارير
  ///
  /// In ar, this message translates to:
  /// **'حضور: {present}/{total} ({rate}%)'**
  String reportAttendanceRatio(int present, int total, String rate);

  /// عرض عدد التسميعات والآيات الجديدة في التقارير
  ///
  /// In ar, this message translates to:
  /// **'تسميع: {count} ({ayahs} آية جديدة)'**
  String reportRecitationsCount(int count, int ayahs);

  /// رسالة عدم وجود سجلات أداء في تقرير الفترة
  ///
  /// In ar, this message translates to:
  /// **'لا توجد سجلات أداء مسجلة في هذه الفترة'**
  String get emptyPeriodPerformance;

  /// تسمية الثمن والربع في تفاصيل الحزب
  ///
  /// In ar, this message translates to:
  /// **'الثمن {thumn} • الربع {rub}'**
  String thumnAndRubLabel(int thumn, int rub);

  /// نص النطاق الزمني غير المحدد في سجل التدقيق
  ///
  /// In ar, this message translates to:
  /// **'كامل الفترة الزمنية'**
  String get allTimeRange;

  /// تلميح زر إلغاء تصفية التاريخ في سجل التدقيق
  ///
  /// In ar, this message translates to:
  /// **'إلغاء تصفية التاريخ'**
  String get clearDateFilter;

  /// تسمية الفترة المخصصة في التقارير
  ///
  /// In ar, this message translates to:
  /// **'مخصص'**
  String get periodCustom;

  /// عدد الطلبة الذين سمّعوا اليوم في الحلقة
  ///
  /// In ar, this message translates to:
  /// **'سمّعوا: {count}'**
  String recitedCountParam(int count);

  /// وصف بطاقة إدارة الطلبة في لوحة تحكم المدير
  ///
  /// In ar, this message translates to:
  /// **'قائمة الطلبة، البحث، الفلترة، ونقل الحلقات'**
  String get adminStudentsNavSubtitle;

  /// وصف بطاقة استيراد الطلبة في لوحة تحكم المدير
  ///
  /// In ar, this message translates to:
  /// **'استيراد جماعي عبر جداول Excel أو ملفات CSV مع المعاينة'**
  String get adminImportNavSubtitle;

  /// وصف بطاقة الحضور في لوحة تحكم المدير
  ///
  /// In ar, this message translates to:
  /// **'تسجيل وتعديل حضور وغياب طلبة أي طبقة'**
  String get adminAttendanceNavSubtitle;

  /// وصف بطاقة إعدادات المدرسة في لوحة تحكم المدير
  ///
  /// In ar, this message translates to:
  /// **'إعدادات المدرسة، أيام العطل، سلّم التقييم، وسجل التدقيق'**
  String get adminSettingsNavSubtitle;

  /// عنوان شاشة المعلم عندما لا توجد حلقة مسندة
  ///
  /// In ar, this message translates to:
  /// **'لم تُسند أي حلقة لحسابك بعد'**
  String get noClassAssignedTitle;

  /// شرح شاشة المعلم عندما لا توجد حلقة مسندة
  ///
  /// In ar, this message translates to:
  /// **'يرجى التواصل مع إدارة المدرسة لإسناد حلقة لحسابك لتتمكن من تسجيل الحضور والتسميع ومتابعة طلبات الطلبة.'**
  String get noClassAssignedBody;

  /// نص زر تحديث البيانات
  ///
  /// In ar, this message translates to:
  /// **'تحديث البيانات'**
  String get refreshDataButton;

  /// تسمية إحصائية الحاضرين في شاشة المعلم اليومية
  ///
  /// In ar, this message translates to:
  /// **'الحاضرون'**
  String get attendeesStat;

  /// تسمية إحصائية المتبقين في شاشة المعلم اليومية
  ///
  /// In ar, this message translates to:
  /// **'المتبقون'**
  String get remainingStat;

  /// وصف مخطط جودة الحفظ الأسبوعي في ملف الطالب
  ///
  /// In ar, this message translates to:
  /// **'تتبع أسبوعي لمعدل الحفظ والتقييم مع الأخطاء والترددات'**
  String get chartWeeksSubtitle;

  /// إحصائيات الأخطاء والترددات في سجل التسميع
  ///
  /// In ar, this message translates to:
  /// **'أخطاء: {mistakes} • تردد: {hesitations}'**
  String mistakesAndHesitationsParam(int mistakes, int hesitations);

  /// عنوان قسم الملاحظات في ملف الطالب
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات المعلمين والإدارة'**
  String get notesSectionTitle;

  /// نص عدم وجود ملاحظات للطالب
  ///
  /// In ar, this message translates to:
  /// **'لا توجد ملاحظات مدونة'**
  String get noNotesYet;

  /// الاسم الافتراضي لكاتب الملاحظة عند غيابه
  ///
  /// In ar, this message translates to:
  /// **'معلم'**
  String get defaultTeacherAuthor;

  /// رسالة خطأ عدم اختيار أيام الدوام في الإعدادات
  ///
  /// In ar, this message translates to:
  /// **'يجب اختيار يوم واحد على الأقل للدوام الأسبوعي'**
  String get schoolDaysRequiredError;

  /// عنوان قسم الهوية الأساسية في إعدادات المدرسة
  ///
  /// In ar, this message translates to:
  /// **'الهوية الأساسية'**
  String get schoolIdentitySectionTitle;

  /// رسالة التحقق من إدخال اسم المدرسة
  ///
  /// In ar, this message translates to:
  /// **'يرجى إدخال اسم المدرسة'**
  String get schoolNameRequired;

  /// تلميح زر الرجوع للخلف
  ///
  /// In ar, this message translates to:
  /// **'العودة'**
  String get backTooltip;

  /// تلميح زر إضافة تسميع إضافي للمراجعة
  ///
  /// In ar, this message translates to:
  /// **'تسجيل تسميع إضافي (مراجعة)'**
  String get addExtraRecitationTooltip;

  /// تلميح زر تصدير التقرير
  ///
  /// In ar, this message translates to:
  /// **'تصدير التقرير'**
  String get exportReportTooltip;

  /// تلميح الانتقال للفترة السابقة
  ///
  /// In ar, this message translates to:
  /// **'الفترة السابقة'**
  String get previousPeriodTooltip;

  /// تلميح الانتقال للفترة التالية
  ///
  /// In ar, this message translates to:
  /// **'الفترة التالية'**
  String get nextPeriodTooltip;

  /// تلميح زر التعديل
  ///
  /// In ar, this message translates to:
  /// **'تعديل'**
  String get editTooltip;

  /// تلميح قائمة خيارات الطالب
  ///
  /// In ar, this message translates to:
  /// **'خيارات الطالب'**
  String get studentOptionsTooltip;

  /// نص عند عدم وجود حلقات أخرى لترقية الطالب إليها
  ///
  /// In ar, this message translates to:
  /// **'لا توجد حلقات أخرى متاحة للترقية'**
  String get noOtherClassesAvailableForPromotion;

  /// تلميح حقل اختيار الحلقة الجديدة
  ///
  /// In ar, this message translates to:
  /// **'اختر الحلقة الجديدة'**
  String get selectTargetClassHint;

  /// عدد الطلبة المحددين لعملية الترقية
  ///
  /// In ar, this message translates to:
  /// **'عدد الطلبة المحددين: {count}'**
  String selectedStudentsCount(int count);

  /// اسم الطالب مسبوقاً بكلمة الطالب
  ///
  /// In ar, this message translates to:
  /// **'الطالب: {name}'**
  String studentWithColon(String name);

  /// اسم الحلقة مع رقم المستوى
  ///
  /// In ar, this message translates to:
  /// **'{name} (المستوى {level})'**
  String classLevelOrderLabel(String name, int level);

  /// يوم الأحد
  ///
  /// In ar, this message translates to:
  /// **'الأحد'**
  String get daySunday;

  /// يوم الإثنين
  ///
  /// In ar, this message translates to:
  /// **'الإثنين'**
  String get dayMonday;

  /// يوم الثلاثاء
  ///
  /// In ar, this message translates to:
  /// **'الثلاثاء'**
  String get dayTuesday;

  /// يوم الأربعاء
  ///
  /// In ar, this message translates to:
  /// **'الأربعاء'**
  String get dayWednesday;

  /// يوم الخميس
  ///
  /// In ar, this message translates to:
  /// **'الخميس'**
  String get dayThursday;

  /// يوم الجمعة
  ///
  /// In ar, this message translates to:
  /// **'الجمعة'**
  String get dayFriday;

  /// يوم السبت
  ///
  /// In ar, this message translates to:
  /// **'السبت'**
  String get daySaturday;

  /// خيار السبت كبداية أسبوع افتراضية
  ///
  /// In ar, this message translates to:
  /// **'السبت (الافتراضي)'**
  String get saturdayDefault;

  /// عنوان قسم قواعد التعديل والتنبيهات في الإعدادات
  ///
  /// In ar, this message translates to:
  /// **'قواعد التعديل والتنبيهات'**
  String get rulesAndAlertsSectionTitle;

  /// شرح مهلة تعديل السجلات للمعلم
  ///
  /// In ar, this message translates to:
  /// **'يُسمح للمعلم بتعديل وحذف سجلاته خلال هذه المدة فقط، بعدها يصبح التعديل للمدير حصراً.'**
  String get editWindowDaysSubtitle;

  /// شرح تنبيه توالي الغياب
  ///
  /// In ar, this message translates to:
  /// **'يظهر تنبيه في لوحة المدير عند غياب الطالب لعدد متتابع من الأيام.'**
  String get absenceAlertStreakSubtitle;

  /// شرح تنبيه انقطاع التسميع
  ///
  /// In ar, this message translates to:
  /// **'يظهر تنبيه في لوحة المدير عند مرور هذا العدد من الأيام دون تسميع جديد.'**
  String get noRecitationAlertDaysSubtitle;

  /// شرح حساب الغياب بعذر
  ///
  /// In ar, this message translates to:
  /// **'عند التفعيل، تُحسب جلسة «بعذر» ضمن نسب الغياب بدلاً من استثنائها'**
  String get excusedCountsAsAbsentSubtitle;

  /// حالة اجتياز المستوى
  ///
  /// In ar, this message translates to:
  /// **'ناجح'**
  String get gradePassingStatus;

  /// حالة عدم اجتياز المستوى وحاجته للإعادة
  ///
  /// In ar, this message translates to:
  /// **'يحتاج إعادة'**
  String get gradeNeedsRetestStatus;

  /// عرض الرمز التقني وترتيب المستوى
  ///
  /// In ar, this message translates to:
  /// **'الرمز التقني: {code} · الترتيب: {order}'**
  String gradeTechnicalCodeAndOrder(String code, int order);

  /// عنوان حوار تعديل مستوى التقييم
  ///
  /// In ar, this message translates to:
  /// **'تعديل مستوى: {name}'**
  String editGradeLevelTitle(String name);

  /// رسالة التحقق عند ترك حقل الدرجة فارغاً
  ///
  /// In ar, this message translates to:
  /// **'يرجى إدخال الدرجة'**
  String get enterScorePrompt;

  /// رسالة خطأ عند إدخال درجة خارج النطاق 0-100
  ///
  /// In ar, this message translates to:
  /// **'الدرجة يجب أن تكون بين 0 و 100'**
  String get scoreRangeError;

  /// رسالة عند عدم وجود طلبة مسجلين إطلاقاً
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد طلبة مسجلون'**
  String get noStudentsEnrolled;

  /// رسالة عند عدم وجود طلبة في الحلقة المختارة
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد طلبة مسجلون في هذه الحلقة'**
  String get noStudentsInThisClass;

  /// عمود الحضور في جدول مصفوفة الحضور
  ///
  /// In ar, this message translates to:
  /// **'حاضر'**
  String get attendanceColPresent;

  /// عمود الغياب في جدول مصفوفة الحضور
  ///
  /// In ar, this message translates to:
  /// **'غائب'**
  String get attendanceColAbsent;

  /// عمود نسبة الحضور في جدول مصفوفة الحضور
  ///
  /// In ar, this message translates to:
  /// **'النسبة'**
  String get attendanceColRate;

  /// رسالة عند عدم وجود سجلات انتقال سابقة للطالب بين الحلقات
  ///
  /// In ar, this message translates to:
  /// **'لم ينتقل الطالب بين الحلقات بعد'**
  String get studentNoClassTransferHistory;

  /// نص الطالب غير المسند لحلقة في شاشة الملف الشخصي
  ///
  /// In ar, this message translates to:
  /// **'غير معين في حلقة'**
  String get notAssignedToClass;

  /// تسمية عدد الصفحات مع كلمة صفحة
  ///
  /// In ar, this message translates to:
  /// **'{count} صفحة'**
  String pagesCountLabel(int count);

  /// عرض الملاحظة مسبوقة بكلمة ملاحظة
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة: {note}'**
  String noteWithPrefix(String note);

  /// تاريخ النقل واسم المنفذ
  ///
  /// In ar, this message translates to:
  /// **'بتاريخ {date} • بواسطة {author}'**
  String transferDateWithAuthor(String date, String author);

  /// تاريخ النقل فقط
  ///
  /// In ar, this message translates to:
  /// **'بتاريخ {date}'**
  String transferDateOnly(String date);

  /// نص للحلقة غير المحددة في سجل الانتقال
  ///
  /// In ar, this message translates to:
  /// **'غير محدد'**
  String get unspecifiedClass;

  /// نص يظهر عندما لا يكون للمعلم أي نشاط حضور أو تسميع سابق
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد نشاط سابق'**
  String get noPreviousActivity;

  /// قائمة الحلقات المسندة للمعلم
  ///
  /// In ar, this message translates to:
  /// **'الحلقات: {classes}'**
  String assignedClassesList(String classes);

  /// نسبة انتظام حضور المعلم
  ///
  /// In ar, this message translates to:
  /// **'{rate}% انتظام'**
  String attendanceRegularityRate(String rate);

  /// تسمية فرعية لعدد التسميعات المسجلة
  ///
  /// In ar, this message translates to:
  /// **'تسميعات مسجلة'**
  String get recitationsRecordedSubtitle;

  /// رسالة تأكيد نقل مجموعة طلاب
  ///
  /// In ar, this message translates to:
  /// **'سيتم نقل {count} طالباً إلى الحلقة المحددة أدناه:'**
  String bulkMoveConfirmation(int count);

  /// اسم الحلقة مع رقم المستوى
  ///
  /// In ar, this message translates to:
  /// **'{name} (المستوى {level})'**
  String classNameWithLevel(String name, int level);

  /// عنوان بطاقة تفاصيل الأسبوع في مخطط جودة التسميع
  ///
  /// In ar, this message translates to:
  /// **'الأسبوع {week}: {range}'**
  String chartWeekHeader(int week, String range);

  /// إحصائيات نقطة الأسبوع في مخطط جودة التسميع
  ///
  /// In ar, this message translates to:
  /// **'تسميعات: {recitations} • أخطاء: {mistakes} • تردد: {hesitations}'**
  String chartPointStats(int recitations, int mistakes, int hesitations);

  /// اسم مناسبة عيد الاستقلال
  ///
  /// In ar, this message translates to:
  /// **'عيد الاستقلال والشباب'**
  String get holidayIndependenceTitle;

  /// اسم مناسبة ذكرى اندلاع الثورة
  ///
  /// In ar, this message translates to:
  /// **'ذكرى اندلاع الثورة التحريرية'**
  String get holidayRevolutionTitle;

  /// اسم مناسبة عيد العمال
  ///
  /// In ar, this message translates to:
  /// **'عيد العمال'**
  String get holidayLaborTitle;

  /// اسم مناسبة رأس السنة الميلادية
  ///
  /// In ar, this message translates to:
  /// **'رأس السنة الميلادية'**
  String get holidayNewYearTitle;

  /// اسم مناسبة رأس السنة الأمازيغية
  ///
  /// In ar, this message translates to:
  /// **'رأس السنة الأمازيغية (يناير)'**
  String get holidayYennayerTitle;

  /// رمز حاضر المختصر
  ///
  /// In ar, this message translates to:
  /// **'ح'**
  String get attendanceLetterPresent;

  /// رمز غائب المختصر
  ///
  /// In ar, this message translates to:
  /// **'غ'**
  String get attendanceLetterAbsent;

  /// رمز متأخر المختصر
  ///
  /// In ar, this message translates to:
  /// **'م'**
  String get attendanceLetterLate;

  /// رمز معذور المختصر
  ///
  /// In ar, this message translates to:
  /// **'ع'**
  String get attendanceLetterExcused;

  /// تلميح توضيحي لعدم قابلية تعديل اسم المستخدم
  ///
  /// In ar, this message translates to:
  /// **'اسم المستخدم هو معرّف تسجيل الدخول ولا يمكن تعديله'**
  String get usernameReadOnlyHelper;

  /// رسالة خطأ عند فشل تحميل بيانات المصحف
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل بيانات المصحف الشريف'**
  String get quranDataLoadError;

  /// تلميح حقل ملاحظات التسميع
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات حول جودة الحفظ أو أحكام التجويد...'**
  String get recitationNotesHint;

  /// عنوان تفاصيل أداء الطلبة في التقارير
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل أداء الطلبة ({count} طالب)'**
  String studentsPerformanceDetails(int count);

  /// رسالة خطأ عند فشل تحميل جدول الحضور
  ///
  /// In ar, this message translates to:
  /// **'فشل جلب جدول الحضور'**
  String get attendanceMatrixFetchFailed;

  /// رسالة التحقق عند ترك اسم العطلة فارغاً
  ///
  /// In ar, this message translates to:
  /// **'يرجى إدخال اسم العطلة'**
  String get holidayNameRequired;

  /// شارة الحزب المكتمل في خريطة الحفظ
  ///
  /// In ar, this message translates to:
  /// **'كامل'**
  String get completeHizbBadge;

  /// شارة الحلقة المؤرشفة
  ///
  /// In ar, this message translates to:
  /// **'مؤرشفة'**
  String get archivedBadge;

  /// سطر تفاصيل سجل التدقيق
  ///
  /// In ar, this message translates to:
  /// **'{table} · {action} بواسطة {actor}'**
  String auditLogEntrySubtitle(String table, String action, String actor);

  /// نص بديل عند فقدان اسم الطالب أثناء الاستيراد
  ///
  /// In ar, this message translates to:
  /// **'— (اسم مفقود) —'**
  String get missingNamePlaceholder;

  /// حالة السطر الصالح في الاستيراد
  ///
  /// In ar, this message translates to:
  /// **'صالح'**
  String get statusValid;

  /// حالة السطر المحتوي على أخطاء في الاستيراد
  ///
  /// In ar, this message translates to:
  /// **'خطأ'**
  String get statusError;

  /// رسالة خطأ عند تعذر فتح الرابط الخارجي
  ///
  /// In ar, this message translates to:
  /// **'تعذر فتح الرابط المطلوب'**
  String get urlLaunchError;

  /// موضوع مشاركة تقرير المدرسة
  ///
  /// In ar, this message translates to:
  /// **'تقرير مدرسة إتقان القرآنية'**
  String get schoolReportShareSubject;

  /// تسمية الطالب الافتراضية
  ///
  /// In ar, this message translates to:
  /// **'الطالب'**
  String get studentLabel;

  /// رمز أو اختصار وحدة درجات التقييم (درجة)
  ///
  /// In ar, this message translates to:
  /// **'د'**
  String get degreeShortUnit;

  /// عنوان النافذة السفلية لإرسال إشعارات الغياب عبر واتساب
  ///
  /// In ar, this message translates to:
  /// **'إشعار أولياء أمور الغائبين'**
  String get absentWhatsAppSheetTitle;

  /// وصف النافذة السفلية لإشعارات الغياب عبر واتساب
  ///
  /// In ar, this message translates to:
  /// **'تم تسجيل {count} غائب. يمكنك مراسلة كل ولي أمر عبر واتساب:'**
  String absentWhatsAppSheetSubtitle(int count);

  /// زر إرسال إشعار واتساب لولي الأمر
  ///
  /// In ar, this message translates to:
  /// **'إرسال واتساب'**
  String get sendWhatsAppNotice;

  /// شارة تدل على أن المعلم فتح محادثة واتساب لهذا الطالب
  ///
  /// In ar, this message translates to:
  /// **'تم الفتح'**
  String get whatsappOpenedLabel;

  /// رسالة عند عدم توفر رقم هاتف صالح لولي الأمر
  ///
  /// In ar, this message translates to:
  /// **'رقم الولي غير مسجل أو غير صالح'**
  String get noGuardianPhone;

  /// رسالة خطأ عند تعذر فتح رابط واتساب
  ///
  /// In ar, this message translates to:
  /// **'تعذر فتح تطبيق واتساب على هذا الجهاز'**
  String get whatsappLaunchFailed;

  /// تلميح زر واتساب في بطاقة الطالب الغائب
  ///
  /// In ar, this message translates to:
  /// **'إشعار الولي عبر واتساب'**
  String get notifyGuardianWhatsAppTooltip;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
