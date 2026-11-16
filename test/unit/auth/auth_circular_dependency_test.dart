import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/features/auth/data/auth_repository.dart';
import 'package:itqan/features/auth/domain/models/auth_state.dart' as domain;
import 'package:itqan/features/auth/domain/models/user_profile.dart';
import 'package:itqan/features/auth/domain/models/user_role.dart';
import 'package:itqan/features/auth/presentation/providers/auth_provider.dart';
import 'package:itqan/features/classes/data/classes_repository.dart';
import 'package:itqan/features/classes/domain/models/class_model.dart';
import 'package:itqan/features/classes/presentation/providers/classes_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sp;

class FakeAuthRepository implements AuthRepository {
  UserProfile? _profile;

  @override
  Stream<sp.AuthState> get onAuthStateChange => const Stream.empty();

  @override
  Future<UserProfile?> getCurrentUserProfile() async => _profile;

  @override
  Future<UserProfile> signIn({
    required String username,
    required String password,
    UserRole? expectedRole,
  }) async {
    final role = username == 'admin' ? UserRole.admin : UserRole.teacher;
    _profile = UserProfile(
      id: '${username}_id',
      fullName: username == 'admin' ? 'الشيخ المدير' : 'الأستاذ المعلم',
      username: username,
      role: role,
      isActive: true,
      mustChangePassword: false,
      createdAt: DateTime.now(),
    );
    return _profile!;
  }

  @override
  Future<UserProfile> changePassword({required String newPassword}) async {
    if (_profile == null) throw const AuthFailure('No user');
    _profile = _profile!.copyWith(mustChangePassword: false);
    return _profile!;
  }

  @override
  Future<void> signOut() async {
    _profile = null;
  }
}

class FakeClassesRepository implements ClassesRepository {
  @override
  Future<List<ClassModel>> fetchClasses({
    bool? isActive,
    String? searchQuery,
  }) async {
    return [
      ClassModel(
        id: 'class_1',
        name: 'حلقة عثمان بن عفان',
        levelOrder: 1,
        assignedTeacherIds: ['teacher_id'],
        createdAt: DateTime.now(),
      ),
    ];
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
  Future<ClassModel?> fetchClassById(String id) async => null;

  @override
  Future<void> toggleClassActive(String id, bool isActive) async {}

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
}

void main() {
  group(
    'AuthNotifier and TeacherAssignedClassesNotifier Circular Dependency Tests',
    () {
      late ProviderContainer container;
      late FakeAuthRepository fakeAuthRepo;

      setUp(() {
        fakeAuthRepo = FakeAuthRepository();
        container = ProviderContainer(
          overrides: [
            authRepositoryProvider.overrideWithValue(fakeAuthRepo),
            classesRepositoryProvider.overrideWithValue(
              FakeClassesRepository(),
            ),
          ],
        );
      });

      tearDown(() {
        container.dispose();
      });

      test('Admin signIn does not throw CircularDependencyError and updates teacherAssignedClassesProvider', () async {
        container.listen(teacherAssignedClassesProvider, (_, _) {});

        final success = await container
            .read(authNotifierProvider.notifier)
            .signIn('admin', 'pass123');

        expect(success, isTrue);
        final authState = container.read(authNotifierProvider);
        expect(authState.status, equals(domain.AuthStatus.authenticated));
        expect(authState.profile?.role, equals(UserRole.admin));
        expect(authState.errorMessage, isNull);

        // Await async build of teacherAssignedClassesProvider
        final classes = await container.read(
          teacherAssignedClassesProvider.future,
        );
        expect(classes.length, equals(1));
      });

      test('Teacher signIn does not throw CircularDependencyError and populates assigned classes', () async {
        container.listen(teacherAssignedClassesProvider, (_, _) {});

        final success = await container
            .read(authNotifierProvider.notifier)
            .signIn('teacher', 'pass123');

        expect(success, isTrue);
        final authState = container.read(authNotifierProvider);
        expect(authState.status, equals(domain.AuthStatus.authenticated));
        expect(authState.profile?.role, equals(UserRole.teacher));
        expect(authState.errorMessage, isNull);

        final classes = await container.read(
          teacherAssignedClassesProvider.future,
        );
        expect(classes.first.id, equals('class_1'));
      });

      test('Admin signOut completes cleanly without CircularDependencyError and resets state to unauthenticated', () async {
        container.listen(teacherAssignedClassesProvider, (_, _) {});

        // First login
        await container
            .read(authNotifierProvider.notifier)
            .signIn('admin', 'pass123');
        expect(
          container.read(authNotifierProvider).status,
          equals(domain.AuthStatus.authenticated),
        );
        await container.read(teacherAssignedClassesProvider.future);

        // Sign out
        await container.read(authNotifierProvider.notifier).signOut();

        final authState = container.read(authNotifierProvider);
        expect(authState.status, equals(domain.AuthStatus.unauthenticated));
        expect(authState.profile, isNull);
        expect(authState.errorMessage, isNull);

        final classes = await container.read(
          teacherAssignedClassesProvider.future,
        );
        expect(classes, isEmpty);
      });

      test('Teacher signOut completes cleanly without CircularDependencyError and resets state to unauthenticated', () async {
        container.listen(teacherAssignedClassesProvider, (_, _) {});

        // First login as teacher
        await container
            .read(authNotifierProvider.notifier)
            .signIn('teacher', 'pass123');
        expect(
          container.read(authNotifierProvider).status,
          equals(domain.AuthStatus.authenticated),
        );
        await container.read(teacherAssignedClassesProvider.future);

        // Sign out
        await container.read(authNotifierProvider.notifier).signOut();

        final authState = container.read(authNotifierProvider);
        expect(authState.status, equals(domain.AuthStatus.unauthenticated));
        expect(authState.profile, isNull);
        expect(authState.errorMessage, isNull);

        final classes = await container.read(
          teacherAssignedClassesProvider.future,
        );
        expect(classes, isEmpty);
      });

      test(
        'changePassword completes cleanly without CircularDependencyError',
        () async {
          container.listen(teacherAssignedClassesProvider, (_, _) {});

          await container
              .read(authNotifierProvider.notifier)
              .signIn('admin', 'pass123');
          final success = await container
              .read(authNotifierProvider.notifier)
              .changePassword('newPass1234');

          expect(success, isTrue);
          final authState = container.read(authNotifierProvider);
          expect(authState.status, equals(domain.AuthStatus.authenticated));
        },
      );
    },
  );
}
