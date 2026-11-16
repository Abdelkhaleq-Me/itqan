import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/core/design_system/app_theme.dart';
import 'package:itqan/core/design_system/widgets/app_card.dart';
import 'package:itqan/features/auth/domain/models/auth_state.dart';
import 'package:itqan/features/auth/domain/models/user_profile.dart';
import 'package:itqan/features/auth/domain/models/user_role.dart';
import 'package:itqan/features/auth/presentation/providers/auth_provider.dart';
import 'package:itqan/features/classes/data/classes_repository.dart';
import 'package:itqan/features/classes/domain/models/class_model.dart';
import 'package:itqan/features/students/data/student_profile_repository.dart';
import 'package:itqan/features/students/data/students_repository.dart';
import 'package:itqan/features/students/domain/models/student_model.dart';
import 'package:itqan/features/students/domain/models/student_status.dart';
import 'package:itqan/features/students/presentation/screens/students_list_screen.dart';
import 'package:itqan/l10n/app_localizations.dart';

class _FakeStudentsRepository implements StudentsRepository {
  List<StudentModel> students = [];
  String? lastUpdatedStatusId;
  StudentStatus? lastUpdatedStatus;
  List<String>? lastBulkMoveIds;
  String? lastBulkMoveTargetClassId;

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
      if (searchQuery != null && searchQuery.isNotEmpty) {
        if (!s.fullName.contains(searchQuery)) return false;
      }
      return true;
    }).toList();
  }

  @override
  Future<StudentModel> createStudent(StudentModel student) async {
    students.add(student);
    return student;
  }

  @override
  Future<StudentModel> updateStudent(StudentModel student) async {
    final idx = students.indexWhere((s) => s.id == student.id);
    if (idx != -1) {
      students[idx] = student;
    }
    return student;
  }

  @override
  Future<void> updateStudentStatus(String id, StudentStatus newStatus) async {
    lastUpdatedStatusId = id;
    lastUpdatedStatus = newStatus;
    final idx = students.indexWhere((s) => s.id == id);
    if (idx != -1) {
      students[idx] = students[idx].copyWith(status: newStatus);
    }
  }

  @override
  Future<void> moveStudent({
    required String studentId,
    required String targetClassId,
  }) async {
    final idx = students.indexWhere((s) => s.id == studentId);
    if (idx != -1) {
      students[idx] = students[idx].copyWith(classId: targetClassId);
    }
  }

  @override
  Future<int> bulkMoveStudents({
    required List<String> studentIds,
    required String targetClassId,
  }) async {
    lastBulkMoveIds = studentIds;
    lastBulkMoveTargetClassId = targetClassId;
    return studentIds.length;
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
  }) async {
    return classes;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeStudentProfileRepository implements StudentProfileRepository {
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
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          SystemChannels.platform,
          (message) async => null,
        );
  });

  Widget createSubject({
    required _FakeStudentsRepository studentsRepo,
    required _FakeClassesRepository classesRepo,
  }) {
    return ProviderScope(
      overrides: [
        studentsRepositoryProvider.overrideWithValue(studentsRepo),
        classesRepositoryProvider.overrideWithValue(classesRepo),
        studentProfileRepositoryProvider.overrideWithValue(
          _FakeStudentProfileRepository(),
        ),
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
        home: const StudentsListScreen(),
      ),
    );
  }

  testWidgets(
    'StudentsListScreen renders students with studentNo, name, and status',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final studentsRepo = _FakeStudentsRepository()
        ..students = [
          StudentModel(
            id: 's_1',
            studentNo: 101,
            fullName: 'محمد الأمين بن سالم',
            classId: 'c_1',
            className: 'حلقة الفرقان',
            createdAt: DateTime.now(),
          ),
          StudentModel(
            id: 's_2',
            studentNo: 102,
            fullName: 'إبراهيم الخليل بن عمر',
            classId: 'c_1',
            className: 'حلقة الفرقان',
            createdAt: DateTime.now(),
          ),
        ];

      final classesRepo = _FakeClassesRepository()
        ..classes = [
          const ClassModel(
            id: 'c_1',
            name: 'حلقة الفرقان',
            levelOrder: 1,
            studentsCount: 2,
          ),
        ];

      await tester.pumpWidget(
        createSubject(studentsRepo: studentsRepo, classesRepo: classesRepo),
      );
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text('إدارة الطلبة'),
        ),
        findsOneWidget,
      );
      expect(find.text('#101'), findsOneWidget);
      expect(find.text('محمد الأمين بن سالم'), findsOneWidget);

      expect(find.text('#102'), findsOneWidget);
      expect(find.text('إبراهيم الخليل بن عمر'), findsOneWidget);
      expect(
        find.descendant(of: find.byType(AppCard), matching: find.text('نشط')),
        findsNWidgets(2),
      );
    },
  );

  testWidgets('StudentsListScreen filters students by status', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final studentsRepo = _FakeStudentsRepository()
      ..students = [
        StudentModel(
          id: 's_1',
          studentNo: 101,
          fullName: 'محمد الأمين',
          createdAt: DateTime.now(),
        ),
        StudentModel(
          id: 's_2',
          studentNo: 102,
          fullName: 'إبراهيم الخليل',
          status: StudentStatus.pendingApproval,
          createdAt: DateTime.now(),
        ),
      ];

    final classesRepo = _FakeClassesRepository();

    await tester.pumpWidget(
      createSubject(studentsRepo: studentsRepo, classesRepo: classesRepo),
    );
    await tester.pumpAndSettle();

    // Default status filter is 'active'
    expect(find.text('محمد الأمين'), findsOneWidget);
    expect(find.text('إبراهيم الخليل'), findsNothing);

    // Tap status filter chip for 'بانتظار الاعتماد'
    await tester.tap(find.widgetWithText(FilterChip, 'بانتظار الاعتماد'));
    await tester.pumpAndSettle();

    // Now only s_2 should be shown
    expect(find.text('إبراهيم الخليل'), findsOneWidget);
    expect(find.text('محمد الأمين'), findsNothing);
  });

  testWidgets('Long press enters selection mode and exposes bulk operations', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final studentsRepo = _FakeStudentsRepository()
      ..students = [
        StudentModel(
          id: 's_1',
          studentNo: 101,
          fullName: 'محمد الأمين',
          createdAt: DateTime.now(),
        ),
        StudentModel(
          id: 's_2',
          studentNo: 102,
          fullName: 'إبراهيم الخليل',
          createdAt: DateTime.now(),
        ),
      ];

    final classesRepo = _FakeClassesRepository();

    await tester.pumpWidget(
      createSubject(studentsRepo: studentsRepo, classesRepo: classesRepo),
    );
    await tester.pumpAndSettle();

    // Long press on first student to enter selection mode
    await tester.longPress(find.text('محمد الأمين'));
    await tester.pumpAndSettle();

    // Check header updates to selection mode
    expect(find.text('تم تحديد 1'), findsOneWidget);
    expect(find.text('تحديد الكل'), findsOneWidget);

    // Bottom bulk action bar appears
    expect(find.textContaining('ترقية'), findsOneWidget);
    expect(find.textContaining('نقل المحددين'), findsOneWidget);

    // Tap "تحديد الكل"
    await tester.tap(find.text('تحديد الكل'));
    await tester.pumpAndSettle();

    expect(find.text('تم تحديد 2'), findsOneWidget);
    expect(find.text('إلغاء التحديد'), findsOneWidget);
  });

  testWidgets('Popup menu allows updating student status', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final student = StudentModel(
      id: 's_1',
      studentNo: 101,
      fullName: 'محمد الأمين',
      createdAt: DateTime.now(),
    );

    final studentsRepo = _FakeStudentsRepository()..students = [student];
    final classesRepo = _FakeClassesRepository();

    await tester.pumpWidget(
      createSubject(studentsRepo: studentsRepo, classesRepo: classesRepo),
    );
    await tester.pumpAndSettle();

    // Tap more options on student card
    final moreBtn = find.byIcon(Icons.more_vert_rounded);
    await tester.tap(moreBtn);
    await tester.pumpAndSettle();

    // Tap status change option
    await tester.tap(find.text('حالة الطالب'));
    await tester.pumpAndSettle();

    // Select 'منقطع مؤقتاً' (paused) from dialog
    final dialogOption = find.descendant(
      of: find.byType(SimpleDialog),
      matching: find.text('منقطع مؤقتاً'),
    );
    await tester.tap(dialogOption);
    await tester.pumpAndSettle();

    expect(studentsRepo.lastUpdatedStatusId, 's_1');
    expect(studentsRepo.lastUpdatedStatus, StudentStatus.paused);
  });
}
