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
import 'package:itqan/features/classes/data/classes_repository.dart';
import 'package:itqan/features/classes/domain/models/class_model.dart';
import 'package:itqan/features/teachers/data/teachers_repository.dart';
import 'package:itqan/features/teachers/domain/models/teacher_model.dart';
import 'package:itqan/features/teachers/presentation/screens/assign_classes_dialog.dart';
import 'package:itqan/features/teachers/presentation/screens/teacher_form_dialog.dart';
import 'package:itqan/features/teachers/presentation/screens/teachers_list_screen.dart';
import 'package:itqan/l10n/app_localizations.dart';

class _FakeTeachersRepository implements TeachersRepository {
  List<TeacherModel> teachers = [];
  bool assignClassesCalled = false;
  List<String>? lastAssignedClassIds;
  String? lastResetTeacherId;

  @override
  Future<List<TeacherModel>> fetchTeachers({
    bool? isActive,
    String? searchQuery,
  }) async {
    return teachers.where((t) {
      if (isActive != null && t.isActive != isActive) return false;
      if (searchQuery != null && searchQuery.isNotEmpty) {
        if (!t.fullName.contains(searchQuery) &&
            !t.username.contains(searchQuery)) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  @override
  Future<Map<String, dynamic>> createTeacher({
    required String username,
    required String fullName,
    String? phone,
    String? tempPassword,
  }) async {
    final newTeacher = TeacherModel(
      id: 'teacher_${teachers.length + 1}',
      fullName: fullName,
      username: username,
      phone: phone,
    );
    teachers.add(newTeacher);
    return {'success': true, 'temp_password': tempPassword ?? 'Temp@123'};
  }

  @override
  Future<void> updateTeacherProfile({
    required String id,
    required String fullName,
    String? phone,
  }) async {
    final index = teachers.indexWhere((t) => t.id == id);
    if (index != -1) {
      teachers[index] = teachers[index].copyWith(
        fullName: fullName,
        phone: phone,
      );
    }
  }

  @override
  Future<void> toggleTeacherActive({
    required String id,
    required bool isActive,
  }) async {
    final index = teachers.indexWhere((t) => t.id == id);
    if (index != -1) {
      teachers[index] = teachers[index].copyWith(isActive: isActive);
    }
  }

  @override
  Future<String> resetTeacherPassword({
    required String id,
    String? newTempPassword,
  }) async {
    lastResetTeacherId = id;
    return newTempPassword ?? 'GeneratedPass123';
  }

  @override
  Future<void> assignTeacherClasses({
    required String teacherId,
    required List<String> classIds,
  }) async {
    if (classIds.toSet().length > 2) {
      throw Exception('لا يمكن للمعلم أن يتولى أكثر من طبقتين في نفس الوقت');
    }
    assignClassesCalled = true;
    lastAssignedClassIds = classIds;
    final index = teachers.indexWhere((t) => t.id == teacherId);
    if (index != -1) {
      final updatedClasses = classIds
          .map(
            (cid) => TeacherAssignedClass(classId: cid, className: 'حلقة $cid'),
          )
          .toList();
      teachers[index] = teachers[index].copyWith(
        assignedClasses: updatedClasses,
      );
    }
  }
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

class _FakeAuthNotifier extends Notifier<AuthState> implements AuthNotifier {
  @override
  AuthState build() {
    return AuthState.authenticated(
      UserProfile(
        id: 'admin_1',
        fullName: 'مدير المدرسة',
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
    required _FakeTeachersRepository teachersRepo,
    required _FakeClassesRepository classesRepo,
    Widget? home,
  }) {
    return ProviderScope(
      overrides: [
        teachersRepositoryProvider.overrideWithValue(teachersRepo),
        classesRepositoryProvider.overrideWithValue(classesRepo),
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
        home: home ?? const TeachersListScreen(),
      ),
    );
  }

  testWidgets(
    'TeachersListScreen renders teachers with active/inactive indicators',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final teachersRepo = _FakeTeachersRepository()
        ..teachers = [
          const TeacherModel(
            id: 't_1',
            fullName: 'الشيخ عبد الله الجزائري',
            username: 'abdullah',
            phone: '0555112233',
            assignedClasses: [
              TeacherAssignedClass(classId: 'c_1', className: 'حلقة النور'),
            ],
          ),
          const TeacherModel(
            id: 't_2',
            fullName: 'الأستاذ أحمد مقرئ',
            username: 'ahmed',
            phone: '0555445566',
            isActive: false,
          ),
        ];

      final classesRepo = _FakeClassesRepository();

      await tester.pumpWidget(
        createSubject(teachersRepo: teachersRepo, classesRepo: classesRepo),
      );
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text('إدارة المعلمين'),
        ),
        findsOneWidget,
      );
      expect(find.text('الشيخ عبد الله الجزائري'), findsOneWidget);
      expect(find.text('@abdullah'), findsOneWidget);
      expect(find.text('حلقة النور'), findsOneWidget);

      // Switch filter to "all" to see disabled teacher as well
      await tester.tap(find.text('الكل'));
      await tester.pumpAndSettle();

      expect(find.text('الأستاذ أحمد مقرئ'), findsOneWidget);
      expect(find.text('المعطلون'), findsWidgets);
    },
  );

  testWidgets('TeacherFormDialog validates fields and adds new teacher', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final teachersRepo = _FakeTeachersRepository();
    final classesRepo = _FakeClassesRepository();

    await tester.pumpWidget(
      createSubject(
        teachersRepo: teachersRepo,
        classesRepo: classesRepo,
        home: const Scaffold(body: Center(child: _DialogLauncher())),
      ),
    );
    await tester.pumpAndSettle();

    // Tap launch dialog button
    await tester.tap(find.text('فتح الحوار'));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('إضافة معلم'),
      ),
      findsOneWidget,
    );

    // Try submitting without data - validation triggers
    await tester.tap(find.widgetWithText(ElevatedButton, 'تأكيد'));
    await tester.pumpAndSettle();

    expect(teachersRepo.teachers, isEmpty);

    // Fill form
    final textFields = find.byType(TextFormField);
    await tester.enterText(textFields.at(0), 'الأستاذ ياسين');
    await tester.enterText(textFields.at(1), 'yassine');
    await tester.enterText(textFields.at(2), '0550123456');
    await tester.pumpAndSettle();

    // Submit
    await tester.tap(find.widgetWithText(ElevatedButton, 'تأكيد'));
    await tester.pumpAndSettle();

    expect(teachersRepo.teachers.length, 1);
    expect(teachersRepo.teachers.first.fullName, 'الأستاذ ياسين');
    expect(teachersRepo.teachers.first.username, 'yassine');
  });

  testWidgets('AssignClassesDialog enforces max 2 classes per teacher limit', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    const teacher = TeacherModel(
      id: 't_test',
      fullName: 'الشيخ عبد الله',
      username: 'abdullah',
    );

    final teachersRepo = _FakeTeachersRepository()..teachers = [teacher];
    final classesRepo = _FakeClassesRepository()
      ..classes = [
        const ClassModel(
          id: 'c_1',
          name: 'حلقة الفجر',
          levelOrder: 1,
          studentsCount: 10,
        ),
        const ClassModel(
          id: 'c_2',
          name: 'حلقة النور',
          levelOrder: 2,
          studentsCount: 12,
        ),
        const ClassModel(
          id: 'c_3',
          name: 'حلقة الإتقان',
          levelOrder: 3,
          studentsCount: 15,
        ),
      ];

    await tester.pumpWidget(
      createSubject(
        teachersRepo: teachersRepo,
        classesRepo: classesRepo,
        home: const Scaffold(body: AssignClassesDialog(teacher: teacher)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('الحلقات المسندة'), findsOneWidget);
    expect(find.text('حلقة الفجر'), findsOneWidget);
    expect(find.text('حلقة النور'), findsOneWidget);
    expect(find.text('حلقة الإتقان'), findsOneWidget);

    // Select first class
    await tester.tap(find.text('حلقة الفجر'));
    await tester.pumpAndSettle();

    // Select second class
    await tester.tap(find.text('حلقة النور'));
    await tester.pumpAndSettle();

    // Try selecting third class -> should block and show snackbar error
    await tester.tap(find.text('حلقة الإتقان'));
    await tester.pumpAndSettle();

    expect(
      find.text('لا يمكن للمعلم أن يتولى أكثر من طبقتين في نفس الوقت'),
      findsOneWidget,
    );

    // Now submit with the 2 allowed classes
    final saveButton = find.widgetWithText(ElevatedButton, 'حفظ');
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(teachersRepo.assignClassesCalled, isTrue);
    expect(teachersRepo.lastAssignedClassIds, containsAll(['c_1', 'c_2']));
    expect(teachersRepo.lastAssignedClassIds?.length, 2);
  });

  testWidgets('Reset password dialog requests confirmation and invokes reset', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    const teacher = TeacherModel(
      id: 't_reset_1',
      fullName: 'الشيخ عبد الله',
      username: 'abdullah',
      phone: '0555112233',
    );

    final teachersRepo = _FakeTeachersRepository()..teachers = [teacher];
    final classesRepo = _FakeClassesRepository();

    await tester.pumpWidget(
      createSubject(teachersRepo: teachersRepo, classesRepo: classesRepo),
    );
    await tester.pumpAndSettle();

    // Tap more options icon on teacher card
    final moreButton = find.byIcon(Icons.more_vert_rounded);
    await tester.tap(moreButton);
    await tester.pumpAndSettle();

    // Tap reset password menu item
    await tester.tap(find.text('إعادة تعيين كلمة السر'));
    await tester.pumpAndSettle();

    // Confirmation dialog appears
    expect(find.text('إعادة تعيين كلمة السر'), findsWidgets);
    expect(find.text('تأكيد'), findsOneWidget);

    // Confirm reset
    await tester.tap(find.text('تأكيد'));
    await tester.pumpAndSettle();

    expect(teachersRepo.lastResetTeacherId, 't_reset_1');
    expect(find.text('تمت إعادة تعيين كلمة السر بنجاح'), findsOneWidget);
  });
}

class _DialogLauncher extends StatelessWidget {
  const _DialogLauncher();

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () => TeacherFormDialog.show(context),
      child: const Text('فتح الحوار'),
    );
  }
}
