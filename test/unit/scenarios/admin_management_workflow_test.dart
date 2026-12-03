import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/core/design_system/app_theme.dart';
import 'package:itqan/features/auth/domain/models/auth_state.dart';
import 'package:itqan/features/auth/domain/models/user_profile.dart';
import 'package:itqan/features/auth/domain/models/user_role.dart';
import 'package:itqan/features/auth/presentation/providers/auth_provider.dart';
import 'package:itqan/features/classes/data/classes_repository.dart';
import 'package:itqan/features/classes/domain/models/class_model.dart';
import 'package:itqan/features/classes/presentation/screens/classes_list_screen.dart';
import 'package:itqan/features/dashboard/data/dashboard_repository.dart';
import 'package:itqan/features/dashboard/domain/models/dashboard_metrics_model.dart';
import 'package:itqan/features/dashboard/domain/models/student_alert_model.dart';
import 'package:itqan/features/dashboard/presentation/screens/admin_dashboard_screen.dart';
import 'package:itqan/features/dashboard/presentation/widgets/pending_approvals_sheet.dart';
import 'package:itqan/features/settings/data/settings_repository.dart';
import 'package:itqan/features/settings/domain/models/audit_log_model.dart';
import 'package:itqan/features/settings/domain/models/grade_scale_model.dart';
import 'package:itqan/features/settings/domain/models/holiday_model.dart';
import 'package:itqan/features/settings/domain/models/school_settings_model.dart';
import 'package:itqan/features/settings/presentation/screens/school_settings_screen.dart';
import 'package:itqan/features/students/data/students_repository.dart';
import 'package:itqan/features/students/domain/models/student_model.dart';
import 'package:itqan/features/students/domain/models/student_status.dart';
import 'package:itqan/features/teachers/data/teachers_repository.dart';
import 'package:itqan/features/teachers/domain/models/teacher_model.dart';
import 'package:itqan/features/teachers/presentation/screens/assign_classes_dialog.dart';
import 'package:itqan/features/teachers/presentation/screens/teachers_list_screen.dart';
import 'package:itqan/l10n/app_localizations.dart';

class _FakeDashboardRepository implements DashboardRepository {
  DashboardMetricsModel metrics = DashboardMetricsModel(
    date: DateTime.now(),
    weekStart: DateTime.now().subtract(const Duration(days: 3)),
    weekEnd: DateTime.now().add(const Duration(days: 3)),
    totalActiveStudents: 50,
    presentToday: 45,
    absentToday: 3,
    lateToday: 2,
    excusedToday: 0,
    attendanceRate: 90.0,
    recitedToday: 35,
    totalRecitationsToday: 35,
    weekAvgGrade: 88.5,
    classes: [],
    classesWithoutAttendance: [],
  );

  List<StudentAlertModel> alerts = const [
    StudentAlertModel(
      studentId: 'student_alert_1',
      studentNo: 1,
      studentName: 'محمد أمين الجزائري',
      classId: 'class_1',
      className: 'حلقة الفرقان',
      alertType: 'consecutive_absence',
      title: 'غياب متتابع',
      message: 'غائب منذ 3 أيام متتالية',
      severity: 'danger',
    ),
  ];

  @override
  Future<DashboardMetricsModel> fetchDashboardToday({DateTime? date}) async =>
      metrics;

  @override
  Future<List<StudentAlertModel>> fetchStudentAlerts({String? classId}) async =>
      alerts;
}

class _FakeStudentsRepository implements StudentsRepository {
  List<StudentModel> pendingStudents = [];
  String? lastApprovedStudentId;
  String? lastAction;

  @override
  Future<List<StudentModel>> fetchPendingStudents() async => pendingStudents;

  @override
  Future<void> approveStudentRegistration({
    required String studentId,
    required String action,
  }) async {
    lastApprovedStudentId = studentId;
    lastAction = action;
    pendingStudents.removeWhere((s) => s.id == studentId);
  }

  @override
  Future<List<StudentModel>> fetchStudents({
    String? classId,
    StudentStatus? status,
    String? searchQuery,
    int? limit,
    int? offset,
  }) async => [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeClassesRepository implements ClassesRepository {
  List<ClassModel> classes = [];
  ClassModel? lastCreated;

  @override
  Future<List<ClassModel>> fetchClasses({
    bool? isActive,
    String? searchQuery,
  }) async {
    return classes.where((c) {
      if (isActive != null && c.isActive != isActive) return false;
      if (searchQuery != null && searchQuery.isNotEmpty) {
        if (!c.name.contains(searchQuery)) return false;
      }
      return true;
    }).toList();
  }

  @override
  Future<ClassModel> createClass({
    required String name,
    required int levelOrder,
    String? description,
    int? targetFromAyahId,
    int? targetToAyahId,
  }) async {
    final newClass = ClassModel(
      id: 'class_new_${classes.length + 1}',
      name: name,
      levelOrder: levelOrder,
      description: description,
      targetFromAyahId: targetFromAyahId,
      targetToAyahId: targetToAyahId,
      assignedTeacherNames: [],
      assignedTeacherIds: [],
    );
    lastCreated = newClass;
    classes.add(newClass);
    return newClass;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeTeachersRepository implements TeachersRepository {
  List<TeacherModel> teachers = [];
  bool assignClassesCalled = false;
  List<String>? lastAssignedClassIds;

  @override
  Future<List<TeacherModel>> fetchTeachers({
    bool? isActive,
    String? searchQuery,
  }) async {
    return teachers.where((t) {
      if (isActive != null && t.isActive != isActive) return false;
      if (searchQuery != null && searchQuery.isNotEmpty) {
        if (!t.fullName.contains(searchQuery) &&
            !t.username.contains(searchQuery)) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  @override
  Future<Map<String, dynamic>> createTeacher({
    required String username,
    required String fullName,
    String? phone,
    String? tempPassword,
  }) async {
    final newTeacher = TeacherModel(
      id: 'teacher_${teachers.length + 1}',
      fullName: fullName,
      username: username,
      phone: phone,
    );
    teachers.add(newTeacher);
    return {'success': true, 'temp_password': tempPassword ?? 'Temp@123'};
  }

  @override
  Future<void> assignTeacherClasses({
    required String teacherId,
    required List<String> classIds,
  }) async {
    assignClassesCalled = true;
    lastAssignedClassIds = List.from(classIds);
    final index = teachers.indexWhere((t) => t.id == teacherId);
    if (index != -1) {
      teachers[index] = teachers[index].copyWith(
        assignedClasses: classIds
            .map<TeacherAssignedClass>(
              (id) => TeacherAssignedClass(classId: id, className: 'حلقة $id'),
            )
            .toList(),
      );
    }
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSettingsRepository implements SettingsRepository {
  SchoolSettingsModel settings = const SchoolSettingsModel(
    schoolName: 'مدرسة الإتقان القرآنية',
    schoolDays: [0, 1, 2, 3, 4],
  );
  SchoolSettingsModel? lastUpdatedSettings;

  @override
  Future<SchoolSettingsModel> fetchSchoolSettings() async => settings;

  @override
  Future<void> updateSchoolSettings(SchoolSettingsModel newSettings) async {
    lastUpdatedSettings = newSettings;
    settings = newSettings;
  }

  @override
  Future<List<HolidayModel>> fetchHolidays({int? year}) async => [];

  @override
  Future<void> addHoliday(DateTime date, String label) async {}

  @override
  Future<void> saveHoliday(HolidayModel holiday) async {}

  @override
  Future<void> deleteHoliday(DateTime date) async {}

  @override
  Future<void> deleteHolidayModel(HolidayModel holiday) async {}

  @override
  Future<List<GradeScaleModel>> fetchGradeScale() async => [];

  @override
  Future<void> updateGradeScale(GradeScaleModel model) async {}

  @override
  Future<List<AuditLogModel>> fetchAuditLogs({
    int limit = 20,
    int offset = 0,
    String? tableName,
    DateTime? fromDate,
    DateTime? toDate,
  }) async => [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAuthNotifier extends Notifier<AuthState> implements AuthNotifier {
  @override
  AuthState build() {
    return AuthState.authenticated(
      UserProfile(
        id: 'admin_1',
        fullName: 'الشيخ عبد الحي داحيا',
        username: 'admin',
        role: UserRole.admin,
        isActive: true,
        mustChangePassword: false,
        createdAt: DateTime.now(),
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          SystemChannels.platform,
          (message) async => null,
        );
  });

  testWidgets(
    'End-to-End Admin Management Workflow: Dashboard -> Approve Student -> Create Class -> Add Teacher -> Assign Classes -> Update Settings',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final dashboardRepo = _FakeDashboardRepository();
      final studentsRepo = _FakeStudentsRepository();
      final classesRepo = _FakeClassesRepository();
      final teachersRepo = _FakeTeachersRepository();
      final settingsRepo = _FakeSettingsRepository();

      // Initial seed data
      const class1 = ClassModel(
        id: 'class_1',
        name: 'حلقة الفرقان',
        levelOrder: 1,
        studentsCount: 20,
        assignedTeacherNames: ['الشيخ عمر'],
        assignedTeacherIds: ['teacher_1'],
      );
      const class2 = ClassModel(
        id: 'class_2',
        name: 'حلقة النور',
        levelOrder: 2,
        studentsCount: 15,
      );
      const class3 = ClassModel(
        id: 'class_3',
        name: 'حلقة الإحسان',
        levelOrder: 3,
        studentsCount: 10,
      );
      classesRepo.classes = [class1, class2, class3];

      final pendingStudent = StudentModel(
        id: 'pending_student_1',
        studentNo: 201,
        fullName: 'إبراهيم بن خليل الجزائري',
        status: StudentStatus.pendingApproval,
        classId: 'class_1',
        className: 'حلقة الفرقان',
        createdAt: DateTime.now(),
      );
      studentsRepo.pendingStudents = [pendingStudent];

      const initialTeacher = TeacherModel(
        id: 'teacher_1',
        fullName: 'الشيخ عمر بن مسعود',
        username: 'omar',
        phone: '0555001122',
        assignedClasses: [
          TeacherAssignedClass(classId: 'class_1', className: 'حلقة الفرقان'),
        ],
      );
      teachersRepo.teachers = [initialTeacher];

      Widget createSubject(Widget child) {
        return ProviderScope(
          overrides: [
            dashboardRepositoryProvider.overrideWithValue(dashboardRepo),
            studentsRepositoryProvider.overrideWithValue(studentsRepo),
            classesRepositoryProvider.overrideWithValue(classesRepo),
            teachersRepositoryProvider.overrideWithValue(teachersRepo),
            settingsRepositoryProvider.overrideWithValue(settingsRepo),
            authNotifierProvider.overrideWith(() => _FakeAuthNotifier()),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            locale: const Locale('ar'),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [Locale('ar')],
            home: child,
          ),
        );
      }

      // =========================================================================
      // STEP 1: Admin Dashboard & KPIs Overview
      // =========================================================================
      await tester.pumpWidget(createSubject(const AdminDashboardScreen()));
      await tester.pumpAndSettle();

      expect(find.text('لوحة متابعة المدير'), findsOneWidget);
      expect(find.text('50'), findsOneWidget); // total active students
      expect(find.text('90.0%'), findsOneWidget); // attendance rate
      expect(find.text('35'), findsOneWidget); // recitations today
      expect(find.text('غياب متتابع'), findsOneWidget);

      // =========================================================================
      // STEP 2: Approve Pending Student Registration
      // =========================================================================
      await tester.pumpWidget(
        createSubject(
          Scaffold(
            body: Builder(
              builder: (ctx) => Center(
                child: ElevatedButton(
                  onPressed: () => showModalBottomSheet(
                    context: ctx,
                    isScrollControlled: true,
                    builder: (_) => const PendingApprovalsSheet(),
                  ),
                  child: const Text('عرض طلبات التسجيل المعلقة'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('عرض طلبات التسجيل المعلقة'));
      await tester.pumpAndSettle();

      expect(find.text('إبراهيم بن خليل الجزائري'), findsOneWidget);
      expect(find.text('حلقة الفرقان'), findsOneWidget);

      // Tap "قبول واعتماد"
      final approveBtn = find.text('قبول واعتماد');
      expect(approveBtn, findsOneWidget);
      await tester.tap(approveBtn);
      await tester.pumpAndSettle();

      expect(studentsRepo.lastApprovedStudentId, 'pending_student_1');
      expect(studentsRepo.lastAction, 'approve');

      // Dismiss the bottom sheet
      Navigator.of(tester.element(find.byType(PendingApprovalsSheet))).pop();
      await tester.pumpAndSettle();

      // Clear any queued SnackBars
      ScaffoldMessenger.of(tester.element(find.byType(Scaffold)))
          .clearSnackBars();
      await tester.pumpAndSettle();

      // =========================================================================
      // STEP 3: Create New Quran Class
      // =========================================================================
      await tester.pumpWidget(createSubject(const ClassesListScreen()));
      await tester.pumpAndSettle();

      expect(find.text('إدارة الطبقات'), findsOneWidget);
      expect(find.text('حلقة الفرقان'), findsOneWidget);
      expect(find.text('حلقة النور'), findsOneWidget);

      // Tap Floating Action Button to add class
      final addClassFab = find.byType(FloatingActionButton);
      expect(addClassFab, findsOneWidget);
      await tester.tap(addClassFab);
      await tester.pumpAndSettle();

      expect(find.text('إضافة طبقة'), findsWidgets);

      // Fill form
      final classTextFields = find.byType(TextFormField);
      await tester.enterText(classTextFields.at(0), 'حلقة الفردوس');
      await tester.enterText(classTextFields.at(1), '4');
      await tester.enterText(classTextFields.at(2), 'حلقة المتميزين في الحفظ');
      await tester.pumpAndSettle();

      // Tap save class button
      await tester.tap(find.text('تأكيد'));
      await tester.pumpAndSettle();

      expect(classesRepo.lastCreated, isNotNull);
      expect(classesRepo.lastCreated?.name, 'حلقة الفردوس');
      expect(classesRepo.lastCreated?.levelOrder, 4);

      // =========================================================================
      // STEP 4: Add New Teacher Account
      // =========================================================================
      await tester.pumpWidget(createSubject(const TeachersListScreen()));
      await tester.pumpAndSettle();

      expect(find.text('إدارة المعلمين'), findsWidgets);
      expect(find.text('الشيخ عمر بن مسعود'), findsOneWidget);

      // Tap Floating Action Button to add teacher
      final addTeacherFab = find.byType(FloatingActionButton);
      expect(addTeacherFab, findsOneWidget);
      await tester.tap(addTeacherFab);
      await tester.pumpAndSettle();

      expect(find.text('إضافة معلم'), findsWidgets);

      final teacherFields = find.byType(TextFormField);
      await tester.enterText(teacherFields.at(0), 'الشيخ البشير الإبراهيمي');
      await tester.enterText(teacherFields.at(1), 'ibrahimi');
      await tester.enterText(teacherFields.at(2), '0555998877');
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ElevatedButton, 'تأكيد'));
      await tester.pumpAndSettle();

      expect(find.text('بيانات حساب المعلم الجديد'), findsOneWidget);
      await tester.tap(find.text('إغلاق'));
      await tester.pumpAndSettle();

      expect(
        teachersRepo.teachers.any((t) => t.username == 'ibrahimi'),
        isTrue,
      );

      ScaffoldMessenger.of(tester.element(find.byType(Scaffold)))
          .clearSnackBars();
      await tester.pumpAndSettle();

      final createdTeacher = teachersRepo.teachers.firstWhere(
        (t) => t.username == 'ibrahimi',
      );

      // =========================================================================
      // STEP 5: Assign Teacher to Classes (Enforcing Max 2 Classes Rule)
      // =========================================================================
      await tester.pumpWidget(
        createSubject(
          Scaffold(
            body: Builder(
              builder: (ctx) => Center(
                child: ElevatedButton(
                  onPressed: () =>
                      AssignClassesDialog.show(ctx, createdTeacher),
                  child: const Text('فتح إسناد الحلقات'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('فتح إسناد الحلقات'));
      await tester.pumpAndSettle();

      expect(find.text('الحلقات المسندة'), findsOneWidget);
      expect(find.text('حلقة الفرقان'), findsOneWidget);
      expect(find.text('حلقة النور'), findsOneWidget);
      expect(find.text('حلقة الإحسان'), findsOneWidget);

      // Select first class
      await tester.tap(find.text('حلقة الفرقان'));
      await tester.pumpAndSettle();

      // Select second class
      await tester.tap(find.text('حلقة النور'));
      await tester.pumpAndSettle();

      // Try selecting third class -> blocked by max 2 classes rule
      await tester.tap(find.text('حلقة الإحسان'));
      await tester.pumpAndSettle();

      expect(
        find.text('لا يمكن للمعلم أن يتولى أكثر من طبقتين في نفس الوقت'),
        findsOneWidget,
      );

      // Tap save assignments button
      final saveAssignBtn = find.widgetWithText(ElevatedButton, 'حفظ');
      await tester.tap(saveAssignBtn);
      await tester.pumpAndSettle();

      expect(teachersRepo.assignClassesCalled, isTrue);
      expect(teachersRepo.lastAssignedClassIds?.length, 2);

      // =========================================================================
      // STEP 6: Configure School Settings
      // =========================================================================
      await tester.pumpWidget(createSubject(const SchoolSettingsScreen()));
      await tester.pumpAndSettle();

      expect(find.text('إعدادات المدرسة'), findsOneWidget);
      expect(find.text('مدرسة الإتقان القرآنية'), findsOneWidget);

      // Update school name field
      final nameField = find.byType(TextFormField).first;
      await tester.enterText(nameField, 'مدرسة الإتقان القرآنية الكبرى');
      await tester.pumpAndSettle();

      // Tap Save Settings
      final saveSettingsBtn = find.text('حفظ الإعدادات');
      await tester.ensureVisible(saveSettingsBtn);
      await tester.pumpAndSettle();
      await tester.tap(saveSettingsBtn);
      await tester.pumpAndSettle();

      expect(settingsRepo.lastUpdatedSettings, isNotNull);
      expect(
        settingsRepo.lastUpdatedSettings?.schoolName,
        'مدرسة الإتقان القرآنية الكبرى',
      );
    },
  );
}
