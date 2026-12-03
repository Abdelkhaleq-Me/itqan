import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/core/design_system/app_theme.dart';
import 'package:itqan/core/design_system/widgets/attendance_chip.dart';
import 'package:itqan/features/attendance/data/attendance_repository.dart';
import 'package:itqan/features/attendance/domain/models/attendance_model.dart';
import 'package:itqan/features/attendance/presentation/screens/attendance_screen.dart';
import 'package:itqan/features/auth/domain/models/auth_state.dart';
import 'package:itqan/features/auth/domain/models/user_profile.dart';
import 'package:itqan/features/auth/domain/models/user_role.dart';
import 'package:itqan/features/auth/presentation/providers/auth_provider.dart';
import 'package:itqan/features/classes/data/classes_repository.dart';
import 'package:itqan/features/classes/domain/models/class_model.dart';
import 'package:itqan/features/classes/presentation/providers/classes_provider.dart';
import 'package:itqan/features/students/data/students_repository.dart';
import 'package:itqan/features/students/domain/models/student_model.dart';
import 'package:itqan/features/students/domain/models/student_status.dart';
import 'package:itqan/l10n/app_localizations.dart';

class _FakeAttendanceRepository implements AttendanceRepository {
  List<AttendanceModel> records = [];
  List<AttendanceModel> lastSavedBatch = [];
  int editWindowDays = 3;

  @override
  Future<List<AttendanceModel>> fetchClassAttendance({
    String? classId,
    required DateTime date,
    int session = 1,
  }) async {
    return records
        .where(
          (r) =>
              (classId == null || r.classId == classId) &&
              r.sessionDate.year == date.year &&
              r.sessionDate.month == date.month &&
              r.sessionDate.day == date.day &&
              r.session == session,
        )
        .toList();
  }

  @override
  Future<int> fetchEditWindowDays() async => editWindowDays;

  @override
  Future<void> batchUpsertAttendance(List<AttendanceModel> newRecords) async {
    lastSavedBatch = List.from(newRecords);
    for (final record in newRecords) {
      records.removeWhere(
        (r) =>
            r.studentId == record.studentId &&
            r.sessionDate == record.sessionDate &&
            r.session == record.session,
      );
      records.add(record);
    }
  }

  @override
  Future<void> deleteAttendance(String id) async {
    records.removeWhere((r) => r.id == id);
  }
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
      if (status != null && s.status != status) return false;
      return true;
    }).toList();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeClassesRepository implements ClassesRepository {
  List<ClassModel> classes = [];

  @override
  Future<List<ClassModel>> fetchClasses({
    bool? isActive,
    String? searchQuery,
  }) async => classes;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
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

void main() {
  late _FakeAttendanceRepository fakeAttendanceRepo;
  late _FakeStudentsRepository fakeStudentsRepo;
  late _FakeClassesRepository fakeClassesRepo;

  const testClass1 = ClassModel(
    id: 'class_1',
    name: 'حلقة الفرقان',
    levelOrder: 1,
    targetFromAyahId: 1,
    targetToAyahId: 148,
  );

  const testClass2 = ClassModel(
    id: 'class_2',
    name: 'حلقة النور',
    levelOrder: 2,
    targetFromAyahId: 149,
    targetToAyahId: 300,
  );

  final student1 = StudentModel(
    id: 'student_1',
    fullName: 'عبد الرحمن الجزائري',
    classId: 'class_1',
    className: 'حلقة الفرقان',
    enrolledOn: DateTime.now().subtract(const Duration(days: 30)),
  );

  final student2 = StudentModel(
    id: 'student_2',
    fullName: 'ياسين بلحاج',
    classId: 'class_1',
    className: 'حلقة الفرقان',
    enrolledOn: DateTime.now().subtract(const Duration(days: 20)),
  );

  final student3 = StudentModel(
    id: 'student_3',
    fullName: 'عمر المختار',
    classId: 'class_2',
    className: 'حلقة النور',
    enrolledOn: DateTime.now().subtract(const Duration(days: 10)),
  );

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          SystemChannels.platform,
          (message) async => null,
        );

    fakeAttendanceRepo = _FakeAttendanceRepository();
    fakeStudentsRepo = _FakeStudentsRepository()
      ..students = [student1, student2, student3];
    fakeClassesRepo = _FakeClassesRepository()
      ..classes = [testClass1, testClass2];
  });

  Widget createWidget({
    UserRole role = UserRole.teacher,
    String? initialClassId,
    bool passInitialClass = true,
    DateTime? initialDate,
  }) {
    return ProviderScope(
      overrides: [
        attendanceRepositoryProvider.overrideWithValue(fakeAttendanceRepo),
        studentsRepositoryProvider.overrideWithValue(fakeStudentsRepo),
        classesRepositoryProvider.overrideWithValue(fakeClassesRepo),
        authNotifierProvider.overrideWith(() => _FakeAuthNotifier(role)),
        teacherAssignedClassesProvider.overrideWith(
          () => _FakeTeacherClassesNotifier(fakeClassesRepo.classes),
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
        home: AttendanceScreen(
          initialClassId: passInitialClass
              ? (initialClassId ?? 'class_1')
              : null,
          initialDate: initialDate,
        ),
      ),
    );
  }

  group('AttendanceScreen Tests', () {
    testWidgets('renders students list and defaults to Present status', (
      tester,
    ) async {
      await tester.pumpWidget(createWidget());
      await tester.pumpAndSettle();

      expect(find.text('تسجيل الحضور'), findsOneWidget);
      expect(find.text('عبد الرحمن الجزائري'), findsOneWidget);
      expect(find.text('ياسين بلحاج'), findsOneWidget);
      expect(find.text('الكل حاضر'), findsOneWidget);
      expect(find.byType(AttendanceChip), findsNWidgets(2));
    });

    testWidgets(
      'cycles status on chip tap: present -> absent -> late -> excused -> present',
      (tester) async {
        await tester.pumpWidget(createWidget());
        await tester.pumpAndSettle();

        final chipFinder = find.byType(AttendanceChip).first;
        expect(
          find.descendant(of: chipFinder, matching: find.text('حاضر')),
          findsOneWidget,
        );

        // Tap 1: present -> absent
        await tester.tap(chipFinder);
        await tester.pumpAndSettle();
        expect(
          find.descendant(of: chipFinder, matching: find.text('غائب')),
          findsOneWidget,
        );

        // Tap 2: absent -> late
        await tester.tap(chipFinder);
        await tester.pumpAndSettle();
        expect(
          find.descendant(of: chipFinder, matching: find.text('متأخر')),
          findsOneWidget,
        );

        // Tap 3: late -> excused
        await tester.tap(chipFinder);
        await tester.pumpAndSettle();
        expect(
          find.descendant(of: chipFinder, matching: find.text('بعذر')),
          findsOneWidget,
        );

        // Tap 4: excused -> present
        await tester.tap(chipFinder);
        await tester.pumpAndSettle();
        expect(
          find.descendant(of: chipFinder, matching: find.text('حاضر')),
          findsOneWidget,
        );
      },
    );

    testWidgets('"All Present" button turns all students to Present', (
      tester,
    ) async {
      await tester.pumpWidget(createWidget());
      await tester.pumpAndSettle();

      // Change both students to absent
      final chips = find.byType(AttendanceChip);
      await tester.tap(chips.at(0)); // to absent
      await tester.tap(chips.at(1)); // to absent
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byType(AttendanceChip),
          matching: find.text('غائب'),
        ),
        findsNWidgets(2),
      );

      // Tap "الكل حاضر" button
      final allPresentBtn = find.text('الكل حاضر');
      expect(allPresentBtn, findsOneWidget);
      await tester.tap(allPresentBtn);
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byType(AttendanceChip),
          matching: find.text('حاضر'),
        ),
        findsNWidgets(2),
      );
    });

    testWidgets('Save attendance calls repository batchUpsertAttendance', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(createWidget());
      await tester.pumpAndSettle();

      final saveButton = find.widgetWithText(FilledButton, 'حفظ الحضور');
      expect(saveButton, findsOneWidget);
      await tester.tap(saveButton);
      await tester.idle();
      await tester.pumpAndSettle();

      expect(fakeAttendanceRepo.lastSavedBatch.length, 2);
      expect(fakeAttendanceRepo.lastSavedBatch[0].studentId, 'student_1');
      expect(fakeAttendanceRepo.lastSavedBatch[1].studentId, 'student_2');
      expect(find.text('تم حفظ سجل الحضور بنجاح'), findsOneWidget);
    });

    testWidgets('displays empty state when class has no students', (
      tester,
    ) async {
      fakeStudentsRepo.students = [];

      await tester.pumpWidget(createWidget());
      await tester.pumpAndSettle();

      expect(find.text('لا يوجد طلبة مسجلون في هذه الطبقة'), findsOneWidget);
      expect(find.text('الكل حاضر'), findsNothing);
      expect(find.text('حفظ الحضور'), findsNothing);
    });

    testWidgets(
      'teacher sees edit window notice when viewing past date beyond window',
      (tester) async {
        final pastDate = DateTime.now().subtract(const Duration(days: 5));

        await tester.pumpWidget(createWidget(initialDate: pastDate));
        await tester.pumpAndSettle();

        expect(find.textContaining('انتهت مهلة السماح'), findsOneWidget);
        expect(find.text('حفظ الحضور'), findsNothing);
      },
    );

    testWidgets('admin can edit past dates beyond teacher edit window', (
      tester,
    ) async {
      final pastDate = DateTime.now().subtract(const Duration(days: 10));

      await tester.pumpWidget(
        createWidget(role: UserRole.admin, initialDate: pastDate),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('انتهت مهلة السماح'), findsNothing);
      expect(find.text('حفظ الحضور'), findsOneWidget);
    });

    testWidgets(
      'nextDay button is disabled when viewing today to prevent future attendance',
      (tester) async {
        await tester.pumpWidget(createWidget());
        await tester.pumpAndSettle();

        // Find the nextDay button by its icon Icons.chevron_left_rounded
        final nextDayButton = tester.widget<IconButton>(
          find.widgetWithIcon(IconButton, Icons.chevron_left_rounded),
        );

        // Must be disabled (onPressed == null) when viewing today
        expect(nextDayButton.onPressed, isNull);
      },
    );

    testWidgets('nextDay button is enabled when viewing past date', (
      tester,
    ) async {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      await tester.pumpWidget(createWidget(initialDate: yesterday));
      await tester.pumpAndSettle();

      final nextDayButton = tester.widget<IconButton>(
        find.widgetWithIcon(IconButton, Icons.chevron_left_rounded),
      );

      // Must be enabled when viewing yesterday
      expect(nextDayButton.onPressed, isNotNull);
    });

    testWidgets('viewing future date displays future date warning banner', (
      tester,
    ) async {
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      await tester.pumpWidget(createWidget(initialDate: tomorrow));
      await tester.pumpAndSettle();

      expect(
        find.textContaining(
          'لا يمكن تسجيل الحضور أو التسميع لتاريخ في المستقبل',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('انتهت مهلة السماح'), findsNothing);
      expect(find.text('حفظ الحضور'), findsNothing);
    });

    testWidgets(
      'defaults to "all students" when initialClassId is null, showing all students and class badges',
      (tester) async {
        await tester.pumpWidget(createWidget(passInitialClass: false));
        await tester.pumpAndSettle();

        // Dropdown displays "جميع الطلاب"
        expect(find.text('جميع الطلاب'), findsOneWidget);

        // All 3 students from both classes appear
        expect(find.text('عبد الرحمن الجزائري'), findsOneWidget);
        expect(find.text('ياسين بلحاج'), findsOneWidget);
        expect(find.text('عمر المختار'), findsOneWidget);

        // Class name badges appear for students from different classes
        expect(find.text('حلقة الفرقان'), findsNWidgets(2));
        expect(find.text('حلقة النور'), findsOneWidget);
      },
    );

    testWidgets(
      'filters students by selecting class in dropdown and restores all students when switching back',
      (tester) async {
        await tester.pumpWidget(createWidget(passInitialClass: false));
        await tester.pumpAndSettle();

        // Initially all 3 students are visible
        expect(find.text('عمر المختار'), findsOneWidget);

        // Open dropdown by tapping on "جميع الطلاب"
        await tester.tap(find.text('جميع الطلاب'));
        await tester.pumpAndSettle();

        // Select "حلقة الفرقان"
        await tester.tap(find.text('حلقة الفرقان').last);
        await tester.pumpAndSettle();

        // Only students from class_1 are visible; student_3 is filtered out
        expect(find.text('عبد الرحمن الجزائري'), findsOneWidget);
        expect(find.text('ياسين بلحاج'), findsOneWidget);
        expect(find.text('عمر المختار'), findsNothing);

        // Now select "حلقة النور"
        await tester.tap(find.text('حلقة الفرقان'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('حلقة النور').last);
        await tester.pumpAndSettle();

        // Only student_3 from class_2 is visible
        expect(find.text('عبد الرحمن الجزائري'), findsNothing);
        expect(find.text('ياسين بلحاج'), findsNothing);
        expect(find.text('عمر المختار'), findsOneWidget);

        // Switch back to "جميع الطلاب"
        await tester.tap(find.text('حلقة النور'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('جميع الطلاب').last);
        await tester.pumpAndSettle();

        // All 3 students are visible again
        expect(find.text('عبد الرحمن الجزائري'), findsOneWidget);
        expect(find.text('ياسين بلحاج'), findsOneWidget);
        expect(find.text('عمر المختار'), findsOneWidget);
      },
    );

    testWidgets(
      'saves attendance for all students across classes when "all students" is selected',
      (tester) async {
        await tester.pumpWidget(createWidget(passInitialClass: false));
        await tester.pumpAndSettle();

        expect(find.text('جميع الطلاب'), findsOneWidget);
        expect(find.byType(AttendanceChip), findsNWidgets(3));

        // Tap Save Attendance button
        await tester.tap(find.text('حفظ الحضور'));
        await tester.pumpAndSettle();

        // Verify that records were saved for all 3 students with their respective classes
        expect(fakeAttendanceRepo.lastSavedBatch.length, 3);
        final class1Records = fakeAttendanceRepo.lastSavedBatch
            .where((r) => r.classId == 'class_1')
            .toList();
        final class2Records = fakeAttendanceRepo.lastSavedBatch
            .where((r) => r.classId == 'class_2')
            .toList();
        expect(class1Records.length, 2);
        expect(class2Records.length, 1);
        expect(class2Records.first.studentId, 'student_3');
      },
    );

    testWidgets(
      'shows WhatsApp button for absent student and opens AbsentWhatsAppSheet after save',
      (tester) async {
        await tester.pumpWidget(createWidget());
        await tester.pumpAndSettle();

        // Initially all are present, so no WhatsApp button is shown
        expect(find.byIcon(Icons.chat_rounded), findsNothing);

        // Tap first student's chip to cycle present -> absent
        await tester.tap(find.byType(AttendanceChip).first);
        await tester.pumpAndSettle();

        // WhatsApp button now appears for that absent student
        expect(find.byIcon(Icons.chat_rounded), findsOneWidget);

        // Save attendance
        await tester.tap(find.text('حفظ الحضور'));
        await tester.pumpAndSettle();

        // AbsentWhatsAppSheet opens automatically
        expect(find.text('إشعار أولياء أمور الغائبين'), findsOneWidget);
      },
    );
  });
}
