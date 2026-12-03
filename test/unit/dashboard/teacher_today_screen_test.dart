import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/core/design_system/app_theme.dart';
import 'package:itqan/core/design_system/widgets/empty_state.dart';
import 'package:itqan/data/quran/quran_repository.dart';
import 'package:itqan/features/attendance/data/attendance_repository.dart';
import 'package:itqan/features/attendance/domain/models/attendance_model.dart';
import 'package:itqan/features/auth/domain/models/auth_state.dart';
import 'package:itqan/features/auth/domain/models/user_profile.dart';
import 'package:itqan/features/auth/domain/models/user_role.dart';
import 'package:itqan/features/auth/presentation/providers/auth_provider.dart';
import 'package:itqan/features/classes/domain/models/class_model.dart';
import 'package:itqan/features/classes/presentation/providers/classes_provider.dart';
import 'package:itqan/features/dashboard/presentation/screens/teacher_today_screen.dart';
import 'package:itqan/features/recitation/data/recitations_repository.dart';
import 'package:itqan/features/recitation/domain/models/recitation_model.dart';
import 'package:itqan/features/students/data/students_repository.dart';
import 'package:itqan/features/students/domain/models/student_model.dart';
import 'package:itqan/features/students/domain/models/student_status.dart';
import 'package:itqan/l10n/app_localizations.dart';

class _FakeAttendanceRepository implements AttendanceRepository {
  List<AttendanceModel> records = [];

  @override
  Future<List<AttendanceModel>> fetchClassAttendance({
    String? classId,
    required DateTime date,
    int session = 1,
  }) async {
    return records
        .where((r) => classId == null || r.classId == classId)
        .toList();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeRecitationsRepository implements RecitationsRepository {
  List<RecitationModel> recitations = [];

  @override
  Future<List<RecitationModel>> fetchRecitations({
    String? studentId,
    String? classId,
    DateTime? date,
    int? session,
    int? limit,
  }) async {
    return recitations.where((r) {
      if (classId != null && r.classId != classId) return false;
      return true;
    }).toList();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeStudentsRepository implements StudentsRepository {
  List<StudentModel> students = [];

  @override
  Future<List<StudentModel>> fetchStudents({
    String? classId,
    StudentStatus? status,
    String? searchQuery,
    int? limit,
    int? offset,
  }) async {
    return students.where((s) {
      if (classId != null && s.classId != classId) return false;
      return true;
    }).toList();
  }

  @override
  Future<List<StudentModel>> fetchPendingStudents() async => [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAuthNotifier extends Notifier<AuthState> implements AuthNotifier {
  @override
  AuthState build() {
    return AuthState.authenticated(
      UserProfile(
        id: 'teacher_1',
        fullName: 'الشيخ عمر',
        username: 'omar',
        role: UserRole.teacher,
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
  Future<void> refresh() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late QuranRepository quranRepo;
  late _FakeAttendanceRepository fakeAttendanceRepo;
  late _FakeRecitationsRepository fakeRecitationsRepo;
  late _FakeStudentsRepository fakeStudentsRepo;

  const class1 = ClassModel(
    id: 'class_1',
    name: 'حلقة الفرقان',
    levelOrder: 1,
    targetFromAyahId: 1,
    targetToAyahId: 148,
  );

  const class2 = ClassModel(
    id: 'class_2',
    name: 'حلقة النور',
    levelOrder: 2,
    targetFromAyahId: 149,
    targetToAyahId: 300,
  );

  final student1 = StudentModel(
    id: 'student_1',
    fullName: 'أحمد بن علي',
    classId: 'class_1',
    enrolledOn: DateTime.now(),
  );

  final student2 = StudentModel(
    id: 'student_2',
    fullName: 'بلال عثمان',
    classId: 'class_1',
    enrolledOn: DateTime.now(),
  );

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
    fakeAttendanceRepo = _FakeAttendanceRepository();
    fakeRecitationsRepo = _FakeRecitationsRepository();
    fakeStudentsRepo = _FakeStudentsRepository()
      ..students = [student1, student2];
  });

  Widget createWidget({List<ClassModel> assignedClasses = const []}) {
    return ProviderScope(
      overrides: [
        attendanceRepositoryProvider.overrideWithValue(fakeAttendanceRepo),
        recitationsRepositoryProvider.overrideWithValue(fakeRecitationsRepo),
        studentsRepositoryProvider.overrideWithValue(fakeStudentsRepo),
        quranInitProvider.overrideWith((ref) async => quranRepo),
        quranRepositoryProvider.overrideWithValue(quranRepo),
        authNotifierProvider.overrideWith(() => _FakeAuthNotifier()),
        teacherAssignedClassesProvider.overrideWith(
          () => _FakeTeacherClassesNotifier(assignedClasses),
        ),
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
        home: const TeacherTodayScreen(),
      ),
    );
  }

  group('TeacherTodayScreen Widget Tests', () {
    testWidgets('displays empty state when teacher has no assigned classes', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(createWidget(assignedClasses: []));
      await tester.pumpAndSettle();

      expect(find.text('لم تُسند أي حلقة لحسابك بعد'), findsOneWidget);
      expect(
        find.textContaining('يرجى التواصل مع إدارة المدرسة'),
        findsOneWidget,
      );
    });

    testWidgets(
      'displays single assigned class banner when teacher has 1 class',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(800, 1200));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(createWidget(assignedClasses: [class1]));
        await tester.pumpAndSettle();

        expect(find.text('حلقة الفرقان'), findsOneWidget);
        expect(find.text('المستوى 1'), findsOneWidget);
        // ChoiceChips should NOT be displayed when only 1 class
        expect(find.byType(ChoiceChip), findsNothing);
      },
    );

    testWidgets(
      'displays ChoiceChips to switch between 2 classes when teacher has 2 classes',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(800, 1200));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(
          createWidget(assignedClasses: [class1, class2]),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ChoiceChip), findsNWidgets(2));
        expect(find.text('حلقة الفرقان'), findsOneWidget);
        expect(find.text('حلقة النور'), findsOneWidget);

        // Tap on class2 chip
        await tester.tap(find.text('حلقة النور'));
        await tester.pumpAndSettle();

        final chip2 = tester.widget<ChoiceChip>(
          find.widgetWithText(ChoiceChip, 'حلقة النور'),
        );
        expect(chip2.selected, isTrue);
      },
    );

    testWidgets('displays today metrics and quick action cards', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      // Student 1 present and recited, Student 2 remaining
      fakeAttendanceRepo.records = [
        AttendanceModel(
          studentId: 'student_1',
          classId: 'class_1',
          sessionDate: DateTime.now(),
        ),
      ];

      fakeRecitationsRepo.recitations = [
        RecitationModel(
          studentId: 'student_1',
          classId: 'class_1',
          sessionDate: DateTime.now(),
          fromAyahId: 1,
          toAyahId: 7,
        ),
      ];

      await tester.pumpWidget(createWidget(assignedClasses: [class1]));
      await tester.pumpAndSettle();

      expect(find.text('الحاضرون'), findsOneWidget);
      expect(find.text('سُمّع اليوم'), findsOneWidget);
      expect(find.text('المتبقون'), findsOneWidget);

      // Quick action card for attendance
      expect(find.text('أخذ الحضور السريع'), findsOneWidget);
      // Floating Action button for student registration
      expect(find.text('إضافة تلميذ للحلقة'), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsOneWidget);

      // Student 1 should be listed
      expect(find.text('أحمد بن علي'), findsOneWidget);
      // Student 2 should be listed
      expect(find.text('بلال عثمان'), findsOneWidget);
    });

    testWidgets(
      'displays EmptyState without overflow when class has no students in constrained height',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(800, 600));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        fakeStudentsRepo.students = [];
        fakeAttendanceRepo.records = [];
        fakeRecitationsRepo.recitations = [];

        await tester.pumpWidget(createWidget(assignedClasses: [class1]));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(EmptyState), findsOneWidget);
        expect(find.text('لا يوجد طلبة مسجلون في هذه الطبقة'), findsOneWidget);
      },
    );
  });
}
