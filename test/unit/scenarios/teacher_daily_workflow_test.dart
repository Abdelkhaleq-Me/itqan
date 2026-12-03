import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/core/design_system/app_theme.dart';
import 'package:itqan/data/quran/quran_repository.dart';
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
import 'package:itqan/features/dashboard/presentation/screens/teacher_today_screen.dart';
import 'package:itqan/features/recitation/data/recitations_repository.dart';
import 'package:itqan/features/recitation/domain/models/grade_scale.dart';
import 'package:itqan/features/recitation/domain/models/recitation_kind.dart';
import 'package:itqan/features/recitation/domain/models/recitation_model.dart';
import 'package:itqan/features/recitation/presentation/screens/recitation_form_screen.dart';
import 'package:itqan/features/students/data/students_repository.dart';
import 'package:itqan/features/students/domain/models/student_model.dart';
import 'package:itqan/features/students/domain/models/student_status.dart';
import 'package:itqan/features/students/presentation/screens/teacher_student_registration_dialog.dart';
import 'package:itqan/l10n/app_localizations.dart';

class _FakeClassesRepo implements ClassesRepository {
  List<ClassModel> classes = [];

  @override
  Future<List<ClassModel>> fetchClasses({
    bool? isActive,
    String? searchQuery,
  }) async => classes;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeStudentsRepo implements StudentsRepository {
  List<StudentModel> students = [];
  StudentModel? registeredStudent;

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
  Future<StudentModel> createStudent(StudentModel student) async {
    registeredStudent = student;
    students.add(student);
    return student;
  }

  @override
  Future<List<StudentModel>> fetchPendingStudents() async => [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAttendanceRepo implements AttendanceRepository {
  List<AttendanceModel> attendanceRecords = [];
  bool batchSaved = false;
  int editWindowDays = 3;

  @override
  Future<List<AttendanceModel>> fetchClassAttendance({
    String? classId,
    required DateTime date,
    int session = 1,
  }) async => attendanceRecords
      .where((a) => classId == null || a.classId == classId)
      .toList();

  @override
  Future<int> fetchEditWindowDays() async => editWindowDays;

  @override
  Future<void> batchUpsertAttendance(List<AttendanceModel> records) async {
    batchSaved = true;
    attendanceRecords = List.from(records);
  }

  @override
  Future<void> deleteAttendance(String id) async {
    attendanceRecords.removeWhere((r) => r.id == id);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeRecitationsRepo implements RecitationsRepository {
  List<RecitationModel> recitations = [];
  RecitationModel? lastCreated;
  int editWindowDays = 3;

  @override
  Future<List<RecitationModel>> fetchRecitations({
    String? studentId,
    String? classId,
    DateTime? date,
    int? session,
    int? limit,
  }) async => recitations;

  @override
  Future<RecitationModel?> fetchRecitationById(String id) async => null;

  @override
  Future<RecitationModel?> fetchStudentLastRecitation(
    String studentId, {
    RecitationKind? kind,
  }) async => null;

  @override
  Future<int?> fetchStudentLastNewAyahId(String studentId) async => 1;

  @override
  Future<int> fetchEditWindowDays() async => editWindowDays;

  @override
  Future<RecitationModel> createRecitation(RecitationModel recitation) async {
    lastCreated = recitation;
    recitations.add(recitation);
    return recitation;
  }

  @override
  Future<RecitationModel> updateRecitation(RecitationModel recitation) async {
    return recitation;
  }

  @override
  Future<void> deleteRecitation(String id) async {
    recitations.removeWhere((r) => r.id == id);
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

class _FakeAuthNotifier extends Notifier<AuthState> implements AuthNotifier {
  @override
  AuthState build() {
    return AuthState.authenticated(
      UserProfile(
        id: 'teacher_1',
        fullName: 'الشيخ عبد الله الجزائري',
        username: 'abdullah',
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

  testWidgets(
    'End-to-End Teacher Workflow: Today Dashboard -> Attendance -> Recitation -> Register Student',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      const classModel = ClassModel(
        id: 'class_1',
        name: 'حلقة النور',
        levelOrder: 1,
        studentsCount: 1,
        assignedTeacherNames: ['الشيخ عبد الله الجزائري'],
        assignedTeacherIds: ['teacher_1'],
      );

      final student1 = StudentModel(
        id: 'student_1',
        studentNo: 101,
        fullName: 'يوسف بن علي',
        classId: 'class_1',
        className: 'حلقة النور',
        createdAt: DateTime.now(),
      );

      final classesRepo = _FakeClassesRepo()..classes = [classModel];
      final studentsRepo = _FakeStudentsRepo()..students = [student1];
      final attendanceRepo = _FakeAttendanceRepo();
      final recitationsRepo = _FakeRecitationsRepo();

      Widget createSubject(Widget child) {
        return ProviderScope(
          overrides: [
            classesRepositoryProvider.overrideWithValue(classesRepo),
            studentsRepositoryProvider.overrideWithValue(studentsRepo),
            attendanceRepositoryProvider.overrideWithValue(attendanceRepo),
            recitationsRepositoryProvider.overrideWithValue(recitationsRepo),
            teacherAssignedClassesProvider.overrideWith(
              () => _FakeTeacherClassesNotifier([classModel]),
            ),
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
            home: child,
          ),
        );
      }

      // =========================================================================
      // STEP 1: Teacher Opens Today Dashboard
      // =========================================================================
      await tester.pumpWidget(createSubject(const TeacherTodayScreen()));
      await tester.pumpAndSettle();

      expect(find.text('حلقة النور'), findsWidgets);
      expect(find.text('أخذ الحضور السريع'), findsOneWidget);
      expect(find.text('إضافة تلميذ للحلقة'), findsOneWidget);

      // =========================================================================
      // STEP 2: Teacher Takes Attendance
      // =========================================================================
      await tester.pumpWidget(
        createSubject(const AttendanceScreen(initialClassId: 'class_1')),
      );
      await tester.pumpAndSettle();

      expect(find.text('تسجيل الحضور'), findsOneWidget);
      expect(find.text('يوسف بن علي'), findsOneWidget);

      // Tap "الكل حاضر" (Mark all present)
      await tester.tap(find.text('الكل حاضر'));
      await tester.pumpAndSettle();

      // Tap "حفظ الحضور"
      await tester.tap(find.widgetWithText(FilledButton, 'حفظ الحضور'));
      await tester.idle();
      await tester.pumpAndSettle();

      expect(attendanceRepo.batchSaved, isTrue);

      // Dismiss any active SnackBar before proceeding
      final scaffoldContext = tester.element(find.byType(Scaffold));
      ScaffoldMessenger.of(scaffoldContext).clearSnackBars();
      await tester.pumpAndSettle();

      // =========================================================================
      // STEP 3: Teacher Records Recitation for Student
      // =========================================================================
      await tester.pumpWidget(
        createSubject(
          Scaffold(
            body: Builder(
              builder: (ctx) => Center(
                child: ElevatedButton(
                  onPressed: () => Navigator.of(ctx).push(
                    MaterialPageRoute(
                      builder: (_) => const RecitationFormScreen(
                        classId: 'class_1',
                        studentId: 'student_1',
                        studentName: 'يوسف بن علي',
                      ),
                    ),
                  ),
                  child: const Text('افتح شاشة التسميع'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('افتح شاشة التسميع'));
      await tester.pumpAndSettle();

      expect(find.text('تسجيل التسميع'), findsOneWidget);
      expect(find.text('يوسف بن علي'), findsOneWidget);

      // Select grade "جيد جداً"
      await tester.tap(find.text('جيد جداً'));
      await tester.pumpAndSettle();

      // Submit recitation
      final saveRecitationButton = find.widgetWithText(
        FilledButton,
        'حفظ التسميع',
      );
      await tester.tap(saveRecitationButton);
      await tester.pumpAndSettle();

      expect(recitationsRepo.lastCreated, isNotNull);
      expect(recitationsRepo.lastCreated?.studentId, 'student_1');
      expect(recitationsRepo.lastCreated?.grade, GradeScale.veryGood);

      // =========================================================================
      // STEP 4: Teacher Registers New Student (Forced pending_approval)
      // =========================================================================
      await tester.pumpWidget(
        createSubject(
          Scaffold(
            body: Builder(
              builder: (ctx) => Center(
                child: ElevatedButton(
                  onPressed: () => TeacherStudentRegistrationDialog.show(
                    ctx,
                    assignedClass: classModel,
                  ),
                  child: const Text('افتح الحوار'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('افتح الحوار'));
      await tester.pumpAndSettle();

      expect(find.text('تسجيل تلميذ جديد في الحلقة'), findsOneWidget);
      expect(find.text('حلقة النور'), findsOneWidget);

      // Fill new student details
      final textFields = find.byType(TextFormField);
      await tester.enterText(textFields.at(0), 'بلال بن رباح الجزائري');
      await tester.enterText(textFields.at(1), 'رباح بن رباح');
      await tester.enterText(textFields.at(2), '0555998877');
      await tester.pumpAndSettle();

      // Submit registration request
      final submitButton = find.widgetWithText(
        ElevatedButton,
        'إرسال طلب التسجيل',
      );
      await tester.tap(submitButton);
      await tester.pumpAndSettle();

      expect(studentsRepo.registeredStudent, isNotNull);
      expect(studentsRepo.registeredStudent?.fullName, 'بلال بن رباح الجزائري');
      expect(studentsRepo.registeredStudent?.classId, 'class_1');
      // Critical architectural rule: teacher-created student is always pendingApproval
      expect(
        studentsRepo.registeredStudent?.status,
        StudentStatus.pendingApproval,
      );
    },
  );
}
