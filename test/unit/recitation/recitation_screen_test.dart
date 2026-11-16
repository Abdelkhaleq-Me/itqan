import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/core/design_system/app_theme.dart';
import 'package:itqan/core/design_system/tokens.dart';
import 'package:itqan/data/quran/quran_repository.dart';
import 'package:itqan/features/auth/domain/models/auth_state.dart';
import 'package:itqan/features/auth/domain/models/user_profile.dart';
import 'package:itqan/features/auth/domain/models/user_role.dart';
import 'package:itqan/features/auth/presentation/providers/auth_provider.dart';
import 'package:itqan/features/recitation/data/recitations_repository.dart';
import 'package:itqan/features/recitation/domain/models/grade_scale.dart';
import 'package:itqan/features/recitation/domain/models/recitation_kind.dart';
import 'package:itqan/features/recitation/domain/models/recitation_model.dart';
import 'package:itqan/features/recitation/presentation/screens/recitation_form_screen.dart';
import 'package:itqan/l10n/app_localizations.dart';

class _FakeRecitationsRepository implements RecitationsRepository {
  List<RecitationModel> items = [];
  RecitationModel? lastCreated;
  RecitationModel? lastUpdated;
  int? studentLastNewAyahId;
  int editWindowDays = 3;

  @override
  Future<List<RecitationModel>> fetchRecitations({
    String? studentId,
    String? classId,
    DateTime? date,
    int? session,
    int? limit,
  }) async => items;

  @override
  Future<RecitationModel?> fetchRecitationById(String id) async {
    try {
      return items.firstWhere((r) => r.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<RecitationModel?> fetchStudentLastRecitation(
    String studentId, {
    RecitationKind? kind,
  }) async => null;

  @override
  Future<int?> fetchStudentLastNewAyahId(String studentId) async =>
      studentLastNewAyahId;

  @override
  Future<int> fetchEditWindowDays() async => editWindowDays;

  @override
  Future<RecitationModel> createRecitation(RecitationModel recitation) async {
    lastCreated = recitation;
    items.add(recitation);
    return recitation;
  }

  @override
  Future<RecitationModel> updateRecitation(RecitationModel recitation) async {
    lastUpdated = recitation;
    final idx = items.indexWhere((r) => r.id == recitation.id);
    if (idx != -1) {
      items[idx] = recitation;
    }
    return recitation;
  }

  @override
  Future<void> deleteRecitation(String id) async {
    items.removeWhere((r) => r.id == id);
  }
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

void main() {
  late QuranRepository quranRepo;
  late _FakeRecitationsRepository fakeRecitationsRepo;

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          SystemChannels.platform,
          (message) async => null,
        );

    quranRepo = QuranRepository();
    final surahsJson = File('assets/quran/surahs_warsh.json')
        .readAsStringSync();
    final ayahsJson = File('assets/quran/ayahs_warsh.json').readAsStringSync();
    quranRepo.initFromJsonStrings(surahsJson: surahsJson, ayahsJson: ayahsJson);
  });

  setUp(() {
    fakeRecitationsRepo = _FakeRecitationsRepository();
  });

  Widget createWidget({
    UserRole role = UserRole.teacher,
    String? existingRecitationId,
    String studentId = 'student_1',
    String classId = 'class_1',
    String studentName = 'عبد الرحمن الجزائري',
    bool isDark = false,
  }) {
    return ProviderScope(
      overrides: [
        recitationsRepositoryProvider.overrideWithValue(fakeRecitationsRepo),
        quranInitProvider.overrideWith((ref) async => quranRepo),
        authNotifierProvider.overrideWith(() => _FakeAuthNotifier(role)),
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
        theme: isDark ? AppTheme.darkTheme : AppTheme.lightTheme,
        home: RecitationFormScreen(
          studentId: studentId,
          classId: classId,
          studentName: studentName,
          existingRecitationId: existingRecitationId,
        ),
      ),
    );
  }

  group('RecitationFormScreen Widget Tests', () {
    testWidgets(
      'renders student name, recitation kinds and grade scale buttons',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(800, 1400));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(createWidget());
        await tester.pumpAndSettle();

        expect(find.text('تسجيل التسميع'), findsOneWidget);
        expect(find.text('عبد الرحمن الجزائري'), findsOneWidget);
        expect(find.text('حفظ جديد'), findsOneWidget);
        expect(find.text('مراجعة قريبة'), findsOneWidget);
        expect(find.text('مراجعة بعيدة'), findsOneWidget);
        expect(find.text('ممتاز'), findsOneWidget);
        expect(find.text('جيد جداً'), findsOneWidget);
        expect(find.text('جيد'), findsOneWidget);
        expect(find.text('مقبول'), findsOneWidget);
        expect(find.text('ضعيف'), findsOneWidget);
        expect(find.text('حفظ التسميع'), findsOneWidget);
      },
    );

    testWidgets('auto-suggests starting ayah from student last new ayah', (
      tester,
    ) async {
      fakeRecitationsRepo.studentLastNewAyahId = 25; // Surah 2, ayah 18

      await tester.pumpWidget(createWidget());
      await tester.pumpAndSettle();

      // Range picker should start at ayah 26 (next ayah)
      expect(find.textContaining('البَقَرَة'), findsWidgets);
    });

    testWidgets('increments and decrements mistakes and hesitations counters', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(800, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(createWidget());
      await tester.pumpAndSettle();

      expect(
        find.text('0'),
        findsNWidgets(2),
      ); // mistakes and hesitations start at 0

      // In _buildCounterCard, IconButton.filledTonal are used for counters
      // Increment mistakes
      final incMistakes = find.descendant(
        of: find
            .ancestor(of: find.text('الأخطاء'), matching: find.byType(Column))
            .first,
        matching: find.byIcon(Icons.add_rounded),
      );
      await tester.tap(incMistakes);
      await tester.pumpAndSettle();
      expect(find.text('1'), findsOneWidget);

      // Increment hesitations
      final incHesitations = find.descendant(
        of: find
            .ancestor(of: find.text('التردد'), matching: find.byType(Column))
            .first,
        matching: find.byIcon(Icons.add_rounded),
      );
      await tester.tap(incHesitations);
      await tester.pumpAndSettle();
      expect(find.text('1'), findsNWidgets(2));

      // Decrement mistakes
      final decMistakes = find.descendant(
        of: find
            .ancestor(of: find.text('الأخطاء'), matching: find.byType(Column))
            .first,
        matching: find.byIcon(Icons.remove_rounded),
      );
      await tester.tap(decMistakes);
      await tester.pumpAndSettle();
      expect(find.text('0'), findsOneWidget);
    });

    testWidgets('selects grade scale and saves new recitation successfully', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(800, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(createWidget());
      await tester.pumpAndSettle();

      // Select "جيد جداً" (85)
      final goodVeryGoodBtn = find.text('جيد جداً');
      await tester.tap(goodVeryGoodBtn);
      await tester.pumpAndSettle();

      // Enter a note
      final noteField = find.byType(TextField);
      await tester.enterText(noteField, 'حفظ متقن ومخارج ممتازة');
      await tester.pumpAndSettle();

      // Tap Save
      final saveBtn = find.widgetWithText(FilledButton, 'حفظ التسميع');
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(fakeRecitationsRepo.lastCreated, isNotNull);
      expect(fakeRecitationsRepo.lastCreated!.studentId, 'student_1');
      expect(fakeRecitationsRepo.lastCreated!.grade, GradeScale.veryGood);
      expect(fakeRecitationsRepo.lastCreated!.note, 'حفظ متقن ومخارج ممتازة');
    });

    testWidgets(
      'teacher cannot edit existing recitation older than edit window',
      (tester) async {
        final oldDate = DateTime.now().subtract(const Duration(days: 6));
        final oldRecitation = RecitationModel(
          id: 'rec_old',
          studentId: 'student_1',
          classId: 'class_1',
          sessionDate: oldDate,
          fromAyahId: 1,
          toAyahId: 7,
        );
        fakeRecitationsRepo.items = [oldRecitation];

        await tester.pumpWidget(createWidget(existingRecitationId: 'rec_old'));
        await tester.pumpAndSettle();

        expect(find.textContaining('انتهت مهلة تعديل التسميع'), findsOneWidget);
        expect(find.text('حفظ التسميع'), findsNothing);
      },
    );

    testWidgets('admin can edit existing recitation older than edit window', (
      tester,
    ) async {
      final oldDate = DateTime.now().subtract(const Duration(days: 10));
      final oldRecitation = RecitationModel(
        id: 'rec_old_admin',
        studentId: 'student_1',
        classId: 'class_1',
        sessionDate: oldDate,
        fromAyahId: 1,
        toAyahId: 7,
      );
      fakeRecitationsRepo.items = [oldRecitation];

      await tester.pumpWidget(
        createWidget(
          role: UserRole.admin,
          existingRecitationId: 'rec_old_admin',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('انتهت مهلة تعديل'), findsNothing);
      expect(find.text('حفظ التسميع'), findsOneWidget);
    });

    testWidgets(
      'renders without overflow on narrow screens (280x650) like foldables/split view',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(280, 650));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(createWidget());
        await tester.pumpAndSettle();

        expect(find.text('تسجيل التسميع'), findsOneWidget);
        expect(find.text('بالأثمان'), findsOneWidget);
        expect(find.text('بالسورة والآيات'), findsOneWidget);
        expect(find.text('الأخطاء'), findsOneWidget);
        expect(find.text('التردد'), findsOneWidget);
        expect(find.text('حفظ التسميع'), findsOneWidget);
      },
    );

    testWidgets(
      'renders without overflow in landscape orientation (800x360) including bottom sheet',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(800, 360));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(createWidget());
        await tester.pumpAndSettle();

        expect(find.text('تسجيل التسميع'), findsOneWidget);

        // Open ayah picker modal bottom sheet in landscape
        final startAyahCard = find.text('مِن');
        expect(startAyahCard, findsOneWidget);
        await tester.ensureVisible(startAyahCard);
        await tester.pumpAndSettle();
        await tester.tap(startAyahCard);
        await tester.pumpAndSettle();

        // Verify bottom sheet content renders without overflow
        expect(find.text('اختيار بداية النطاق'), findsOneWidget);
        expect(find.text('تأكيد الاختيار'), findsOneWidget);

        // Close bottom sheet
        await tester.tap(find.text('تأكيد الاختيار'));
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'renders correctly in dark mode without overflow and with dark theme surfaces',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(800, 1400));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(createWidget(isDark: true));
        await tester.pumpAndSettle();

        expect(find.text('تسجيل التسميع'), findsOneWidget);
        expect(find.text('عبد الرحمن الجزائري'), findsOneWidget);
        expect(find.text('نوع التسميع'), findsOneWidget);
        expect(find.text('درجة التقييم'), findsOneWidget);
        expect(find.text('الأخطاء'), findsOneWidget);
        expect(find.text('التردد'), findsOneWidget);
        expect(find.text('حفظ التسميع'), findsOneWidget);

        // Verify the main card has dark background
        final cardFinder = find.byType(Card);
        expect(cardFinder, findsOneWidget);
        final card = tester.widget<Card>(cardFinder);
        expect(card.color, AppColors.surfaceCardDark);

        // Verify selecting grade scale in dark mode
        final goodGradeFinder = find.text('جيد');
        expect(goodGradeFinder, findsOneWidget);
        await tester.tap(goodGradeFinder);
        await tester.pumpAndSettle();

        // Save recitation in dark mode
        await tester.tap(find.text('حفظ التسميع'));
        await tester.pumpAndSettle();

        expect(fakeRecitationsRepo.lastCreated, isNotNull);
        expect(fakeRecitationsRepo.lastCreated!.grade, GradeScale.good);
      },
    );
  });
}
