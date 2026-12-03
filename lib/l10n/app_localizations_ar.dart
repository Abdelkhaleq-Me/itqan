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
  String get errorNoInternet =>
      'لا يوجد اتصال بالإنترنت، يُرجى التحقق من الشبكة';

  @override
  String get errorServerTimeout =>
      'استغرق الخادم وقتاً أطول من المعتاد للاستجابة، جارٍ إعادة المحاولة...';

  @override
  String get errorDatabaseUnavailable =>
      'تعذر الوصول إلى الخادم، يُرجى المحاولة لاحقاً';

  @override
  String get errorProjectPaused =>
      'قاعدة البيانات متوقفة مؤقتاً بسبب عدم النشاط لأكثر من 7 أيام. يرجى من المدير فتح لوحة Supabase والضغط على استئناف (Restore) لإعادة تفعيلها.';

  @override
  String get offlineBannerMessage =>
      'لا يوجد اتصال بالإنترنت (وضع عدم الاتصال)';

  @override
  String get resendAction => 'إعادة الإرسال';

  @override
  String get dismiss => 'إغلاق';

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

  @override
  String get teachersManagement => 'إدارة المعلمين';

  @override
  String get addTeacher => 'إضافة معلم';

  @override
  String get editTeacher => 'تعديل بيانات المعلم';

  @override
  String get assignClasses => 'تعيين الطبقات';

  @override
  String get resetPassword => 'إعادة تعيين كلمة السر';

  @override
  String get disableAccount => 'تعطيل الحساب';

  @override
  String get enableAccount => 'تفعيل الحساب';

  @override
  String get teacherName => 'الاسم الكامل';

  @override
  String get teacherNameHint => 'مثال: الشيخ أحمد البشير';

  @override
  String get teacherUsername => 'اسم المستخدم';

  @override
  String get teacherUsernameHint => 'أحرف لاتينية وأرقام (مثال: ahmed)';

  @override
  String get teacherPhone => 'رقم الهاتف';

  @override
  String get teacherPhoneHint => 'مثال: 0555123456';

  @override
  String get tempPassword => 'كلمة السر المؤقتة (اختياري)';

  @override
  String get tempPasswordHint => 'تترك فارغة لتوليد كلمة سر عشوائية تلقائياً';

  @override
  String get activeTeachers => 'النشطون';

  @override
  String get allTeachers => 'الكل';

  @override
  String get disabledTeachers => 'المعطلون';

  @override
  String get searchTeacherHint => 'ابحث بالاسم أو اسم المستخدم...';

  @override
  String get emptyTeachersTitle => 'لا يوجد معلمون مسجلون';

  @override
  String get emptyTeachersSubtitle =>
      'لم يتم العثور على أي معلمين مطابقين للبحث أو الفلتر المختار.';

  @override
  String get noClassesAssigned => 'لم تُسند أي طبقة بعد';

  @override
  String get assignedClassesTitle => 'الحلقات المسندة';

  @override
  String assignedClassesSubtitle(int count) {
    return 'يمكن للمعلم الإشراف على طبقة واحدة أو طبقتين كحد أقصى ($count/2).';
  }

  @override
  String get errorMaxClassesExceeded =>
      'لا يمكن للمعلم أن يتولى أكثر من طبقتين في نفس الوقت';

  @override
  String get teacherSavedSuccess => 'تم حفظ بيانات المعلم بنجاح';

  @override
  String get teacherCreatedSuccess => 'تم إنشاء حساب المعلم بنجاح';

  @override
  String get classesAssignedSuccess => 'تم تحديث تعيين الطبقات بنجاح';

  @override
  String get passwordResetSuccess => 'تمت إعادة تعيين كلمة السر بنجاح';

  @override
  String get statusUpdatedSuccess => 'تم تعديل حالة الحساب بنجاح';

  @override
  String get credentialsDialogTitle => 'بيانات حساب المعلم الجديد';

  @override
  String get credentialsDialogMessage =>
      'تم إنشاء الحساب بنجاح. يرجى تزويد المعلم بهذه البيانات للدخول لأول مرة:';

  @override
  String get copyCredentials => 'نسخ بيانات الدخول';

  @override
  String get credentialsCopied => 'تم نسخ بيانات الدخول إلى الحافظة';

  @override
  String get close => 'إغلاق';

  @override
  String get studentsManagement => 'إدارة الطلبة';

  @override
  String get addStudent => 'إضافة طالب';

  @override
  String get editStudent => 'تعديل بيانات الطالب';

  @override
  String get moveStudent => 'نقل الطالب';

  @override
  String get moveStudentsBulk => 'نقل المحددين إلى طبقة أخرى';

  @override
  String get studentFullName => 'اسم الطالب الكامل';

  @override
  String get studentFullNameHint => 'مثال: عبد الرحمن محمد';

  @override
  String get birthDate => 'تاريخ الميلاد';

  @override
  String get birthDateHint => 'اختر تاريخ الميلاد';

  @override
  String get guardianName => 'اسم الولي';

  @override
  String get guardianNameHint => 'مثال: محمد عبد الرحمن';

  @override
  String get guardianPhone => 'هاتف الولي';

  @override
  String get guardianPhoneHint => 'مثال: 0666123456';

  @override
  String get studentClass => 'الطبقة';

  @override
  String get unassignedClass => 'غير مسند لطبقة';

  @override
  String get selectTargetClass => 'اختر الحلقة المستهدفة';

  @override
  String get studentStatus => 'حالة الطالب';

  @override
  String get notes => 'ملاحظات';

  @override
  String get notesHint => 'أي ملاحظات إضافية حول الطالب';

  @override
  String get studentSavedSuccess => 'تم حفظ بيانات الطالب بنجاح';

  @override
  String get studentMovedSuccess => 'تم نقل الطالب إلى الطبقة الجديدة بنجاح';

  @override
  String studentsBulkMovedSuccess(int count) {
    return 'تم نقل $count طالباً بنجاح';
  }

  @override
  String get statusChangedSuccess => 'تم تحديث حالة الطالب بنجاح';

  @override
  String get searchStudentHint => 'ابحث باسم الطالب أو رقمه أو ولي أمره...';

  @override
  String get emptyStudentsTitle => 'لا يوجد طلبة مسجلون';

  @override
  String get emptyStudentsSubtitle =>
      'لم يتم العثور على أي طلبة مطابقين للبحث أو الفلتر المختار.';

  @override
  String selectedCount(int count) {
    return 'تم تحديد $count';
  }

  @override
  String get selectAll => 'تحديد الكل';

  @override
  String get clearSelection => 'إلغاء التحديد';

  @override
  String get importStudents => 'استيراد من Excel/CSV';

  @override
  String studentNoPrefix(int no) {
    return 'رقم الطالب #$no';
  }

  @override
  String get importScreenTitle => 'استيراد الطلبة من ملف';

  @override
  String get selectFileButton => 'اختيار ملف Excel أو CSV';

  @override
  String get changeFile => 'تغيير الملف';

  @override
  String get importInstructionsTitle => 'تعليمات ملف الاستيراد';

  @override
  String get importInstructionsBody =>
      'يدعم التطبيق ملفات Excel (.xlsx, .xls) و CSV (.csv). يجب أن يحتوي السطر الأول على ترويسة الأعمدة التالية:';

  @override
  String get colFullNameDesc => '1. الاسم الكامل (إلزامي)';

  @override
  String get colBirthDateDesc =>
      '2. تاريخ الميلاد (اختياري، بصيغة: 2015-05-15 أو 15/05/2015)';

  @override
  String get colGuardianNameDesc => '3. اسم الولي (اختياري)';

  @override
  String get colGuardianPhoneDesc => '4. هاتف الولي (اختياري)';

  @override
  String get colClassNameDesc =>
      '5. الطبقة (اختياري، يطابق اسم طبقة مسجلة، أو يُترك فارغاً)';

  @override
  String totalRows(int count) {
    return 'الإجمالي: $count';
  }

  @override
  String validRows(int count) {
    return 'صالحة: $count';
  }

  @override
  String invalidRows(int count) {
    return 'تحتوي أخطاء: $count';
  }

  @override
  String filterAll(int count) {
    return 'الكل ($count)';
  }

  @override
  String filterValid(int count) {
    return 'الصالح فقط ($count)';
  }

  @override
  String filterErrors(int count) {
    return 'الأخطاء فقط ($count)';
  }

  @override
  String confirmImportButton(int count) {
    return 'تأكيد استيراد ($count) طالباً';
  }

  @override
  String get importingInProgress => 'جاري استيراد الطلبة...';

  @override
  String get importSuccessDialogTitle => 'اكتمل الاستيراد بنجاح';

  @override
  String importSuccessDialogMessage(int count) {
    return 'تم استيراد $count طالباً بنجاح وإضافتهم إلى قاعدة بيانات المدرسة.';
  }

  @override
  String get noFileSelected => 'يرجى اختيار ملف Excel أو CSV للمتابعة';

  @override
  String get errorParsingFile =>
      'تعذّر قراءة الملف المحدد. يرجى التأكد من سلامة الملف وصيغته.';

  @override
  String rowNumberLabel(int number) {
    return 'السطر $number';
  }

  @override
  String get attendanceTitle => 'تسجيل الحضور';

  @override
  String get allStudentsFilter => 'جميع الطلاب';

  @override
  String get attendanceDate => 'تاريخ الحصة';

  @override
  String attendanceSession(int number) {
    return 'الحصة $number';
  }

  @override
  String get allPresentButton => 'الكل حاضر';

  @override
  String get saveAttendance => 'حفظ الحضور';

  @override
  String get savingAttendance => 'جاري حفظ الحضور...';

  @override
  String get attendanceSavedSuccess => 'تم حفظ سجل الحضور بنجاح';

  @override
  String editWindowExpiredNotice(int days) {
    return 'انتهت مهلة السماح بتعديل الحضور لهذا التاريخ ($days أيام). التعديل متاح للمدير فقط.';
  }

  @override
  String get attendanceStatusPresent => 'حاضر';

  @override
  String get attendanceStatusAbsent => 'غائب';

  @override
  String get attendanceStatusLate => 'متأخر';

  @override
  String get attendanceStatusExcused => 'بعذر';

  @override
  String attendanceSummaryTotal(int count) {
    return 'الإجمالي: $count';
  }

  @override
  String attendanceSummaryPresent(int count) {
    return 'حاضر: $count';
  }

  @override
  String attendanceSummaryAbsent(int count) {
    return 'غائب: $count';
  }

  @override
  String attendanceSummaryLate(int count) {
    return 'متأخر: $count';
  }

  @override
  String attendanceSummaryExcused(int count) {
    return 'بعذر: $count';
  }

  @override
  String get todayButton => 'اليوم';

  @override
  String get previousDay => 'اليوم السابق';

  @override
  String get nextDay => 'اليوم التالي';

  @override
  String get attendanceNoteDialogTitle => 'ملاحظة الحضور للطالب';

  @override
  String get attendanceNoteHint => 'سبب الغياب أو التأخر (اختياري)...';

  @override
  String get addNote => 'إضافة ملاحظة';

  @override
  String get editNote => 'تعديل الملاحظة';

  @override
  String get noStudentsInClass => 'لا يوجد طلبة مسجلون في هذه الطبقة';

  @override
  String get errorLoadingAttendance => 'حدث خطأ أثناء تحميل سجل الحضور';

  @override
  String get errorSavingAttendance => 'حدث خطأ أثناء حفظ سجل الحضور';

  @override
  String get takeAttendanceCardTitle => 'أخذ الحضور السريع';

  @override
  String get takeAttendanceCardSubtitle =>
      'تسجيل حضور وغياب طلبة الطبقة بنقرة واحدة';

  @override
  String get recitationTitle => 'تسجيل التسميع';

  @override
  String get editRecitationTitle => 'تعديل التسميع';

  @override
  String get recitationKindLabel => 'نوع التسميع';

  @override
  String get recitationKindNew => 'حفظ جديد';

  @override
  String get recitationKindNearReview => 'مراجعة قريبة';

  @override
  String get recitationKindFarReview => 'مراجعة بعيدة';

  @override
  String get gradeLabel => 'درجة التقييم';

  @override
  String get mistakesLabel => 'الأخطاء';

  @override
  String get hesitationsLabel => 'التردد';

  @override
  String get notesLabel => 'ملاحظات';

  @override
  String get saveRecitation => 'حفظ التسميع';

  @override
  String get savingRecitation => 'جاري حفظ التسميع...';

  @override
  String get recitationSavedSuccess => 'تم تسجيل التسميع بنجاح';

  @override
  String get recitationUpdatedSuccess => 'تم تحديث التسميع بنجاح';

  @override
  String recitationEditWindowExpired(int days) {
    return 'انتهت مهلة تعديل التسميع لهذا التاريخ ($days أيام). التعديل متاح للمدير فقط.';
  }

  @override
  String studentLastPosition(String position) {
    return 'آخر موضع حفظ: $position';
  }

  @override
  String get startRecitation => 'تسميع';

  @override
  String get recitedToday => 'سُمّع اليوم';

  @override
  String get notRecitedToday => 'لم يُسمّع اليوم';

  @override
  String get todayRecitationsTitle => 'سجل تسميع اليوم';

  @override
  String get reportsTitle => 'تقارير المدرسة';

  @override
  String get tabDay => 'يومي';

  @override
  String get tabWeek => 'أسبوعي';

  @override
  String get tabMonth => 'شهري';

  @override
  String get tabCustom => 'مخصص';

  @override
  String get filterClass => 'الحلقة';

  @override
  String get filterAllClasses => 'جميع الحلقات';

  @override
  String get filterStudent => 'الطالب';

  @override
  String get filterAllStudents => 'جميع الطلبة';

  @override
  String get periodSummaryView => 'ملخص الأداء';

  @override
  String get attendanceMatrixView => 'جدول الحضور';

  @override
  String get exportPdf => 'تصدير PDF';

  @override
  String get exportExcel => 'تصدير Excel';

  @override
  String get kpiAttendanceRate => 'نسبة الحضور';

  @override
  String get kpiRecitationsCount => 'عدد التسميعات';

  @override
  String get kpiNewAyahs => 'الآيات المحفوظة';

  @override
  String get kpiAvgScore => 'متوسط التقييم';

  @override
  String get colStudentNo => 'الرقم';

  @override
  String get colStudentName => 'اسم الطالب';

  @override
  String get colClass => 'الحلقة';

  @override
  String get colAttendance => 'الحضور';

  @override
  String get colRecitations => 'التسميع';

  @override
  String get colMemorized => 'الحفظ الجديد';

  @override
  String get colAvgGrade => 'المعدل';

  @override
  String get colMistakes => 'الأخطاء';

  @override
  String get colHesitations => 'التردد';

  @override
  String get studentProfileTitle => 'ملف الطالب';

  @override
  String get tabOverview => 'نظرة عامة';

  @override
  String get tabMemorizationMap => 'خريطة الحفظ';

  @override
  String get tabQualityChart => 'منحنى الجودة';

  @override
  String get tabRecitations => 'سجل التسميع';

  @override
  String get tabAttendance => 'سجل الحضور';

  @override
  String get tabNotesAndHistory => 'الملاحظات والتاريخ';

  @override
  String get studentInfoCard => 'البيانات الأساسية';

  @override
  String get memorizationProgress => 'إنجاز الحفظ لورش';

  @override
  String get memorizedHizbs => 'الأحزاب المكتملة';

  @override
  String get memorizedRubs => 'الأرباع';

  @override
  String get memorizedThumns => 'الأثمان';

  @override
  String get memorizedAyahs => 'الآيات';

  @override
  String get pagesTouched => 'الصفحات المقطوعة';

  @override
  String get lastRecitedAyah => 'آخر آية سُمّعت';

  @override
  String get lastRecitedDate => 'تاريخ آخر تسميع';

  @override
  String get overallQualityTier => 'مستوى الجودة العام';

  @override
  String get chartWeeksTitle => 'منحنى تطور التقييم (12 أسبوعاً)';

  @override
  String get addNoteTitle => 'إضافة ملاحظة على الطالب';

  @override
  String get noteBodyHint => 'اكتب الملاحظة التربوية أو الإدارية هنا...';

  @override
  String get noteAddedSuccess => 'تمت إضافة الملاحظة بنجاح';

  @override
  String get authorLabel => 'الكاتب';

  @override
  String get classHistoryTitle => 'تاريخ التنقل بين الحلقات';

  @override
  String promotedFromTo(String fromClass, String toClass) {
    return 'تم النقل من $fromClass إلى $toClass';
  }

  @override
  String get promoteStudentAction => 'ترقية / نقل الطالب';

  @override
  String get promoteStudentsTitle => 'ترقية الطلبة إلى حلقة جديدة';

  @override
  String get confirmPromote => 'تأكيد الترقية';

  @override
  String studentsPromotedSuccess(int count) {
    return 'تمت ترقية $count طالب بنجاح';
  }

  @override
  String get todaySummary => 'مؤشرات اليوم';

  @override
  String get activeStudentsCount => 'الطلبة النشطون';

  @override
  String get todayAttendanceRate => 'نسبة حضور اليوم';

  @override
  String get todayRecitedCount => 'سمّعوا اليوم';

  @override
  String get weekAvgQuality => 'متوسط جودة الأسبوع';

  @override
  String get alertsSectionTitle => 'التنبيهات والمتابعة الدورية';

  @override
  String get noAlerts =>
      'لا توجد تنبيهات حالياً، جميع الطلبة في حالة متابعة منتظمة';

  @override
  String get viewProfile => 'عرض الملف';

  @override
  String get promoteAction => 'ترقية';

  @override
  String get classesStatusTitle => 'حالة الحلقات اليوم';

  @override
  String presentVsTotal(int present, int total) {
    return '$present من $total حاضر';
  }

  @override
  String hizbNumber(int number) {
    return 'الحزب $number';
  }

  @override
  String thumnNumber(int number) {
    return 'الثمن $number';
  }

  @override
  String rubNumber(int number) {
    return 'الربع $number';
  }

  @override
  String hizbDetailsTitle(int number) {
    return 'تفاصيل الحزب $number لورش';
  }

  @override
  String get thumnMemorized => 'تم حفظه';

  @override
  String get thumnRemaining => 'متبقٍّ';

  @override
  String totalHizbsProgress(int hizbs, int thumns) {
    return 'المحفوظ: $hizbs حزباً و$thumns أثمان من أصل 60 حزباً';
  }

  @override
  String get exportingPdf => 'جاري إعداد ملف PDF...';

  @override
  String get exportingExcel => 'جاري إنشاء جدول Excel...';

  @override
  String get exportSuccess => 'تم إنشاء الملف بنجاح';

  @override
  String get exportFailed => 'فشل تصدير الملف';

  @override
  String get shareReport => 'مشاركة التقرير';

  @override
  String get refresh => 'تحديث';

  @override
  String get noDataAvailable => 'لا توجد بيانات متاحة';

  @override
  String get errorFutureDate =>
      'لا يمكن تسجيل الحضور أو التسميع لتاريخ في المستقبل. يرجى اختيار تاريخ اليوم أو تاريخ سابق ضمن فترة السماح.';

  @override
  String get confirmDeleteRecitationTitle => 'تأكيد حذف التسميع';

  @override
  String get confirmDeleteRecitationMessage =>
      'هل أنت متأكد من حذف سجل التسميع هذا؟ لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get deleteRecitation => 'حذف التسميع';

  @override
  String get recitationDeletedSuccess => 'تم حذف سجل التسميع بنجاح';

  @override
  String get confirmDeleteAttendanceTitle => 'تأكيد حذف سجل الحضور';

  @override
  String confirmDeleteAttendanceMessage(String studentName) {
    return 'هل أنت متأكد من حذف سجل حضور الطالب $studentName؟';
  }

  @override
  String get deleteAttendance => 'حذف الحضور';

  @override
  String get attendanceDeletedSuccess => 'تم حذف سجل الحضور بنجاح';

  @override
  String get classesWithoutAttendanceAlertTitle => 'حلقات لم تسجل الحضور اليوم';

  @override
  String get classesWithoutAttendanceAlertSubtitle =>
      'الحلقات التالية لديها دوام اليوم ولم يتم أخذ حضور طلبتها بعد';

  @override
  String attendanceTakenBadge(int count) {
    return 'سُجِّل الحضور ($count)';
  }

  @override
  String get attendanceNotTakenBadge => 'لم يُسجَّل الحضور';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get schoolSettingsTitle => 'إعدادات المدرسة';

  @override
  String get schoolSettingsSubtitle =>
      'ضبط اسم المدرسة، أيام الدوام، فترات التعديل والتنبيهات';

  @override
  String get schoolNameLabel => 'اسم المدرسة القرآنية';

  @override
  String get schoolNameHint => 'مثال: مدرسة الإتقان القرآنية';

  @override
  String get schoolDaysLabel => 'أيام الدوام الأسبوعي';

  @override
  String get weekStartLabel => 'بداية الأسبوع الدراسي';

  @override
  String get editWindowDaysLabel => 'مدة سماح تعديل المعلم لسجلاته (أيام)';

  @override
  String get absenceAlertStreakLabel => 'عتبة تنبيه الغياب المتتابع (أيام)';

  @override
  String get noRecitationAlertDaysLabel =>
      'عتبة تنبيه الانقطاع عن التسميع (أيام)';

  @override
  String get excusedCountsAsAbsentLabel =>
      'احتساب الغياب بعذر كغياب في الإحصائيات';

  @override
  String get settingsSavedSuccess => 'تم حفظ الإعدادات بنجاح';

  @override
  String get saveSettings => 'حفظ الإعدادات';

  @override
  String get savingSettings => 'جاري حفظ الإعدادات...';

  @override
  String get holidaysTitle => 'العطل والإجازات';

  @override
  String get holidaysSubtitle => 'إدارة قائمة الإجازات الرسمية والعطل المدرسية';

  @override
  String get addHoliday => 'إضافة عطلة';

  @override
  String get holidayDateLabel => 'تاريخ العطلة';

  @override
  String get holidayLabel => 'اسم أو مناسبة العطلة';

  @override
  String get holidayLabelHint => 'مثال: عيد الفطر المبارك';

  @override
  String get confirmDeleteHolidayTitle => 'تأكيد حذف العطلة';

  @override
  String confirmDeleteHolidayMessage(String label, String date) {
    return 'هل أنت متأكد من حذف عطلة «$label» بتاريخ $date؟';
  }

  @override
  String get holidayDeletedSuccess => 'تم حذف العطلة بنجاح';

  @override
  String get holidayAddedSuccess => 'تمت إضافة العطلة بنجاح';

  @override
  String get noHolidaysFound => 'لا توجد عطل مسجلة';

  @override
  String get noHolidaysFoundSubtitle =>
      'يمكنك إضافة أيام الإجازات لتستثنى من حسابات الدوام والحضور';

  @override
  String get holidayTypeSingleDay => 'يوم واحد';

  @override
  String get holidayTypeMultiDay => 'عدة أيام متتالية';

  @override
  String get holidayStartDate => 'تاريخ البداية';

  @override
  String get holidayEndDate => 'تاريخ النهاية';

  @override
  String get holidayIsAnnual => 'عطلة سنوية متكررة';

  @override
  String get holidayIsAnnualSubtitle =>
      'تتكرر تلقائياً كل عام في نفس التاريخ (مثل الأعياد الوطنية)';

  @override
  String get holidayAnnualBadge => 'سنوية متكررة';

  @override
  String holidayExtendedBadge(int count) {
    return 'عطلة ممتدة ($count أيام)';
  }

  @override
  String get holidaySingleDayBadge => 'يوم واحد';

  @override
  String get holidayQuickPresets => 'مناسبات واقتراحات شائعة';

  @override
  String get holidayPresetEidFitr => 'عيد الفطر المبارك';

  @override
  String get holidayPresetEidAdha => 'عيد الأضحى المبارك';

  @override
  String get holidayPresetIndependence => 'عيد الاستقلال (5 جويلية)';

  @override
  String get holidayPresetRevolution => 'ذكرى اندلاع الثورة (1 نوفمبر)';

  @override
  String get holidayPresetLabor => 'عيد العمال (1 ماي)';

  @override
  String get holidayPresetNewYear => 'رأس السنة الميلادية (1 جانفي)';

  @override
  String get holidayPresetYennayer => 'رأس السنة الأمازيغية (12 جانفي)';

  @override
  String get holidayPresetMawlid => 'المولد النبوي الشريف';

  @override
  String holidayDurationDays(int count) {
    return '$count أيام متتالية';
  }

  @override
  String get holidayDurationSingle => 'يوم واحد';

  @override
  String holidayAnnualEveryYear(String date) {
    return 'تتكرر سنوياً في $date';
  }

  @override
  String confirmDeleteHolidayMessageRange(
    String label,
    String start,
    String end,
    int days,
  ) {
    return 'هل أنت متأكد من حذف عطلة «$label» الممتدة من $start إلى $end ($days أيام)؟';
  }

  @override
  String confirmDeleteHolidayMessageAnnual(String label, String date) {
    return 'هل أنت متأكد من حذف العطلة السنوية «$label» بتاريخ $date؟';
  }

  @override
  String get gradeScaleTitle => 'سلّم التقييم';

  @override
  String get gradeScaleSubtitle =>
      'ضبط الدرجات المعيارية وعتبات النجاح لمستويات التسميع';

  @override
  String get minScoreLabel => 'الدرجة المستحقة (من 100)';

  @override
  String get isPassingLabel => 'مستوى ناجح (يحتسب في تقدم الحفظ)';

  @override
  String get gradeScaleSavedSuccess => 'تم تحديث مستوى التقييم بنجاح';

  @override
  String get auditLogTitle => 'سجل التدقيق والعمليات';

  @override
  String get auditLogSubtitle =>
      'تتبع كافة التعديلات وعمليات الحذف التي تمت على النظام';

  @override
  String get filterByTable => 'تصفية حسب السجل';

  @override
  String get allTables => 'جميع الجداول';

  @override
  String get tableAttendance => 'سجل الحضور';

  @override
  String get tableRecitations => 'سجل التسميع';

  @override
  String get tableStudents => 'الطلبة';

  @override
  String get tableClasses => 'الطبقات';

  @override
  String get actionUpdate => 'تعديل';

  @override
  String get actionDelete => 'حذف';

  @override
  String get actionInsert => 'إضافة';

  @override
  String actorLabel(String name) {
    return 'القائم بالعملية: $name';
  }

  @override
  String auditTimeLabel(String time) {
    return 'التوقيت: $time';
  }

  @override
  String get auditDetailsTitle => 'تفاصيل العملية والمقارنة';

  @override
  String get changedField => 'الحقل المعدّل';

  @override
  String get oldValue => 'القيمة السابقة';

  @override
  String get newValue => 'القيمة الجديدة';

  @override
  String get noChangesDetected => 'لا توجد حقول متغيرة مسجلة';

  @override
  String get noAuditRecords => 'لا توجد عمليات مسجلة';

  @override
  String get noAuditRecordsSubtitle =>
      'لم يتم العثور على سجلات تدقيق تطابق معايير التصفية المحددة';

  @override
  String get filterByDateRange => 'الفترة الزمنية';

  @override
  String get updateAvailableTitle => 'تحديث جديد متوفر';

  @override
  String get updateRequiredTitle => 'تحديث إلزامي مطلوب';

  @override
  String get updateNowButton => 'تحديث الآن';

  @override
  String get updateLaterButton => 'لاحقاً';

  @override
  String get whatsNewInUpdate => 'ما الجديد في هذا التحديث:';

  @override
  String currentVersionLabel(String version) {
    return 'الإصدار الحالي: $version';
  }

  @override
  String newVersionLabel(String version) {
    return 'الإصدار الجديد: $version';
  }

  @override
  String get updateMandatoryNotice =>
      'هذا التحديث ضروري لمواصلة استخدام التطبيق بأمان واستقرار.';

  @override
  String get teacherActivityTitle => 'نشاط وانضباط المعلمين';

  @override
  String get teacherActivitySubtitle =>
      'متابعة انتظام أخذ الحضور وعمليات التسميع المسجلة لكل معلم';

  @override
  String attendanceRegularity(int recorded, int expected) {
    return 'انتظام الحضور: $recorded من $expected يوم دوام';
  }

  @override
  String recitationsTotalCount(int count) {
    return 'عمليات التسميع: $count';
  }

  @override
  String get statusRegular => 'منتظم';

  @override
  String get statusDelayed => 'متأخر في الحضور';

  @override
  String get statusInactive => 'منقطع';

  @override
  String lastActiveDate(String date) {
    return 'آخر نشاط: $date';
  }

  @override
  String get noTeacherActivity => 'لا توجد بيانات نشاط';

  @override
  String get noTeacherActivitySubtitle =>
      'لم يتم تسجيل أي حضور أو تسميع من قِبل المعلمين في الفترة المحددة';

  @override
  String get emptyStateGenericTitle => 'لا توجد بيانات';

  @override
  String get emptyStateGenericSubtitle =>
      'لم يتم العثور على أية عناصر لعرضها حالياً';

  @override
  String get emptyStudentsList => 'لا يوجد طلبة مسجلون';

  @override
  String get emptyStudentsListSubtitle =>
      'أضف طلبة جدد أو قم باستيرادهم من ملف إكسل للبدء';

  @override
  String get emptySearchTitle => 'لا توجد نتائج مطابقة';

  @override
  String get emptySearchSubtitle =>
      'تأكد من صحة كلمات البحث أو قم بإعادة ضبط الفلاتر';

  @override
  String get emptyAttendanceHistory => 'لا توجد سجلات حضور سابقة';

  @override
  String get emptyAttendanceHistorySubtitle =>
      'لم تسجل أية جلسات حضور سابقة لهذا الطالب حتى الآن';

  @override
  String get emptyRecitationHistory => 'لا توجد سجلات تسميع سابقة';

  @override
  String get emptyRecitationHistorySubtitle =>
      'لم يتم تسجيل أية مقاطع تسميع سابقة لهذا الطالب';

  @override
  String get loadMore => 'تحميل المزيد...';

  @override
  String get allLoaded => 'تم عرض جميع السجلات';

  @override
  String get profileTitle => 'الملف الشخصي';

  @override
  String get avatarUpdatedSuccess => 'تم تحديث الصورة الشخصية بنجاح';

  @override
  String get takePhotoAction => 'التقاط صورة بالكاميرا';

  @override
  String get chooseFromGalleryAction => 'اختيار من المعرض';

  @override
  String get cropImageTitle => 'قص الصورة الشخصية';

  @override
  String get cropImageHint => 'اسحب وحدد الجزء المربع المطلوب إظهاره من الصورة';

  @override
  String get confirmCropAction => 'تأكيد القص';

  @override
  String get cropProcessing => 'جاري معالجة الصورة...';

  @override
  String get cropFailedError => 'تعذر قص الصورة، يرجى المحاولة مرة أخرى';

  @override
  String get resetCropAction => 'إعادة التعيين';

  @override
  String get profileSavedSuccess => 'تم حفظ تعديلات الملف الشخصي بنجاح';

  @override
  String get saveProfileChangesButton => 'حفظ التغييرات';

  @override
  String get personalInfoSection => 'البيانات الشخصية';

  @override
  String get securitySectionTitle => 'الأمان وكلمة السر';

  @override
  String get whatsappLabel => 'رقم الواتساب';

  @override
  String get bioLabel => 'النبذة التعريفية';

  @override
  String get bioHint => 'اكتب نبذة مختصرة عنك...';

  @override
  String get errorInvalidUsernameFormat =>
      'اسم المستخدم يجب أن يتكون من 3-30 حرفاً إنجليزياً أو أرقاماً أو _';

  @override
  String get assignedClassLabel => 'الحلقة المسندة';

  @override
  String get registerStudentDialogTitle => 'تسجيل تلميذ جديد في الحلقة';

  @override
  String get registerStudentButton => 'إضافة تلميذ للحلقة';

  @override
  String get studentFullNameLabel => 'اسم التلميذ الكامل';

  @override
  String get errorNameTooShort => 'الاسم يجب ألا يقل عن 3 أحرف';

  @override
  String get birthDateLabel => 'تاريخ الميلاد';

  @override
  String get selectDateHint => 'اختر التاريخ';

  @override
  String get guardianNameLabel => 'اسم ولي الأمر';

  @override
  String get guardianPhoneLabel => 'هاتف ولي الأمر';

  @override
  String get pendingApprovalNotice =>
      'سيتم إرسال طلب تسجيل التلميذ إلى الشيخ المدير للاعتماد قبل تفعيله في الحلقة.';

  @override
  String get submitRegistrationButton => 'إرسال طلب التسجيل';

  @override
  String get registrationSubmittedTitle => 'تم إرسال الطلب';

  @override
  String get registrationSubmittedMessage =>
      'تم إرسال طلب تسجيل التلميذ بنجاح. سيتم تفعيله فور اعتماد الشيخ المدير.';

  @override
  String get pendingApprovalsSheetTitle => 'طلبات التسجيل المعلقة';

  @override
  String get pendingApprovalsSheetSubtitle =>
      'مراجعة واعتماد طلبات تسجيل الطلبة المرفوعة من المعلمين';

  @override
  String get noPendingApprovalsTitle => 'لا توجد طلبات معلقة';

  @override
  String get noPendingApprovalsSubtitle =>
      'تمت معالجة كافة طلبات تسجيل الطلبة بنجاح';

  @override
  String studentApprovedSuccess(String name) {
    return 'تم اعتماد تسجيل الطالب $name بنجاح';
  }

  @override
  String studentRejectedNotice(String name) {
    return 'تم رفض طلب تسجيل الطالب $name';
  }

  @override
  String get rejectRegistrationDialogTitle => 'رفض طلب التسجيل';

  @override
  String rejectRegistrationDialogMessage(String name) {
    return 'هل أنت متأكد من رفض تسجيل التلميذ $name؟';
  }

  @override
  String get rejectButton => 'رفض';

  @override
  String get approveButton => 'قبول واعتماد';

  @override
  String get pendingApprovalBadge => 'بانتظار الاعتماد';

  @override
  String get callPhone => 'اتصال';

  @override
  String get registrationDateLabel => 'تاريخ تقديم الطلب';

  @override
  String pendingRegistrationsAlertTitle(int count) {
    return 'طلبات تسجيل معلقة ($count)';
  }

  @override
  String get pendingRegistrationsAlertSubtitle =>
      'يوجد طلبات تسجيل جديدة بحاجة إلى مراجعتك واعتمادها';

  @override
  String get reviewRequestsButton => 'مراجعة الطلبات';

  @override
  String pendingApprovalStudentsCount(int count) {
    return 'طلبة بانتظار الاعتماد ($count)';
  }

  @override
  String get callTeacherButton => 'اتصال هاتفياً';

  @override
  String get whatsappButton => 'مراسلة واتساب';

  @override
  String get viewTeacherContact => 'بيانات التواصل';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get phone => 'رقم الهاتف';

  @override
  String get errorLoadingData => 'حدث خطأ أثناء تحميل البيانات';

  @override
  String get welcomeTagline => 'متابعة الحفظ بإتقان';

  @override
  String get loginAsAdmin => 'الدخول كمدير';

  @override
  String get loginAsAdminSubtitle => 'لوحة المتابعة والتقارير وإدارة الحلقات';

  @override
  String get loginAsTeacher => 'الدخول كمعلم';

  @override
  String get loginAsTeacherSubtitle => 'الحضور والتسميع وطلبة حلقتك';

  @override
  String get changeRole => 'تغيير الدور';

  @override
  String get forgotPasswordContactAdmin =>
      'نسيت كلمة السر؟ تواصل مع المدير لإعادة تعيينها';

  @override
  String get roleMismatchExpectedTeacher =>
      'هذا الحساب مسجَّل كمعلم، اختر «الدخول كمعلم»';

  @override
  String get roleMismatchExpectedAdmin =>
      'هذا الحساب مسجَّل كمدير، اختر «الدخول كمدير»';

  @override
  String appVersionLabel(String version) {
    return 'الإصدار $version';
  }

  @override
  String get designGalleryTitle => 'معرض نظام التصميم';

  @override
  String get themeModeLight => 'المظهر الفاتح';

  @override
  String get themeModeDark => 'المظهر الداكن';

  @override
  String get themeModeSystem => 'حسب النظام';

  @override
  String get undoAction => 'تراجع';

  @override
  String get confirmAction => 'تأكيد';

  @override
  String get destructiveConfirmAction => 'تأكيد الإجراء';

  @override
  String get attendanceNotRecorded => 'لم يُسجَّل الحضور';

  @override
  String get studentsNotRecitedTitle => 'لم يسمّع بعد';

  @override
  String get studentsRecitedTodayTitle => 'سمّع اليوم';

  @override
  String get startFromWhereHeStopped => 'ابدأ من حيث انتهى';

  @override
  String ayahRangeSummary(int ayahCount, int thumnCount, int hizb) {
    return '$ayahCount آية · $thumnCount أثمان · الحزب $hizb';
  }

  @override
  String get recitationFromLabel => 'من سورة / آية';

  @override
  String get recitationToLabel => 'إلى سورة / آية';

  @override
  String gradeScoreLabel(int score) {
    return '$score درجة';
  }

  @override
  String get navTeacherToday => 'اليوم';

  @override
  String get navTeacherAttendance => 'الحضور';

  @override
  String get navTeacherRecitation => 'التسميع';

  @override
  String get navTeacherStudents => 'طلبتي';

  @override
  String get navReports => 'التقارير';

  @override
  String get navAdminHome => 'الرئيسية';

  @override
  String get navAdminStudents => 'الطلبة';

  @override
  String get navAdminClasses => 'الطبقات';

  @override
  String get navAdminMore => 'المزيد';

  @override
  String get adminMoreTeachers => 'إدارة المعلمين';

  @override
  String get adminMoreSettings => 'إعدادات المدرسة';

  @override
  String get adminMoreHolidays => 'العطل والإجازات';

  @override
  String get adminMoreGrades => 'سلّم التقييم';

  @override
  String get adminMoreAuditLog => 'سجل العمليات';

  @override
  String get adminMoreTeacherActivity => 'نشاط المعلمين';

  @override
  String get adminMoreStudentImport => 'استيراد الطلبة';

  @override
  String get adminMoreProfile => 'حسابي والملف الشخصي';

  @override
  String get adminMoreTheme => 'المظهر والعرض';

  @override
  String get welcomeSchoolName => 'مدرسة الشيخ الحاج عبد الحي داحيا';

  @override
  String get welcomeSchoolHonorific => 'رحمه الله تعالى';

  @override
  String get welcomeSchoolSubtitle => 'للتعليم القرآني — رواية ورش عن نافع';

  @override
  String get assignClassesWhenCreatingLabel =>
      'إسناد الحلقات للمعلم (اختياري، حد أقصى حلقتين)';

  @override
  String get noAssignedClassWarning =>
      'لم يتم إسناد أي حلقة لحسابك بعد. يرجى مراجعة إدارة المدرسة لإسناد حلقة قبل تسجيل الطلبة.';

  @override
  String confirmResetTeacherPassword(String name) {
    return 'هل تريد إنشاء كلمة سر مؤقتة جديدة للمعلم: $name؟ سيُلزم بتغييرها عند أول دخول.';
  }

  @override
  String get resettingTeacherPassword => 'جاري إعادة تعيين كلمة السر...';

  @override
  String get newTempPasswordLabel => 'كلمة السر المؤقتة الجديدة:';

  @override
  String get teacherOptionsTooltip => 'خيارات المعلم';

  @override
  String get teacherNameColonLabel => 'اسم المعلم: ';

  @override
  String get usernameColonLabel => 'اسم المستخدم: ';

  @override
  String get tempPasswordColonLabel => 'كلمة السر المؤقتة: ';

  @override
  String credentialsShareBody(String name, String username, String password) {
    return 'بيانات دخول تطبيق إتقان:\nالمعلم: $name\nاسم المستخدم: $username\nكلمة السر المؤقتة: $password';
  }

  @override
  String get usernameAlphanumericError =>
      'يجب أن يكون 3-30 حرفاً إنجليزياً أو أرقام';

  @override
  String get insufficientQualityData =>
      'لا توجد بيانات كافية لرسم منحنى الجودة لهذا الطالب';

  @override
  String get noRecitationsThisWeek => 'لا توجد تسميعات مسجلة في هذا الأسبوع';

  @override
  String get schoolManagementTitle => 'الإدارة المدرسية';

  @override
  String get schoolManagementSubtitleReports => 'تقارير يومية، أسبوعية وشاملة';

  @override
  String get schoolManagementSubtitleClasses =>
      'إدارة الحلقات والطبقات ومستوياتها';

  @override
  String get schoolManagementSubtitleTeachers =>
      'إدارة حسابات المعلمين، وتعيين الحلقات';

  @override
  String get refreshDataAction => 'تحديث البيانات';

  @override
  String get noStudentsAssignedToClass =>
      'لم يتم تعيين أي طلبة لهذه الحلقة بعد';

  @override
  String levelOrderText(int level) {
    return 'المستوى $level';
  }

  @override
  String get classOptionsTooltip => 'خيارات';

  @override
  String get invalidAyahRangeError =>
      'نطاق الآيات غير صحيح (يجب أن يكون بين 1 و 6214 وآية البداية تسبق النهاية)';

  @override
  String get filterAllMyClasses => 'جميع حلقاتي';

  @override
  String get noAssignedClassesReport =>
      'لا توجد حلقات مسندة إليك حالياً لعرض تقاريرها';

  @override
  String get selectClassForMatrixTeacher =>
      'يرجى تحديد إحدى حلقاتك من القائمة أعلاه لعرض جدول الحضور';

  @override
  String get rangeModeThumn => 'بالأثمان';

  @override
  String get rangeModeSurahAyah => 'بالسورة والآيات';

  @override
  String thumnNavigationLabel(int number) {
    return 'الثمن رقم $number من 480';
  }

  @override
  String get thumnPreviousTooltip => 'الثمن السابق';

  @override
  String get thumnNextTooltip => 'الثمن التالي';

  @override
  String get rangeFromPrefix => 'مِن';

  @override
  String get rangeToPrefix => 'إِلَى';

  @override
  String get pickRangeStart => 'اختيار بداية النطاق';

  @override
  String get pickRangeEnd => 'اختيار نهاية النطاق';

  @override
  String get confirmSelection => 'تأكيد الاختيار';

  @override
  String get surahDropdownLabel => 'السورة';

  @override
  String ayahOfTotalLabel(int current, int total) {
    return 'الآية $current من $total';
  }

  @override
  String get actionAddOneThumn => '+ ثُمُن واحد';

  @override
  String get actionAddTwoThumns => '+ رُبُع (ثمنان)';

  @override
  String get actionAddFiveAyahs => '+ 5 آيات';

  @override
  String get actionAddTenAyahs => '+ 10 آيات';

  @override
  String get mapLegendCompleted => 'مكتمل (8/8)';

  @override
  String get mapLegendInProgress => 'قيد الحفظ (1-7)';

  @override
  String get mapLegendNotStarted => 'غير مبدوء';

  @override
  String get unitAyah => 'آية';

  @override
  String get unitThumn => 'ثمن';

  @override
  String get unitHizb => 'حزب';

  @override
  String get unitPage => 'صفحة';

  @override
  String get clearAction => 'مسح';

  @override
  String get closeTooltip => 'إغلاق';

  @override
  String get searchHint => 'بحث...';

  @override
  String get showPasswordTooltip => 'إظهار كلمة السر';

  @override
  String get hidePasswordTooltip => 'إخفاء كلمة السر';

  @override
  String get themeModeAutoShort => 'تلقائي';

  @override
  String get themeModeLightShort => 'فاتح';

  @override
  String get themeModeDarkShort => 'داكن';

  @override
  String get guardianLabel => 'ولي الأمر';

  @override
  String get enrollmentDate => 'تاريخ التسجيل';

  @override
  String reportAverageScore(String score) {
    return 'معدل: $score';
  }

  @override
  String reportAttendanceRatio(int present, int total, String rate) {
    return 'حضور: $present/$total ($rate%)';
  }

  @override
  String reportRecitationsCount(int count, int ayahs) {
    return 'تسميع: $count ($ayahs آية جديدة)';
  }

  @override
  String get emptyPeriodPerformance => 'لا توجد سجلات أداء مسجلة في هذه الفترة';

  @override
  String thumnAndRubLabel(int thumn, int rub) {
    return 'الثمن $thumn • الربع $rub';
  }

  @override
  String get allTimeRange => 'كامل الفترة الزمنية';

  @override
  String get clearDateFilter => 'إلغاء تصفية التاريخ';

  @override
  String get periodCustom => 'مخصص';

  @override
  String recitedCountParam(int count) {
    return 'سمّعوا: $count';
  }

  @override
  String get adminStudentsNavSubtitle =>
      'قائمة الطلبة، البحث، الفلترة، ونقل الحلقات';

  @override
  String get adminImportNavSubtitle =>
      'استيراد جماعي عبر جداول Excel أو ملفات CSV مع المعاينة';

  @override
  String get adminAttendanceNavSubtitle =>
      'تسجيل وتعديل حضور وغياب طلبة أي طبقة';

  @override
  String get adminSettingsNavSubtitle =>
      'إعدادات المدرسة، أيام العطل، سلّم التقييم، وسجل التدقيق';

  @override
  String get noClassAssignedTitle => 'لم تُسند أي حلقة لحسابك بعد';

  @override
  String get noClassAssignedBody =>
      'يرجى التواصل مع إدارة المدرسة لإسناد حلقة لحسابك لتتمكن من تسجيل الحضور والتسميع ومتابعة طلبات الطلبة.';

  @override
  String get refreshDataButton => 'تحديث البيانات';

  @override
  String get attendeesStat => 'الحاضرون';

  @override
  String get remainingStat => 'المتبقون';

  @override
  String get chartWeeksSubtitle =>
      'تتبع أسبوعي لمعدل الحفظ والتقييم مع الأخطاء والترددات';

  @override
  String mistakesAndHesitationsParam(int mistakes, int hesitations) {
    return 'أخطاء: $mistakes • تردد: $hesitations';
  }

  @override
  String get notesSectionTitle => 'ملاحظات المعلمين والإدارة';

  @override
  String get noNotesYet => 'لا توجد ملاحظات مدونة';

  @override
  String get defaultTeacherAuthor => 'معلم';

  @override
  String get schoolDaysRequiredError =>
      'يجب اختيار يوم واحد على الأقل للدوام الأسبوعي';

  @override
  String get schoolIdentitySectionTitle => 'الهوية الأساسية';

  @override
  String get schoolNameRequired => 'يرجى إدخال اسم المدرسة';

  @override
  String get backTooltip => 'العودة';

  @override
  String get addExtraRecitationTooltip => 'تسجيل تسميع إضافي (مراجعة)';

  @override
  String get exportReportTooltip => 'تصدير التقرير';

  @override
  String get previousPeriodTooltip => 'الفترة السابقة';

  @override
  String get nextPeriodTooltip => 'الفترة التالية';

  @override
  String get editTooltip => 'تعديل';

  @override
  String get studentOptionsTooltip => 'خيارات الطالب';

  @override
  String get noOtherClassesAvailableForPromotion =>
      'لا توجد حلقات أخرى متاحة للترقية';

  @override
  String get selectTargetClassHint => 'اختر الحلقة الجديدة';

  @override
  String selectedStudentsCount(int count) {
    return 'عدد الطلبة المحددين: $count';
  }

  @override
  String studentWithColon(String name) {
    return 'الطالب: $name';
  }

  @override
  String classLevelOrderLabel(String name, int level) {
    return '$name (المستوى $level)';
  }

  @override
  String get daySunday => 'الأحد';

  @override
  String get dayMonday => 'الإثنين';

  @override
  String get dayTuesday => 'الثلاثاء';

  @override
  String get dayWednesday => 'الأربعاء';

  @override
  String get dayThursday => 'الخميس';

  @override
  String get dayFriday => 'الجمعة';

  @override
  String get daySaturday => 'السبت';

  @override
  String get saturdayDefault => 'السبت (الافتراضي)';

  @override
  String get rulesAndAlertsSectionTitle => 'قواعد التعديل والتنبيهات';

  @override
  String get editWindowDaysSubtitle =>
      'يُسمح للمعلم بتعديل وحذف سجلاته خلال هذه المدة فقط، بعدها يصبح التعديل للمدير حصراً.';

  @override
  String get absenceAlertStreakSubtitle =>
      'يظهر تنبيه في لوحة المدير عند غياب الطالب لعدد متتابع من الأيام.';

  @override
  String get noRecitationAlertDaysSubtitle =>
      'يظهر تنبيه في لوحة المدير عند مرور هذا العدد من الأيام دون تسميع جديد.';

  @override
  String get excusedCountsAsAbsentSubtitle =>
      'عند التفعيل، تُحسب جلسة «بعذر» ضمن نسب الغياب بدلاً من استثنائها';

  @override
  String get gradePassingStatus => 'ناجح';

  @override
  String get gradeNeedsRetestStatus => 'يحتاج إعادة';

  @override
  String gradeTechnicalCodeAndOrder(String code, int order) {
    return 'الرمز التقني: $code · الترتيب: $order';
  }

  @override
  String editGradeLevelTitle(String name) {
    return 'تعديل مستوى: $name';
  }

  @override
  String get enterScorePrompt => 'يرجى إدخال الدرجة';

  @override
  String get scoreRangeError => 'الدرجة يجب أن تكون بين 0 و 100';

  @override
  String get noStudentsEnrolled => 'لا يوجد طلبة مسجلون';

  @override
  String get noStudentsInThisClass => 'لا يوجد طلبة مسجلون في هذه الحلقة';

  @override
  String get attendanceColPresent => 'حاضر';

  @override
  String get attendanceColAbsent => 'غائب';

  @override
  String get attendanceColRate => 'النسبة';

  @override
  String get studentNoClassTransferHistory => 'لم ينتقل الطالب بين الحلقات بعد';

  @override
  String get notAssignedToClass => 'غير معين في حلقة';

  @override
  String pagesCountLabel(int count) {
    return '$count صفحة';
  }

  @override
  String noteWithPrefix(String note) {
    return 'ملاحظة: $note';
  }

  @override
  String transferDateWithAuthor(String date, String author) {
    return 'بتاريخ $date • بواسطة $author';
  }

  @override
  String transferDateOnly(String date) {
    return 'بتاريخ $date';
  }

  @override
  String get unspecifiedClass => 'غير محدد';

  @override
  String get noPreviousActivity => 'لا يوجد نشاط سابق';

  @override
  String assignedClassesList(String classes) {
    return 'الحلقات: $classes';
  }

  @override
  String attendanceRegularityRate(String rate) {
    return '$rate% انتظام';
  }

  @override
  String get recitationsRecordedSubtitle => 'تسميعات مسجلة';

  @override
  String bulkMoveConfirmation(int count) {
    return 'سيتم نقل $count طالباً إلى الحلقة المحددة أدناه:';
  }

  @override
  String classNameWithLevel(String name, int level) {
    return '$name (المستوى $level)';
  }

  @override
  String chartWeekHeader(int week, String range) {
    return 'الأسبوع $week: $range';
  }

  @override
  String chartPointStats(int recitations, int mistakes, int hesitations) {
    return 'تسميعات: $recitations • أخطاء: $mistakes • تردد: $hesitations';
  }

  @override
  String get holidayIndependenceTitle => 'عيد الاستقلال والشباب';

  @override
  String get holidayRevolutionTitle => 'ذكرى اندلاع الثورة التحريرية';

  @override
  String get holidayLaborTitle => 'عيد العمال';

  @override
  String get holidayNewYearTitle => 'رأس السنة الميلادية';

  @override
  String get holidayYennayerTitle => 'رأس السنة الأمازيغية (يناير)';

  @override
  String get attendanceLetterPresent => 'ح';

  @override
  String get attendanceLetterAbsent => 'غ';

  @override
  String get attendanceLetterLate => 'م';

  @override
  String get attendanceLetterExcused => 'ع';

  @override
  String get usernameReadOnlyHelper =>
      'اسم المستخدم هو معرّف تسجيل الدخول ولا يمكن تعديله';

  @override
  String get quranDataLoadError => 'تعذر تحميل بيانات المصحف الشريف';

  @override
  String get recitationNotesHint =>
      'ملاحظات حول جودة الحفظ أو أحكام التجويد...';

  @override
  String studentsPerformanceDetails(int count) {
    return 'تفاصيل أداء الطلبة ($count طالب)';
  }

  @override
  String get attendanceMatrixFetchFailed => 'فشل جلب جدول الحضور';

  @override
  String get holidayNameRequired => 'يرجى إدخال اسم العطلة';

  @override
  String get completeHizbBadge => 'كامل';

  @override
  String get archivedBadge => 'مؤرشفة';

  @override
  String auditLogEntrySubtitle(String table, String action, String actor) {
    return '$table · $action بواسطة $actor';
  }

  @override
  String get missingNamePlaceholder => '— (اسم مفقود) —';

  @override
  String get statusValid => 'صالح';

  @override
  String get statusError => 'خطأ';

  @override
  String get urlLaunchError => 'تعذر فتح الرابط المطلوب';

  @override
  String get schoolReportShareSubject => 'تقرير مدرسة إتقان القرآنية';

  @override
  String get studentLabel => 'الطالب';

  @override
  String get degreeShortUnit => 'د';

  @override
  String get absentWhatsAppSheetTitle => 'إشعار أولياء أمور الغائبين';

  @override
  String absentWhatsAppSheetSubtitle(int count) {
    return 'تم تسجيل $count غائب. يمكنك مراسلة كل ولي أمر عبر واتساب:';
  }

  @override
  String get sendWhatsAppNotice => 'إرسال واتساب';

  @override
  String get whatsappOpenedLabel => 'تم الفتح';

  @override
  String get noGuardianPhone => 'رقم الولي غير مسجل أو غير صالح';

  @override
  String get whatsappLaunchFailed => 'تعذر فتح تطبيق واتساب على هذا الجهاز';

  @override
  String get notifyGuardianWhatsAppTooltip => 'إشعار الولي عبر واتساب';
}
