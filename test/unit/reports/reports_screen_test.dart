import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/core/design_system/app_theme.dart';
import 'package:itqan/features/auth/domain/models/auth_state.dart';
import 'package:itqan/features/auth/domain/models/user_profile.dart';
import 'package:itqan/features/auth/domain/models/user_role.dart';
import 'package:itqan/features/auth/presentation/providers/auth_provider.dart';
import 'package:itqan/features/classes/domain/models/class_model.dart';
import 'package:itqan/features/classes/presentation/providers/classes_provider.dart';
import 'package:itqan/features/reports/data/reports_repository.dart';
import 'package:itqan/features/reports/domain/models/attendance_matrix_model.dart';
import 'package:itqan/features/reports/domain/models/period_summary_model.dart';
import 'package:itqan/features/reports/domain/models/teacher_activity_model.dart';
import 'package:itqan/features/reports/presentation/screens/reports_screen.dart';
import 'package:itqan/features/reports/presentation/widgets/attendance_matrix_table.dart';
import 'package:itqan/l10n/app_localizations.dart';

class _FakeReportsRepository implements ReportsRepository {
  @override
  Future<int> fetchSchoolWeekStart() async => 0;

  @override
  Future<List<int>> fetchSchoolDays() async => [0, 1, 2, 3, 4];

  @override
  Future<PeriodSummaryModel> fetchPeriodSummary({
    required DateTime fromDate,
    required DateTime toDate,
    String? classId,
    String? studentId,
  }) async {
    return PeriodSummaryModel(
      fromDate: fromDate,
      toDate: toDate,
      classId: classId,
      studentId: studentId,
      attendance: const PeriodAttendanceSummary(
        totalSessions: 10,
        recordedSessions: 10,
        presentCount: 9,
        absentCount: 1,
        attendanceRate: 90.0,
      ),
      recitations: const PeriodRecitationSummary(
        totalCount: 5,
        newCount: 3,
        nearReviewCount: 1,
        farReviewCount: 1,
        newAyahsCount: 30,
        avgGradeScore: 85.0,
        totalMistakes: 2,
        totalHesitations: 1,
      ),
      students: [],
    );
  }

  @override
  Future<AttendanceMatrixModel> fetchAttendanceMatrix({
    String? classId,
    required DateTime fromDate,
    required DateTime toDate,
  }) async {
    return AttendanceMatrixModel(
      classId: classId ?? '',
      className: classId != null ? 'حلقة تجريبية' : 'جميع الحلقات',
      fromDate: fromDate,
      toDate: toDate,
      dates: [fromDate],
      students: [],
    );
  }

  @override
  Future<List<TeacherActivityModel>> fetchTeachersActivity({
    required DateTime fromDate,
    required DateTime toDate,
  }) async => [];
}

class _FakeAuthNotifier extends Notifier<AuthState> implements AuthNotifier {
  final UserRole role;
  _FakeAuthNotifier(this.role);

  @override
  AuthState build() {
    return AuthState.authenticated(
      UserProfile(
        id: 'user_123',
        fullName: role == UserRole.admin ? 'المدير' : 'المعلم',
        username: role == UserRole.admin ? 'admin' : 'teacher',
        role: role,
        isActive: true,
        mustChangePassword: false,
        createdAt: DateTime.now(),
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeTeacherClassesNotifier extends AsyncNotifier<List<ClassModel>>
    implements TeacherAssignedClassesNotifier {
  final List<ClassModel> classes;
  _FakeTeacherClassesNotifier(this.classes);

  @override
  Future<List<ClassModel>> build() async => classes;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _buildReportsScreenApp({
  required UserRole role,
  required List<ClassModel> classes,
}) {
  return ProviderScope(
    overrides: [
      reportsRepositoryProvider.overrideWithValue(_FakeReportsRepository()),
      authNotifierProvider.overrideWith(() => _FakeAuthNotifier(role)),
      teacherAssignedClassesProvider.overrideWith(
        () => _FakeTeacherClassesNotifier(classes),
      ),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('ar')],
      locale: const Locale('ar'),
      home: const ReportsScreen(),
    ),
  );
}

void main() {
  final class1 = ClassModel(
    id: 'c1',
    name: 'حلقة النور',
    levelOrder: 1,
    createdAt: DateTime.now(),
    assignedTeacherIds: ['user_123'],
  );

  final class2 = ClassModel(
    id: 'c2',
    name: 'حلقة الفرقان',
    levelOrder: 2,
    createdAt: DateTime.now(),
    assignedTeacherIds: ['user_123'],
  );

  group('ReportsScreen Role & Assigned Classes Scoping Tests', () {
    testWidgets(
      'Teacher with 1 class has it auto-selected, dropdown locked, and no teacher activity button',
      (tester) async {
        await tester.pumpWidget(
          _buildReportsScreenApp(role: UserRole.teacher, classes: [class1]),
        );
        await tester.pumpAndSettle();

        // 1. Teacher activity button must NOT be present
        expect(find.byIcon(Icons.manage_accounts_rounded), findsNothing);

        // 2. Class name is displayed
        expect(find.text('حلقة النور'), findsWidgets);

        // 3. "All Classes" must NOT be in the dropdown
        expect(find.text('جميع الحلقات'), findsNothing);

        // 4. Dropdown is disabled / locked when teacher has only 1 class
        final dropdown = tester.widget<DropdownButtonFormField<String?>>(
          find.byType(DropdownButtonFormField<String?>),
        );
        expect(dropdown.onChanged, isNull);
        expect(dropdown.initialValue, equals('c1'));
      },
    );

    testWidgets(
      'Teacher with 2 classes sees "جميع حلقاتي" and only their 2 assigned classes',
      (tester) async {
        await tester.pumpWidget(
          _buildReportsScreenApp(
            role: UserRole.teacher,
            classes: [class1, class2],
          ),
        );
        await tester.pumpAndSettle();

        // 1. Teacher activity button must NOT be present
        expect(find.byIcon(Icons.manage_accounts_rounded), findsNothing);

        // 2. Dropdown is enabled
        final dropdown = tester.widget<DropdownButtonFormField<String?>>(
          find.byType(DropdownButtonFormField<String?>),
        );
        expect(dropdown.onChanged, isNotNull);

        // 3. Auto-selected to first class on initial visit
        expect(dropdown.initialValue, equals('c1'));
      },
    );

    testWidgets('Teacher with 0 assigned classes sees empty state banner', (
      tester,
    ) async {
      await tester.pumpWidget(
        _buildReportsScreenApp(role: UserRole.teacher, classes: []),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('لا توجد حلقات مسندة إليك حالياً لعرض تقاريرها'),
        findsOneWidget,
      );
      expect(find.byType(DropdownButtonFormField<String?>), findsNothing);
    });

    testWidgets(
      'Admin sees teacher activity button, "جميع الحلقات", and all classes',
      (tester) async {
        await tester.pumpWidget(
          _buildReportsScreenApp(
            role: UserRole.admin,
            classes: [class1, class2],
          ),
        );
        await tester.pumpAndSettle();

        // 1. Teacher activity button IS present for Admin
        expect(find.byIcon(Icons.manage_accounts_rounded), findsOneWidget);

        // 2. Dropdown is enabled with "All Classes" as default
        final dropdown = tester.widget<DropdownButtonFormField<String?>>(
          find.byType(DropdownButtonFormField<String?>),
        );
        expect(dropdown.onChanged, isNotNull);
        expect(dropdown.initialValue, isNull);
      },
    );

    testWidgets(
      'Admin can view attendance matrix for all classes without select class warning',
      (tester) async {
        await tester.pumpWidget(
          _buildReportsScreenApp(
            role: UserRole.admin,
            classes: [class1, class2],
          ),
        );
        await tester.pumpAndSettle();

        // Switch to attendance matrix tab
        await tester.tap(find.byIcon(Icons.grid_on_rounded));
        await tester.pumpAndSettle();

        // Warning to select class must NOT appear
        expect(
          find.text('يرجى اختيار حلقة من القائمة أعلاه لعرض جدول الحضور'),
          findsNothing,
        );

        // Matrix table appears
        expect(find.byType(AttendanceMatrixTable), findsOneWidget);
      },
    );
  });
}
