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
import 'package:itqan/features/settings/data/settings_repository.dart';
import 'package:itqan/features/settings/domain/models/audit_log_model.dart';
import 'package:itqan/features/settings/domain/models/grade_scale_model.dart';
import 'package:itqan/features/settings/domain/models/holiday_model.dart';
import 'package:itqan/features/settings/domain/models/school_settings_model.dart';
import 'package:itqan/features/settings/presentation/screens/audit_log_screen.dart';
import 'package:itqan/features/settings/presentation/screens/grade_scale_screen.dart';
import 'package:itqan/features/settings/presentation/screens/holidays_screen.dart';
import 'package:itqan/features/settings/presentation/screens/school_settings_screen.dart';
import 'package:itqan/l10n/app_localizations.dart';

class _FakeSettingsRepository implements SettingsRepository {
  SchoolSettingsModel settings = const SchoolSettingsModel(
    schoolName: 'مدرسة الإتقان النموذجية',
    schoolDays: [0, 1, 2, 3, 4],
  );
  SchoolSettingsModel? lastUpdatedSettings;

  List<HolidayModel> holidays = [];
  DateTime? lastAddedHolidayDate;
  String? lastAddedHolidayLabel;
  DateTime? lastDeletedHolidayDate;

  List<GradeScaleModel> gradeScales = [
    const GradeScaleModel(
      code: 'excellent',
      labelAr: 'ممتاز',
      score: 95,
      isPassing: true,
      sortOrder: 1,
    ),
    const GradeScaleModel(
      code: 'very_good',
      labelAr: 'جيد جداً',
      score: 85,
      isPassing: true,
      sortOrder: 2,
    ),
  ];

  List<AuditLogModel> auditLogs = [];

  @override
  Future<SchoolSettingsModel> fetchSchoolSettings() async => settings;

  @override
  Future<void> updateSchoolSettings(SchoolSettingsModel settings) async {
    lastUpdatedSettings = settings;
    this.settings = settings;
  }

  HolidayModel? lastSavedHoliday;
  HolidayModel? lastDeletedHolidayModel;

  @override
  Future<List<HolidayModel>> fetchHolidays() async => holidays;

  @override
  Future<void> saveHoliday(HolidayModel holiday) async {
    lastSavedHoliday = holiday;
    lastAddedHolidayDate = holiday.startDate;
    lastAddedHolidayLabel = holiday.label;
    holidays.add(holiday);
  }

  @override
  Future<void> addHoliday(DateTime date, String label) async {
    await saveHoliday(
      HolidayModel(label: label, startDate: date, endDate: date),
    );
  }

  @override
  Future<void> deleteHolidayModel(HolidayModel holiday) async {
    lastDeletedHolidayModel = holiday;
    lastDeletedHolidayDate = holiday.startDate;
    holidays.removeWhere(
      (h) =>
          (holiday.id.isNotEmpty && h.id == holiday.id) ||
          (h.startDate.year == holiday.startDate.year &&
              h.startDate.month == holiday.startDate.month &&
              h.startDate.day == holiday.startDate.day),
    );
  }

  @override
  Future<void> deleteHoliday(DateTime date) async {
    await deleteHolidayModel(
      HolidayModel(label: '', startDate: date, endDate: date),
    );
  }

  @override
  Future<List<GradeScaleModel>> fetchGradeScale() async => gradeScales;

  @override
  Future<void> updateGradeScale(GradeScaleModel model) async {
    final idx = gradeScales.indexWhere((g) => g.code == model.code);
    if (idx != -1) {
      gradeScales[idx] = model;
    }
  }

  @override
  Future<List<AuditLogModel>> fetchAuditLogs({
    int limit = 20,
    int offset = 0,
    String? tableName,
    DateTime? fromDate,
    DateTime? toDate,
  }) async => auditLogs;
}

class _FakeAuthNotifier extends Notifier<AuthState> implements AuthNotifier {
  @override
  AuthState build() {
    return AuthState.authenticated(
      UserProfile(
        id: 'admin_1',
        fullName: 'المدير العام',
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

  Widget createSubject({
    required _FakeSettingsRepository repo,
    required Widget child,
    ThemeData? theme,
  }) {
    return ProviderScope(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(repo),
        authNotifierProvider.overrideWith(() => _FakeAuthNotifier()),
      ],
      child: MaterialApp(
        theme: theme ?? AppTheme.lightTheme,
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

  testWidgets(
    'SchoolSettingsScreen renders school settings and updates on save',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final repo = _FakeSettingsRepository();

      await tester.pumpWidget(
        createSubject(repo: repo, child: const SchoolSettingsScreen()),
      );
      await tester.pumpAndSettle();

      // Verify Title and School Name
      expect(find.text('إعدادات المدرسة'), findsOneWidget);
      expect(find.text('مدرسة الإتقان النموذجية'), findsOneWidget);

      // Edit school name
      final nameField = find.byType(TextFormField).first;
      await tester.enterText(nameField, 'مدرسة الإتقان القرآنية الكبرى');
      await tester.pumpAndSettle();

      // Scroll to save button and tap it
      final saveButton = find.text('حفظ الإعدادات');
      await tester.ensureVisible(saveButton);
      await tester.pumpAndSettle();
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      expect(repo.lastUpdatedSettings, isNotNull);
      expect(
        repo.lastUpdatedSettings?.schoolName,
        'مدرسة الإتقان القرآنية الكبرى',
      );
    },
  );

  testWidgets('GradeScaleScreen renders grade levels with scores', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final repo = _FakeSettingsRepository();

    await tester.pumpWidget(
      createSubject(repo: repo, child: const GradeScaleScreen()),
    );
    await tester.pumpAndSettle();

    // Verify Title and Grade Levels
    expect(find.text('سلّم التقييم'), findsOneWidget);
    expect(find.text('ممتاز'), findsOneWidget);
    expect(find.text('جيد جداً'), findsOneWidget);
    expect(find.textContaining('95'), findsOneWidget);
    expect(find.textContaining('85'), findsOneWidget);
  });

  testWidgets(
    'HolidaysScreen renders holidays list and allows adding holiday',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final repo = _FakeSettingsRepository()
        ..holidays = [
          HolidayModel(
            holidayDate: DateTime(2026, 7, 5),
            label: 'عيد الاستقلال',
          ),
        ];

      await tester.pumpWidget(
        createSubject(repo: repo, child: const HolidaysScreen()),
      );
      await tester.pumpAndSettle();

      // Verify existing holiday is displayed
      expect(find.text('العطل والإجازات'), findsOneWidget);
      expect(find.text('عيد الاستقلال'), findsOneWidget);

      // Tap FloatingActionButton to open add holiday dialog
      final addFab = find.byType(FloatingActionButton);
      await tester.tap(addFab);
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('إضافة عطلة'),
        ),
        findsOneWidget,
      );

      // Enter holiday name
      final labelField = find.byType(TextFormField);
      await tester.enterText(labelField, 'عيد الفطر المبارك');
      await tester.pumpAndSettle();

      // Confirm adding holiday
      await tester.tap(find.widgetWithText(FilledButton, 'حفظ'));
      await tester.pumpAndSettle();

      expect(repo.lastAddedHolidayLabel, 'عيد الفطر المبارك');
    },
  );

  testWidgets(
    'HolidaysScreen renders annual recurring and multi-day badges correctly',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final repo = _FakeSettingsRepository()
        ..holidays = [
          HolidayModel(
            label: 'عيد الاستقلال والشباب',
            startDate: DateTime(2026, 7, 5),
            endDate: DateTime(2026, 7, 5),
            isAnnual: true,
          ),
          HolidayModel(
            label: 'عطلة عيد الفطر المبارك',
            startDate: DateTime(2026, 3, 20),
            endDate: DateTime(2026, 3, 24),
          ),
        ];

      await tester.pumpWidget(
        createSubject(repo: repo, child: const HolidaysScreen()),
      );
      await tester.pumpAndSettle();

      // Verify badges appear
      expect(find.text('عيد الاستقلال والشباب'), findsOneWidget);
      expect(find.text('سنوية متكررة'), findsOneWidget);

      expect(find.text('عطلة عيد الفطر المبارك'), findsOneWidget);
      expect(find.text('عطلة ممتدة (5 أيام)'), findsOneWidget);
    },
  );

  testWidgets('HolidaysScreen adds annual holiday through quick preset chip', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final repo = _FakeSettingsRepository();

    await tester.pumpWidget(
      createSubject(repo: repo, child: const HolidaysScreen()),
    );
    await tester.pumpAndSettle();

    // Open add holiday dialog
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    // Tap on Independence Day preset
    final independenceChip = find.text('عيد الاستقلال (5 جويلية)');
    expect(independenceChip, findsOneWidget);
    await tester.ensureVisible(independenceChip);
    await tester.pumpAndSettle();
    await tester.tap(independenceChip);
    await tester.pumpAndSettle();

    // Verify text field populated
    expect(find.text('عيد الاستقلال والشباب'), findsOneWidget);

    // Confirm adding holiday
    await tester.tap(find.widgetWithText(FilledButton, 'حفظ'));
    await tester.pumpAndSettle();

    expect(repo.lastSavedHoliday, isNotNull);
    expect(repo.lastSavedHoliday?.label, 'عيد الاستقلال والشباب');
    expect(repo.lastSavedHoliday?.isAnnual, isTrue);
    expect(repo.lastSavedHoliday?.startDate.month, 7);
    expect(repo.lastSavedHoliday?.startDate.day, 5);
  });

  testWidgets(
    'AuditLogScreen renders audit log records with action and table',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final repo = _FakeSettingsRepository()
        ..auditLogs = [
          AuditLogModel(
            id: 1,
            actorName: 'المدير العام',
            action: 'UPDATE',
            tableName: 'attendance',
            at: DateTime.now(),
          ),
          AuditLogModel(
            id: 2,
            actorName: 'الشيخ أحمد',
            action: 'INSERT',
            tableName: 'recitations',
            at: DateTime.now(),
          ),
        ];

      await tester.pumpWidget(
        createSubject(repo: repo, child: const AuditLogScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('سجل التدقيق والعمليات'), findsOneWidget);
      expect(find.text('المدير العام'), findsOneWidget);
      expect(find.text('الشيخ أحمد'), findsOneWidget);
      expect(find.text('تعديل'), findsOneWidget);
      expect(find.text('إضافة'), findsOneWidget);
    },
  );

  testWidgets(
    'SchoolSettingsScreen renders properly in dark mode with contrasting elements',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final repo = _FakeSettingsRepository();

      await tester.pumpWidget(
        createSubject(
          repo: repo,
          theme: AppTheme.darkTheme,
          child: const SchoolSettingsScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Check section headers and titles render
      expect(find.text('الهوية الأساسية'), findsOneWidget);
      expect(find.text('أيام الدوام الأسبوعي'), findsOneWidget);
      expect(find.text('قواعد التعديل والتنبيهات'), findsOneWidget);
      expect(
        find.text('احتساب الغياب بعذر كغياب في الإحصائيات'),
        findsOneWidget,
      );

      // Verify switch is visible and togglable in dark mode
      final switchTile = find.byType(SwitchListTile);
      expect(switchTile, findsOneWidget);
      await tester.tap(switchTile);
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'GradeScaleScreen renders properly in dark mode with contrasting badges',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final repo = _FakeSettingsRepository();

      await tester.pumpWidget(
        createSubject(
          repo: repo,
          theme: AppTheme.darkTheme,
          child: const GradeScaleScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Verify Title, Grades, and Passing/Failing Badges
      expect(find.text('سلّم التقييم'), findsOneWidget);
      expect(find.text('ممتاز'), findsOneWidget);
      expect(find.text('جيد جداً'), findsOneWidget);
      expect(find.text('ناجح'), findsNWidgets(2));
      expect(find.byIcon(Icons.edit_rounded), findsNWidgets(2));
    },
  );
}
