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
import 'package:itqan/features/classes/presentation/screens/classes_list_screen.dart';
import 'package:itqan/l10n/app_localizations.dart';

class _FakeClassesRepository implements ClassesRepository {
  List<ClassModel> classes = [];
  ClassModel? lastCreated;
  ClassModel? lastUpdated;

  @override
  Future<List<ClassModel>> fetchClasses({
    bool? isActive,
    String? searchQuery,
  }) async {
    return classes.where((c) {
      if (isActive != null && c.isActive != isActive) return false;
      if (searchQuery != null && searchQuery.isNotEmpty) {
        if (!c.name.contains(searchQuery)) return false;
      }
      return true;
    }).toList();
  }

  @override
  Future<ClassModel> createClass({
    required String name,
    required int levelOrder,
    String? description,
    int? targetFromAyahId,
    int? targetToAyahId,
  }) async {
    final newClass = ClassModel(
      id: 'class_new_${classes.length + 1}',
      name: name,
      levelOrder: levelOrder,
      description: description,
      targetFromAyahId: targetFromAyahId,
      targetToAyahId: targetToAyahId,
      assignedTeacherNames: [],
      assignedTeacherIds: [],
    );
    lastCreated = newClass;
    classes.add(newClass);
    return newClass;
  }

  @override
  Future<ClassModel> updateClass({
    required String id,
    required String name,
    required int levelOrder,
    String? description,
    int? targetFromAyahId,
    int? targetToAyahId,
    bool? isActive,
  }) async {
    final idx = classes.indexWhere((c) => c.id == id);
    if (idx != -1) {
      final updated = classes[idx].copyWith(
        name: name,
        levelOrder: levelOrder,
        description: description,
        isActive: isActive,
      );
      lastUpdated = updated;
      classes[idx] = updated;
      return updated;
    }
    throw Exception('Class not found');
  }

  @override
  Future<void> toggleClassActive(String id, bool isActive) async {
    final idx = classes.indexWhere((c) => c.id == id);
    if (idx != -1) {
      classes[idx] = classes[idx].copyWith(isActive: isActive);
    }
  }

  @override
  Future<ClassModel?> fetchClassById(String id) async {
    try {
      return classes.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }
}

class _FakeAuthNotifier extends Notifier<AuthState> implements AuthNotifier {
  @override
  AuthState build() {
    return AuthState.authenticated(
      UserProfile(
        id: 'admin_1',
        fullName: 'المدير',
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
  late _FakeClassesRepository fakeClassesRepo;

  const classActive = ClassModel(
    id: 'class_1',
    name: 'حلقة الفرقان',
    levelOrder: 1,
    studentsCount: 15,
    assignedTeacherNames: ['الشيخ أحمد'],
    assignedTeacherIds: ['t_1'],
  );

  const classArchived = ClassModel(
    id: 'class_2',
    name: 'حلقة النور المؤرشفة',
    levelOrder: 2,
    isActive: false,
  );

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          SystemChannels.platform,
          (message) async => null,
        );
  });

  setUp(() {
    fakeClassesRepo = _FakeClassesRepository()
      ..classes = [classActive, classArchived];
  });

  Widget createWidget() {
    return ProviderScope(
      overrides: [
        classesRepositoryProvider.overrideWithValue(fakeClassesRepo),
        authNotifierProvider.overrideWith(() => _FakeAuthNotifier()),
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
        home: const ClassesListScreen(),
      ),
    );
  }

  group('ClassesListScreen Widget Tests', () {
    testWidgets('renders active classes with teachers and level', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(createWidget());
      await tester.pumpAndSettle();

      expect(find.text('إدارة الطبقات'), findsOneWidget);
      expect(find.text('حلقة الفرقان'), findsOneWidget);
      expect(find.text('المستوى 1'), findsOneWidget);
      expect(find.textContaining('الشيخ أحمد'), findsOneWidget);
      // Archived class should NOT be in active tab
      expect(find.text('حلقة النور المؤرشفة'), findsNothing);
    });

    testWidgets('filters by archived status when clicking archived chip', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(createWidget());
      await tester.pumpAndSettle();

      // Click "المؤرشفة" filter chip
      await tester.tap(find.text('المؤرشفة'));
      await tester.pumpAndSettle();

      expect(find.text('حلقة النور المؤرشفة'), findsOneWidget);
      expect(find.text('حلقة الفرقان'), findsNothing);
    });

    testWidgets('creates new class via ClassFormDialog', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(createWidget());
      await tester.pumpAndSettle();

      // Tap FAB "إضافة طبقة"
      await tester.tap(find.text('إضافة طبقة'));
      await tester.pumpAndSettle();

      // Enter class details
      final textFields = find.byType(TextFormField);
      // Name
      await tester.enterText(textFields.at(0), 'حلقة التيسير');
      // Level
      await tester.enterText(textFields.at(1), '3');
      // Description
      await tester.enterText(textFields.at(2), 'حلقة مخصصة للمبتدئين');
      await tester.pumpAndSettle();

      // Tap confirm in dialog
      await tester.tap(find.text('تأكيد'));
      await tester.pumpAndSettle();

      expect(fakeClassesRepo.lastCreated, isNotNull);
      expect(fakeClassesRepo.lastCreated!.name, 'حلقة التيسير');
      expect(fakeClassesRepo.lastCreated!.levelOrder, 3);
      expect(fakeClassesRepo.lastCreated!.description, 'حلقة مخصصة للمبتدئين');

      // Should be rendered in the list
      expect(find.text('حلقة التيسير'), findsOneWidget);
    });
  });
}
