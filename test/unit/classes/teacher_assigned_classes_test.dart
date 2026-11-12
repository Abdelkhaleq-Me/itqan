import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/features/auth/domain/models/auth_state.dart';
import 'package:itqan/features/auth/domain/models/user_profile.dart';
import 'package:itqan/features/auth/domain/models/user_role.dart';
import 'package:itqan/features/auth/presentation/providers/auth_provider.dart';
import 'package:itqan/features/classes/data/classes_repository.dart';
import 'package:itqan/features/classes/domain/models/class_model.dart';
import 'package:itqan/features/classes/presentation/providers/classes_provider.dart';

class FakeClassesRepository implements ClassesRepository {
  List<ClassModel> classes = [];

  @override
  Future<List<ClassModel>> fetchClasses({
    bool? isActive,
    String? searchQuery,
  }) async {
    return classes.where((c) {
      if (isActive != null && c.isActive != isActive) return false;
      if (searchQuery != null &&
          searchQuery.isNotEmpty &&
          !c.name.contains(searchQuery)) {
        return false;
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
  }) async => throw UnimplementedError();

  @override
  Future<ClassModel> updateClass({
    required String id,
    required String name,
    required int levelOrder,
    String? description,
    int? targetFromAyahId,
    int? targetToAyahId,
    bool? isActive,
  }) async => throw UnimplementedError();

  @override
  Future<void> toggleClassActive(String id, bool isActive) async =>
      throw UnimplementedError();

  @override
  Future<ClassModel?> fetchClassById(String id) async =>
      throw UnimplementedError();
}

class FakeAuthNotifier extends AuthNotifier {
  final AuthState _initial;
  FakeAuthNotifier(this._initial);

  @override
  AuthState build() => _initial;
}

void main() {
  group('TeacherAssignedClassesNotifier & teacherAssignedClassesProvider', () {
    late FakeClassesRepository fakeRepo;

    final teacherProfile = UserProfile(
      id: 'teacher-uuid-1',
      fullName: 'أستاذ مصطفى',
      username: 'teacher1',
      role: UserRole.teacher,
      isActive: true,
      mustChangePassword: false,
      createdAt: DateTime.now(),
    );

    final adminProfile = UserProfile(
      id: 'admin-uuid-1',
      fullName: 'المدير',
      username: 'admin',
      role: UserRole.admin,
      isActive: true,
      mustChangePassword: false,
      createdAt: DateTime.now(),
    );

    final class1 = const ClassModel(
      id: 'cls-1',
      name: 'حلقة عقبة ابن نافع',
      levelOrder: 1,
      assignedTeacherIds: ['TEACHER-UUID-1'], // Test case insensitivity
      isActive: true,
    );

    final class2 = const ClassModel(
      id: 'cls-2',
      name: 'حلقة خالد بن الوليد',
      levelOrder: 2,
      assignedTeacherIds: ['other-teacher-uuid'],
      isActive: true,
    );

    final archivedClass = const ClassModel(
      id: 'cls-3',
      name: 'حلقة معطلة',
      levelOrder: 3,
      assignedTeacherIds: ['teacher-uuid-1'],
      isActive: false,
    );

    setUp(() {
      fakeRepo = FakeClassesRepository();
      fakeRepo.classes = [class1, class2, archivedClass];
    });

    test('returns only assigned active classes for teacher role', () async {
      final container = ProviderContainer(
        overrides: [
          classesRepositoryProvider.overrideWithValue(fakeRepo),
          authNotifierProvider.overrideWith(
            () => FakeAuthNotifier(AuthState.authenticated(teacherProfile)),
          ),
        ],
      );
      addTearDown(container.dispose);

      final result = await container.read(
        teacherAssignedClassesProvider.future,
      );
      expect(result.length, 1);
      expect(result.first.id, 'cls-1');
      expect(result.first.name, 'حلقة عقبة ابن نافع');
    });

    test('returns all active classes for admin role', () async {
      final container = ProviderContainer(
        overrides: [
          classesRepositoryProvider.overrideWithValue(fakeRepo),
          authNotifierProvider.overrideWith(
            () => FakeAuthNotifier(AuthState.authenticated(adminProfile)),
          ),
        ],
      );
      addTearDown(container.dispose);

      final result = await container.read(
        teacherAssignedClassesProvider.future,
      );
      expect(result.length, 2);
      expect(result.map((c) => c.id), containsAll(['cls-1', 'cls-2']));
    });

    test('refresh() updates assigned classes dynamically', () async {
      final container = ProviderContainer(
        overrides: [
          classesRepositoryProvider.overrideWithValue(fakeRepo),
          authNotifierProvider.overrideWith(
            () => FakeAuthNotifier(AuthState.authenticated(teacherProfile)),
          ),
        ],
      );
      addTearDown(container.dispose);

      var initial = await container.read(teacherAssignedClassesProvider.future);
      expect(initial.length, 1);

      // Admin assigns a second class to the teacher in the database
      fakeRepo.classes = [
        class1,
        class2.copyWith(assignedTeacherIds: ['teacher-uuid-1']),
        archivedClass,
      ];

      // Teacher pulls to refresh
      await container.read(teacherAssignedClassesProvider.notifier).refresh();

      final updated = container
          .read(teacherAssignedClassesProvider)
          .requireValue;
      expect(updated.length, 2);
      expect(updated.map((c) => c.id), containsAll(['cls-1', 'cls-2']));
    });
  });
}
