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
import 'package:itqan/features/dashboard/data/dashboard_repository.dart';
import 'package:itqan/features/dashboard/domain/models/dashboard_metrics_model.dart';
import 'package:itqan/features/dashboard/domain/models/student_alert_model.dart';
import 'package:itqan/features/dashboard/presentation/screens/admin_dashboard_screen.dart';
import 'package:itqan/features/dashboard/presentation/widgets/pending_approvals_sheet.dart';
import 'package:itqan/features/students/data/students_repository.dart';
import 'package:itqan/features/students/domain/models/student_model.dart';
import 'package:itqan/features/students/domain/models/student_status.dart';
import 'package:itqan/l10n/app_localizations.dart';

class _FakeDashboardRepository implements DashboardRepository {
  DashboardMetricsModel metrics = DashboardMetricsModel(
    date: DateTime.now(),
    weekStart: DateTime.now().subtract(const Duration(days: 3)),
    weekEnd: DateTime.now().add(const Duration(days: 3)),
    totalActiveStudents: 45,
    presentToday: 40,
    absentToday: 3,
    lateToday: 2,
    excusedToday: 0,
    attendanceRate: 92.0,
    recitedToday: 28,
    totalRecitationsToday: 28,
    weekAvgGrade: 88.0,
    classes: [],
    classesWithoutAttendance: [],
  );

  List<StudentAlertModel> alerts = const [
    StudentAlertModel(
      studentId: 'student_alert_1',
      studentNo: 1,
      studentName: 'محمد أمين',
      classId: 'class_1',
      className: 'حلقة الفرقان',
      alertType: 'consecutive_absence',
      title: 'غياب متتابع',
      message: 'غائب منذ 3 أيام متتالية',
      severity: 'danger',
    ),
    StudentAlertModel(
      studentId: 'student_alert_2',
      studentNo: 2,
      studentName: 'سعيد بن أحمد',
      classId: 'class_2',
      className: 'حلقة النور',
      alertType: 'promotion_ready',
      title: 'ترقية مقترحة',
      message: 'أتم حفظ الجزء المستهدف',
      severity: 'info',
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
  late _FakeDashboardRepository fakeDashboardRepo;
  late _FakeStudentsRepository fakeStudentsRepo;

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          SystemChannels.platform,
          (message) async => null,
        );
  });

  setUp(() {
    fakeDashboardRepo = _FakeDashboardRepository();
    fakeStudentsRepo = _FakeStudentsRepository();
  });

  Widget createWidget() {
    return ProviderScope(
      overrides: [
        dashboardRepositoryProvider.overrideWithValue(fakeDashboardRepo),
        studentsRepositoryProvider.overrideWithValue(fakeStudentsRepo),
        authNotifierProvider.overrideWith(() => _FakeAuthNotifier()),
      ],
      child: MaterialApp(
        locale: const Locale('ar'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('ar')],
        theme: AppTheme.lightTheme,
        home: const AdminDashboardScreen(),
      ),
    );
  }

  group('AdminDashboardScreen Widget Tests', () {
    testWidgets('renders admin profile banner and role badge', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(createWidget());
      await tester.pumpAndSettle();

      expect(find.text('لوحة متابعة المدير'), findsOneWidget);
      expect(find.textContaining('الشيخ عبد الحي داحيا'), findsOneWidget);
      expect(find.text('المدير'), findsWidgets);
    });

    testWidgets('renders 4 KPI metrics with accurate values', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(createWidget());
      await tester.pumpAndSettle();

      expect(find.text('الطلبة النشطون'), findsOneWidget);
      expect(find.text('45'), findsOneWidget);

      expect(find.text('نسبة حضور اليوم'), findsOneWidget);
      expect(find.text('92.0%'), findsOneWidget);

      expect(find.text('سمّعوا اليوم'), findsOneWidget);
      expect(find.text('28'), findsOneWidget);

      expect(find.text('متوسط جودة الأسبوع'), findsOneWidget);
      expect(find.text('88.0'), findsOneWidget);
    });

    testWidgets('renders student alert items for absence and promotion', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(800, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(createWidget());
      await tester.pumpAndSettle();

      expect(find.textContaining('محمد أمين'), findsOneWidget);
      expect(find.textContaining('سعيد بن أحمد'), findsOneWidget);
    });

    testWidgets(
      'shows pending student registrations banner and approves a student in sheet',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(800, 1400));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final pendingStudent = StudentModel(
          id: 'student_pend_1',
          fullName: 'إسماعيل الجزائري',
          classId: 'class_1',
          className: 'حلقة الفرقان',
          status: StudentStatus.pendingApproval,
          guardianName: 'عمر الجزائري',
          guardianPhone: '0661123456',
          enrolledOn: DateTime.now(),
        );
        fakeStudentsRepo.pendingStudents = [pendingStudent];

        await tester.pumpWidget(createWidget());
        await tester.pumpAndSettle();

        // Banner for pending approvals
        expect(find.textContaining('طلبات تسجيل معلقة'), findsOneWidget);

        // Tap banner to open PendingApprovalsSheet
        await tester.tap(find.textContaining('طلبات تسجيل معلقة'));
        await tester.pumpAndSettle();

        expect(find.byType(PendingApprovalsSheet), findsOneWidget);
        expect(find.text('إسماعيل الجزائري'), findsOneWidget);
        expect(find.text('قبول واعتماد'), findsOneWidget);

        // Tap "قبول واعتماد"
        await tester.tap(find.text('قبول واعتماد'));
        await tester.pumpAndSettle();

        expect(fakeStudentsRepo.lastApprovedStudentId, 'student_pend_1');
        expect(fakeStudentsRepo.lastAction, 'approve');
      },
    );
  });
}
