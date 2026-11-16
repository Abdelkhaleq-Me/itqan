import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/core/design_system/app_theme.dart';
import 'package:itqan/features/reports/data/reports_repository.dart';
import 'package:itqan/features/reports/domain/models/teacher_activity_model.dart';
import 'package:itqan/features/reports/presentation/screens/teacher_activity_report_screen.dart';
import 'package:itqan/l10n/app_localizations.dart';

class _FakeReportsRepository implements ReportsRepository {
  List<TeacherActivityModel> teacherActivities = [];
  List<int> schoolDays = [0, 1, 2, 3, 4];
  int weekStart = 0;

  @override
  Future<List<TeacherActivityModel>> fetchTeachersActivity({
    required DateTime fromDate,
    required DateTime toDate,
  }) async => teacherActivities;

  @override
  Future<List<int>> fetchSchoolDays() async => schoolDays;

  @override
  Future<int> fetchSchoolWeekStart() async => weekStart;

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

  Widget createSubject({required _FakeReportsRepository repo}) {
    return ProviderScope(
      overrides: [reportsRepositoryProvider.overrideWithValue(repo)],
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
        home: const TeacherActivityReportScreen(),
      ),
    );
  }

  testWidgets(
    'TeacherActivityReportScreen renders teacher activity metrics and status',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final repo = _FakeReportsRepository()
        ..teacherActivities = [
          TeacherActivityModel(
            teacherId: 't_1',
            fullName: 'الشيخ عبد الله الجزائري',
            assignedClasses: ['حلقة الفرقان', 'حلقة النور'],
            daysAttendanceRecorded: 5,
            recitationsRecorded: 28,
            lastActiveDate: DateTime(2026, 11, 12),
          ),
          TeacherActivityModel(
            teacherId: 't_2',
            fullName: 'الأستاذ أحمد مقرئ',
            assignedClasses: ['حلقة الفجر'],
            daysAttendanceRecorded: 1,
            recitationsRecorded: 4,
            lastActiveDate: DateTime(2026, 11, 8),
          ),
        ];

      await tester.pumpWidget(createSubject(repo: repo));
      await tester.pumpAndSettle();

      // Verify Title
      expect(find.text('نشاط وانضباط المعلمين'), findsOneWidget);

      // Verify Teacher 1 (Regular status)
      expect(find.text('الشيخ عبد الله الجزائري'), findsOneWidget);
      expect(find.text('الحلقات: حلقة الفرقان، حلقة النور'), findsOneWidget);
      expect(find.text('منتظم'), findsOneWidget);
      expect(find.text('عمليات التسميع: 28'), findsOneWidget);

      // Verify Teacher 2 (Delayed status)
      expect(find.text('الأستاذ أحمد مقرئ'), findsOneWidget);
      expect(find.text('الحلقات: حلقة الفجر'), findsOneWidget);
      expect(find.text('متأخر في الحضور'), findsOneWidget);
      expect(find.text('عمليات التسميع: 4'), findsOneWidget);
    },
  );

  testWidgets(
    'TeacherActivityReportScreen allows switching period to month and navigating',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final repo = _FakeReportsRepository()
        ..teacherActivities = [
          TeacherActivityModel(
            teacherId: 't_1',
            fullName: 'الشيخ عبد الله الجزائري',
            assignedClasses: ['حلقة الفرقان'],
            daysAttendanceRecorded: 20,
            recitationsRecorded: 110,
            lastActiveDate: DateTime.now(),
          ),
        ];

      await tester.pumpWidget(createSubject(repo: repo));
      await tester.pumpAndSettle();

      // Switch to Monthly tab
      await tester.tap(find.text('شهري'));
      await tester.pumpAndSettle();

      // Navigate to previous period
      final prevButton = find.byTooltip('الفترة السابقة');
      await tester.tap(prevButton);
      await tester.pumpAndSettle();

      expect(find.text('الشيخ عبد الله الجزائري'), findsOneWidget);
    },
  );

  testWidgets(
    'TeacherActivityReportScreen displays empty state when no activity',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final repo = _FakeReportsRepository()..teacherActivities = [];

      await tester.pumpWidget(createSubject(repo: repo));
      await tester.pumpAndSettle();

      expect(find.text('لا توجد بيانات نشاط'), findsOneWidget);
      expect(
        find.text(
          'لم يتم تسجيل أي حضور أو تسميع من قِبل المعلمين في الفترة المحددة',
        ),
        findsOneWidget,
      );
    },
  );
}
