import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/core/design_system/app_theme.dart';
import 'package:itqan/data/quran/quran_repository.dart';
import 'package:itqan/features/attendance/domain/models/attendance_model.dart';
import 'package:itqan/features/auth/domain/models/auth_state.dart';
import 'package:itqan/features/auth/domain/models/user_profile.dart';
import 'package:itqan/features/auth/domain/models/user_role.dart';
import 'package:itqan/features/auth/presentation/providers/auth_provider.dart';
import 'package:itqan/features/classes/data/classes_repository.dart';
import 'package:itqan/features/classes/domain/models/class_model.dart';
import 'package:itqan/features/recitation/domain/models/recitation_model.dart';
import 'package:itqan/features/students/data/student_profile_repository.dart';
import 'package:itqan/features/students/domain/models/student_history_model.dart';
import 'package:itqan/features/students/domain/models/student_model.dart';
import 'package:itqan/features/students/domain/models/student_note_model.dart';
import 'package:itqan/features/students/domain/models/student_progress_model.dart';
import 'package:itqan/features/students/domain/models/student_quality_model.dart';
import 'package:itqan/features/students/presentation/screens/student_profile_screen.dart';
import 'package:itqan/features/students/presentation/widgets/memorization_map_grid.dart';
import 'package:itqan/features/students/presentation/widgets/student_quality_chart.dart';
import 'package:itqan/l10n/app_localizations.dart';

class _FakeStudentProfileRepository implements StudentProfileRepository {
  StudentModel? student;
  StudentProgressModel? progress;
  StudentQualityModel? quality;
  List<StudentHistoryModel> history = [];
  List<StudentNoteModel> notes = [];
  List<AttendanceModel> attendance = [];
  List<RecitationModel> recitations = [];
  List<(int, int)> memorizedRanges = [];
  String? lastCreatedNoteBody;

  @override
  Future<StudentModel?> fetchStudentById(String studentId) async => student;

  @override
  Future<StudentProgressModel?> fetchStudentProgress(String studentId) async =>
      progress;

  @override
  Future<StudentQualityModel> fetchStudentQuality(
    String studentId, {
    int weeks = 12,
    int? days,
  }) async =>
      quality ??
      StudentQualityModel(
        studentId: studentId,
        overallAvgScore: 85.0,
        qualityTier: 'جيد جداً',
        totalRecitations: 10,
        totalMistakes: 2,
        totalHesitations: 3,
        weeks: const [],
      );

  @override
  Future<List<StudentHistoryModel>> fetchStudentClassHistory(
    String studentId,
  ) async => history;

  @override
  Future<List<StudentNoteModel>> fetchStudentNotes(String studentId) async =>
      notes;

  @override
  Future<StudentNoteModel> createStudentNote(
    String studentId,
    String body,
  ) async {
    lastCreatedNoteBody = body;
    final newNote = StudentNoteModel(
      id: 'note_${notes.length + 1}',
      studentId: studentId,
      authorId: 'admin_1',
      authorName: 'المدير العام',
      body: body,
      createdAt: DateTime.now(),
    );
    return newNote;
  }

  @override
  Future<List<AttendanceModel>> fetchStudentAttendance(
    String studentId, {
    int limit = 50,
  }) async => attendance;

  @override
  Future<List<RecitationModel>> fetchStudentRecitations(
    String studentId, {
    int limit = 50,
  }) async => recitations;

  @override
  Future<List<(int, int)>> fetchStudentMemorizedRanges(
    String studentId,
  ) async => memorizedRanges;

  @override
  Future<int> promoteStudents(
    List<String> studentIds,
    String targetClassId,
  ) async => studentIds.length;
}

class _FakeClassesRepository implements ClassesRepository {
  @override
  Future<List<ClassModel>> fetchClasses({
    bool? isActive,
    String? searchQuery,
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
  late QuranRepository quranRepo;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          SystemChannels.platform,
          (message) async => null,
        );

    final surahsJson = File('assets/quran/surahs_warsh.json')
        .readAsStringSync();
    final ayahsJson = File('assets/quran/ayahs_warsh.json').readAsStringSync();
    quranRepo = QuranRepository();
    quranRepo.initFromJsonStrings(surahsJson: surahsJson, ayahsJson: ayahsJson);
  });

  Widget createSubject({
    required _FakeStudentProfileRepository repo,
    String studentId = 's_1',
  }) {
    return ProviderScope(
      overrides: [
        studentProfileRepositoryProvider.overrideWithValue(repo),
        classesRepositoryProvider.overrideWithValue(_FakeClassesRepository()),
        quranRepositoryProvider.overrideWithValue(quranRepo),
        quranInitProvider.overrideWith((ref) async => quranRepo),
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
        home: StudentProfileScreen(studentId: studentId),
      ),
    );
  }

  testWidgets('StudentProfileScreen renders header and Overview tab metrics', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final repo = _FakeStudentProfileRepository()
      ..student = StudentModel(
        id: 's_1',
        studentNo: 201,
        fullName: 'عمر بن الخطاب الجزائري',
        classId: 'c_1',
        className: 'حلقة الفرقان',
        createdAt: DateTime.now(),
      )
      ..progress = const StudentProgressModel(
        studentId: 's_1',
        memorizedHizbs: 12,
        memorizedThumns: 96,
        memorizedAyahs: 1240,
        lastNewAyahId: 100,
      )
      ..quality = const StudentQualityModel(
        studentId: 's_1',
        overallAvgScore: 92.5,
        qualityTier: 'ممتاز',
        totalRecitations: 24,
        totalMistakes: 5,
        totalHesitations: 12,
        weeks: [],
      );

    await tester.pumpWidget(createSubject(repo: repo));
    await tester.pumpAndSettle();

    // Verify Header Banner
    expect(find.text('عمر بن الخطاب الجزائري'), findsOneWidget);
    expect(find.text('#201'), findsOneWidget);
    expect(find.text('حلقة الفرقان'), findsOneWidget);
    expect(find.text('نشط'), findsWidgets);
    expect(find.text('ترقية'), findsOneWidget);

    // Verify Overview Tab Progress Cards
    expect(find.text('إنجاز الحفظ لورش'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('الأحزاب المكتملة'), findsOneWidget);
    expect(find.text('96'), findsOneWidget);
    expect(find.text('الأثمان'), findsOneWidget);
    expect(find.text('1240'), findsOneWidget);
    expect(find.text('الآيات'), findsOneWidget);
  });

  testWidgets(
    'StudentProfileScreen switches to Memorization Map tab and Quality Chart tab',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final repo = _FakeStudentProfileRepository()
        ..student = StudentModel(
          id: 's_1',
          studentNo: 201,
          fullName: 'عمر الجزائري',
          classId: 'c_1',
          className: 'حلقة الفرقان',
          createdAt: DateTime.now(),
        )
        ..memorizedRanges = [(1, 80)]
        ..quality = StudentQualityModel(
          studentId: 's_1',
          overallAvgScore: 92.5,
          qualityTier: 'ممتاز',
          totalRecitations: 24,
          totalMistakes: 5,
          totalHesitations: 12,
          weeks: [
            WeekQualityPoint(
              weekNumber: 1,
              startDate: DateTime.now().subtract(const Duration(days: 7)),
              endDate: DateTime.now(),
              recitationsCount: 5,
              avgScore: 90.0,
              mistakesCount: 1,
              hesitationsCount: 2,
              newAyahsCount: 20,
              passedCount: 5,
            ),
          ],
        );

      await tester.pumpWidget(createSubject(repo: repo));
      await tester.pumpAndSettle();

      // Tap 'خريطة الحفظ' tab
      await tester.tap(find.text('خريطة الحفظ'));
      await tester.pumpAndSettle();

      // Verify MemorizationMapGrid is rendered
      expect(find.byType(MemorizationMapGrid), findsOneWidget);

      // Tap 'منحنى الجودة' tab
      await tester.tap(find.text('منحنى الجودة'));
      await tester.pumpAndSettle();

      // Verify StudentQualityChart is rendered
      expect(find.byType(StudentQualityChart), findsOneWidget);
    },
  );

  testWidgets(
    'StudentProfileScreen switches to Recitations tab and renders history',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final repo = _FakeStudentProfileRepository()
        ..student = StudentModel(
          id: 's_1',
          studentNo: 201,
          fullName: 'عمر الجزائري',
          classId: 'c_1',
          className: 'حلقة الفرقان',
          createdAt: DateTime.now(),
        )
        ..recitations = [
          RecitationModel(
            id: 'rec_1',
            studentId: 's_1',
            classId: 'c_1',
            recordedBy: 'teacher_1',
            sessionDate: DateTime.now(),
            fromAyahId: 1,
            toAyahId: 7,
            createdAt: DateTime.now(),
          ),
        ];

      await tester.pumpWidget(createSubject(repo: repo));
      await tester.pumpAndSettle();

      // Tap 'سجل التسميع' tab
      await tester.tap(find.text('سجل التسميع'));
      await tester.pumpAndSettle();

      expect(find.text('حفظ جديد'), findsOneWidget);
      expect(find.text('ممتاز (95)'), findsOneWidget);
    },
  );

  testWidgets('StudentProfileScreen switches to Notes tab and adds note', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final repo = _FakeStudentProfileRepository()
      ..student = StudentModel(
        id: 's_1',
        studentNo: 201,
        fullName: 'عمر الجزائري',
        classId: 'c_1',
        className: 'حلقة الفرقان',
        createdAt: DateTime.now(),
      )
      ..notes = [];

    await tester.pumpWidget(createSubject(repo: repo));
    await tester.pumpAndSettle();

    // Drag TabBar horizontally to reveal the 6th tab in RTL
    await tester.drag(find.byType(TabBar), const Offset(500, 0));
    await tester.pumpAndSettle();

    await tester.tap(find.text('الملاحظات والتاريخ'));
    await tester.pumpAndSettle();

    expect(find.text('لا توجد ملاحظات مدونة'), findsOneWidget);

    // Tap 'إضافة ملاحظة' button
    await tester.tap(find.text('إضافة ملاحظة'));
    await tester.pumpAndSettle();

    // Enter note text in dialog
    final inputField = find.byType(TextField);
    await tester.enterText(inputField, 'الطالب متفوق ومواظب على الحفظ اليومي');
    await tester.pumpAndSettle();

    // Tap save button in dialog
    await tester.tap(find.widgetWithText(FilledButton, 'حفظ'));
    await tester.pumpAndSettle();

    // Check note was created and is displayed in the list
    expect(repo.lastCreatedNoteBody, 'الطالب متفوق ومواظب على الحفظ اليومي');
    expect(find.text('الطالب متفوق ومواظب على الحفظ اليومي'), findsOneWidget);
  });
}
