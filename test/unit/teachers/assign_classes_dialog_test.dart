import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/core/theme/app_theme.dart';
import 'package:itqan/features/auth/domain/models/auth_state.dart';
import 'package:itqan/features/auth/domain/models/user_profile.dart';
import 'package:itqan/features/auth/domain/models/user_role.dart';
import 'package:itqan/features/auth/presentation/providers/auth_provider.dart';
import 'package:itqan/features/classes/data/classes_repository.dart';
import 'package:itqan/features/classes/domain/models/class_model.dart';
import 'package:itqan/features/teachers/data/teachers_repository.dart';
import 'package:itqan/features/teachers/domain/models/teacher_model.dart';
import 'package:itqan/features/teachers/presentation/screens/assign_classes_dialog.dart';
import 'package:itqan/features/teachers/presentation/screens/teacher_detail_dialog.dart';
import 'package:itqan/l10n/app_localizations.dart';

class _FakeTeachersRepository implements TeachersRepository {
  List<TeacherModel> teachers = [];
  bool assignClassesCalled = false;
  String? lastTeacherId;
  List<String>? lastAssignedClassIds;
  bool shouldThrowOnAssign = false;
  String? throwMessage;

  @override
  Future<List<TeacherModel>> fetchTeachers({
    bool? isActive,
    String? searchQuery,
  }) async => teachers;

  @override
  Future<void> assignTeacherClasses({
    required String teacherId,
    required List<String> classIds,
  }) async {
    if (shouldThrowOnAssign) {
      throw Exception(throwMessage ?? 'فشل تعيين الطبقات للمعلم');
    }
    if (classIds.toSet().length > 2) {
      throw Exception('لا يمكن للمعلم أن يتولى أكثر من طبقتين في نفس الوقت');
    }
    assignClassesCalled = true;
    lastTeacherId = teacherId;
    lastAssignedClassIds = classIds;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeClassesRepository implements ClassesRepository {
  List<ClassModel> classes = [];
  bool shouldThrow = false;
  int fetchCallCount = 0;

  @override
  Future<List<ClassModel>> fetchClasses({
    bool? isActive,
    String? searchQuery,
  }) async {
    fetchCallCount++;
    if (shouldThrow) {
      throw Exception('فشل جلب قائمة الطبقات. يرجى التحقق من الاتصال.');
    }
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
        createdAt: DateTime(2026),
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _buildTestApp({
  required Widget child,
  required _FakeTeachersRepository teachersRepo,
  required _FakeClassesRepository classesRepo,
  ThemeData? theme,
}) {
  return ProviderScope(
    overrides: [
      teachersRepositoryProvider.overrideWithValue(teachersRepo),
      classesRepositoryProvider.overrideWithValue(classesRepo),
      authNotifierProvider.overrideWith(_FakeAuthNotifier.new),
    ],
    child: MaterialApp(
      theme: theme ?? AppTheme.lightTheme,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('ar')],
      locale: const Locale('ar'),
      home: Scaffold(body: Center(child: child)),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AssignClassesDialog Comprehensive Tests', () {
    testWidgets(
      'renders active classes, enforces max 2 limit with inline error banner and clears on uncheck',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(800, 1200));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        const teacher = TeacherModel(
          id: 't_1',
          fullName: 'الأستاذ عثمان',
          username: 'othman',
        );

        final teachersRepo = _FakeTeachersRepository()..teachers = [teacher];
        final classesRepo = _FakeClassesRepository()
          ..classes = [
            const ClassModel(id: 'c_1', name: 'حلقة الفجر', levelOrder: 1),
            const ClassModel(id: 'c_2', name: 'حلقة النور', levelOrder: 2),
            const ClassModel(id: 'c_3', name: 'حلقة الفرقان', levelOrder: 3),
          ];

        await tester.pumpWidget(
          _buildTestApp(
            child: const AssignClassesDialog(teacher: teacher),
            teachersRepo: teachersRepo,
            classesRepo: classesRepo,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('الحلقات المسندة'), findsOneWidget);
        expect(find.text('الأستاذ عثمان'), findsOneWidget);
        expect(find.text('حلقة الفجر'), findsOneWidget);
        expect(find.text('حلقة النور'), findsOneWidget);
        expect(find.text('حلقة الفرقان'), findsOneWidget);

        // Select first class -> count becomes 1/2
        await tester.tap(find.text('حلقة الفجر'));
        await tester.pumpAndSettle();
        expect(find.textContaining('1/2'), findsOneWidget);

        // Select second class -> count becomes 2/2
        await tester.tap(find.text('حلقة النور'));
        await tester.pumpAndSettle();
        expect(find.textContaining('2/2'), findsOneWidget);

        // Try selecting 3rd class -> triggers inline error banner
        await tester.tap(find.text('حلقة الفرقان'));
        await tester.pumpAndSettle();

        expect(
          find.text('لا يمكن للمعلم أن يتولى أكثر من طبقتين في نفس الوقت'),
          findsOneWidget,
        );

        // Uncheck one class -> error banner clears and count is 1/2
        await tester.tap(find.text('حلقة الفجر'));
        await tester.pumpAndSettle();

        expect(
          find.text('لا يمكن للمعلم أن يتولى أكثر من طبقتين في نفس الوقت'),
          findsNothing,
        );
        expect(find.textContaining('1/2'), findsOneWidget);

        // Submit with 1 class
        await tester.tap(find.widgetWithText(ElevatedButton, 'حفظ'));
        await tester.pumpAndSettle();

        expect(teachersRepo.assignClassesCalled, isTrue);
        expect(teachersRepo.lastAssignedClassIds, equals(['c_2']));
      },
    );

    testWidgets('re-saving exact same 2 classes succeeds without error', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      const teacher = TeacherModel(
        id: 't_2',
        fullName: 'الأستاذ أحمد',
        username: 'ahmed',
        assignedClasses: [
          TeacherAssignedClass(classId: 'c_1', className: 'حلقة الفجر'),
          TeacherAssignedClass(classId: 'c_2', className: 'حلقة النور'),
        ],
      );

      final teachersRepo = _FakeTeachersRepository()..teachers = [teacher];
      final classesRepo = _FakeClassesRepository()
        ..classes = [
          const ClassModel(id: 'c_1', name: 'حلقة الفجر', levelOrder: 1),
          const ClassModel(id: 'c_2', name: 'حلقة النور', levelOrder: 2),
          const ClassModel(id: 'c_3', name: 'حلقة الفرقان', levelOrder: 3),
        ];

      await tester.pumpWidget(
        _buildTestApp(
          child: const AssignClassesDialog(teacher: teacher),
          teachersRepo: teachersRepo,
          classesRepo: classesRepo,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('2/2'), findsOneWidget);

      // Tap Save directly without modifying
      await tester.tap(find.widgetWithText(ElevatedButton, 'حفظ'));
      await tester.pumpAndSettle();

      expect(teachersRepo.assignClassesCalled, isTrue);
      expect(teachersRepo.lastAssignedClassIds, containsAll(['c_1', 'c_2']));
      expect(teachersRepo.lastAssignedClassIds?.length, 2);
    });

    testWidgets(
      'shows archived class if already assigned to teacher, allows unchecking, and prevents re-checking',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(800, 1200));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        const teacher = TeacherModel(
          id: 't_3',
          fullName: 'الأستاذ خالد',
          username: 'khaled',
          assignedClasses: [
            TeacherAssignedClass(
              classId: 'c_archived',
              className: 'حلقة قديمة',
            ),
          ],
        );

        final teachersRepo = _FakeTeachersRepository()..teachers = [teacher];
        final classesRepo = _FakeClassesRepository()
          ..classes = [
            const ClassModel(
              id: 'c_archived',
              name: 'حلقة قديمة',
              levelOrder: 1,
              isActive: false,
            ),
            const ClassModel(
              id: 'c_archived_other',
              name: 'حلقة قديمة أخرى',
              levelOrder: 2,
              isActive: false,
            ),
            const ClassModel(id: 'c_active', name: 'حلقة نشطة', levelOrder: 3),
          ];

        await tester.pumpWidget(
          _buildTestApp(
            child: const AssignClassesDialog(teacher: teacher),
            teachersRepo: teachersRepo,
            classesRepo: classesRepo,
          ),
        );
        await tester.pumpAndSettle();

        // c_archived is visible with 'مؤرشفة' badge because teacher is assigned to it
        expect(find.text('حلقة قديمة'), findsOneWidget);
        expect(find.text('مؤرشفة'), findsOneWidget);

        // c_archived_other should NOT be visible because it is archived and not assigned
        expect(find.text('حلقة قديمة أخرى'), findsNothing);

        // c_active should be visible
        expect(find.text('حلقة نشطة'), findsOneWidget);

        // Uncheck the archived class
        await tester.tap(find.text('حلقة قديمة'));
        await tester.pumpAndSettle();

        expect(find.textContaining('0/2'), findsOneWidget);

        // Try tapping on the unchecked archived class -> should be disabled
        await tester.tap(find.text('حلقة قديمة'));
        await tester.pumpAndSettle();

        // It remains 0/2 because it cannot be checked
        expect(find.textContaining('0/2'), findsOneWidget);

        // Now check the active class
        await tester.tap(find.text('حلقة نشطة'));
        await tester.pumpAndSettle();

        expect(find.textContaining('1/2'), findsOneWidget);

        // Save
        await tester.tap(find.widgetWithText(ElevatedButton, 'حفظ'));
        await tester.pumpAndSettle();

        expect(teachersRepo.assignClassesCalled, isTrue);
        expect(teachersRepo.lastAssignedClassIds, equals(['c_active']));
      },
    );

    testWidgets(
      'displays loading error state with retry button and recovers on retry',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(800, 1200));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        const teacher = TeacherModel(
          id: 't_4',
          fullName: 'الأستاذ حمزة',
          username: 'hamza',
        );

        final teachersRepo = _FakeTeachersRepository()..teachers = [teacher];
        final classesRepo = _FakeClassesRepository()
          ..shouldThrow = true
          ..classes = [
            const ClassModel(id: 'c_1', name: 'حلقة الفجر', levelOrder: 1),
          ];

        await tester.pumpWidget(
          _buildTestApp(
            child: const AssignClassesDialog(teacher: teacher),
            teachersRepo: teachersRepo,
            classesRepo: classesRepo,
          ),
        );
        await tester.pumpAndSettle();

        // Error message shown with retry button
        expect(
          find.text('فشل جلب قائمة الطبقات. يرجى التحقق من الاتصال.'),
          findsOneWidget,
        );
        final retryBtn = find.widgetWithText(ElevatedButton, 'إعادة المحاولة');
        expect(retryBtn, findsOneWidget);

        // Fix error and tap retry
        classesRepo.shouldThrow = false;
        await tester.tap(retryBtn);
        await tester.pumpAndSettle();

        expect(find.text('حلقة الفجر'), findsOneWidget);
        expect(classesRepo.fetchCallCount, 2);
      },
    );

    testWidgets(
      'displays inline error banner when submission throws an exception',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(800, 1200));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        const teacher = TeacherModel(
          id: 't_5',
          fullName: 'الأستاذ يحيى',
          username: 'yahya',
        );

        final teachersRepo = _FakeTeachersRepository()
          ..teachers = [teacher]
          ..shouldThrowOnAssign = true
          ..throwMessage = 'فشل الاتصال بقاعدة البيانات';

        final classesRepo = _FakeClassesRepository()
          ..classes = [
            const ClassModel(id: 'c_1', name: 'حلقة الفجر', levelOrder: 1),
          ];

        await tester.pumpWidget(
          _buildTestApp(
            child: const AssignClassesDialog(teacher: teacher),
            teachersRepo: teachersRepo,
            classesRepo: classesRepo,
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('حلقة الفجر'));
        await tester.pumpAndSettle();

        await tester.tap(find.widgetWithText(ElevatedButton, 'حفظ'));
        await tester.pumpAndSettle();

        // Inline error banner shows the error
        expect(find.text('فشل الاتصال بقاعدة البيانات'), findsOneWidget);
      },
    );

    testWidgets(
      'renders properly with high-contrast theme-adaptive colors in dark mode',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(800, 1200));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        const teacher = TeacherModel(
          id: 't_dark',
          fullName: 'الشيخ بشير بن زقور',
          username: 'bachir',
        );

        final teachersRepo = _FakeTeachersRepository()..teachers = [teacher];
        final classesRepo = _FakeClassesRepository()
          ..classes = [
            const ClassModel(
              id: 'c_1',
              name: 'حلقة عثمان بن عفان رضي الله عنه',
              levelOrder: 1,
            ),
            const ClassModel(
              id: 'c_2',
              name: 'حلقة علي بن أبي طالب رضي الله عنه',
              levelOrder: 2,
            ),
          ];

        await tester.pumpWidget(
          _buildTestApp(
            child: const AssignClassesDialog(teacher: teacher),
            teachersRepo: teachersRepo,
            classesRepo: classesRepo,
            theme: AppTheme.darkTheme,
          ),
        );
        await tester.pumpAndSettle();

        // 1. Verify teacher full name is rendered with luminous dark-theme primary color (Color(0xFF66BB6A))
        final nameWidget = tester.widget<Text>(find.text('الشيخ بشير بن زقور'));
        expect(nameWidget.style?.color, const Color(0xFF66BB6A));

        // 2. Verify capacity subtitle text has high-contrast light mint green color (Color(0xFFB8E6BF))
        final capacityWidget = tester.widget<Text>(find.textContaining('0/2'));
        expect(capacityWidget.style?.color, const Color(0xFFB8E6BF));

        // 3. Select both classes to reach max capacity (2/2)
        await tester.tap(find.text('حلقة عثمان بن عفان رضي الله عنه'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('حلقة علي بن أبي طالب رضي الله عنه'));
        await tester.pumpAndSettle();

        // 4. Verify capacity subtitle text transitions to high-contrast luminous amber (Color(0xFFFFD54F))
        final maxCapacityWidget = tester.widget<Text>(
          find.textContaining('2/2'),
        );
        expect(maxCapacityWidget.style?.color, const Color(0xFFFFD54F));
      },
    );
  });

  group('TeacherDetailDialog Assigned Classes Tests', () {
    testWidgets(
      'displays noClassesAssigned when teacher has no assigned classes',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(800, 1200));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        const teacher = TeacherModel(
          id: 't_empty',
          fullName: 'الأستاذ عيسى',
          username: 'issa',
          phone: '0555001122',
        );

        final teachersRepo = _FakeTeachersRepository()..teachers = [teacher];
        final classesRepo = _FakeClassesRepository();

        await tester.pumpWidget(
          _buildTestApp(
            child: const TeacherDetailDialog(teacher: teacher),
            teachersRepo: teachersRepo,
            classesRepo: classesRepo,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('الحلقات المسندة'), findsOneWidget);
        expect(find.text('لم تُسند أي طبقة بعد'), findsOneWidget);
      },
    );

    testWidgets('displays class chips when teacher has assigned classes', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      const teacher = TeacherModel(
        id: 't_with_classes',
        fullName: 'الشيخ عبد الحميد',
        username: 'abdelhamid',
        phone: '0555334455',
        assignedClasses: [
          TeacherAssignedClass(classId: 'c_1', className: 'حلقة النور'),
          TeacherAssignedClass(classId: 'c_2', className: 'حلقة الفجر'),
        ],
      );

      final teachersRepo = _FakeTeachersRepository()..teachers = [teacher];
      final classesRepo = _FakeClassesRepository();

      await tester.pumpWidget(
        _buildTestApp(
          child: const TeacherDetailDialog(teacher: teacher),
          teachersRepo: teachersRepo,
          classesRepo: classesRepo,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('الحلقات المسندة'), findsOneWidget);
      expect(find.text('حلقة النور'), findsOneWidget);
      expect(find.text('حلقة الفجر'), findsOneWidget);
    });
  });
}
