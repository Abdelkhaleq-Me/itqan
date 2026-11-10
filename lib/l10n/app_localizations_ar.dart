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
  String get assignedClassesTitle => 'تعيين الطبقات للمعلم';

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
  String get notesLabel => 'ملاحظات إضافية';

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
}
