import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/features/auth/domain/models/user_role.dart';
import 'package:itqan/features/auth/presentation/providers/auth_provider.dart';
import 'package:itqan/features/classes/data/classes_repository.dart';
import 'package:itqan/features/classes/domain/models/class_model.dart';

/// Filter for class active status: null = all, true = active only, false = archived only
final classActiveFilterProvider = StateProvider<bool?>((ref) => true);

/// Search query string for classes
final classSearchQueryProvider = StateProvider<String>((ref) => '');

class ClassesNotifier extends AsyncNotifier<List<ClassModel>> {
  @override
  FutureOr<List<ClassModel>> build() async {
    final repository = ref.watch(classesRepositoryProvider);
    final activeFilter = ref.watch(classActiveFilterProvider);
    final searchQuery = ref.watch(classSearchQueryProvider);

    return repository.fetchClasses(
      isActive: activeFilter,
      searchQuery: searchQuery,
    );
  }

  Future<void> refresh() async {
    final previousState = state;
    state = const AsyncLoading<List<ClassModel>>().copyWithPrevious(
      previousState,
    );
    final result = await AsyncValue.guard(() async {
      final repository = ref.read(classesRepositoryProvider);
      final activeFilter = ref.read(classActiveFilterProvider);
      final searchQuery = ref.read(classSearchQueryProvider);
      return repository.fetchClasses(
        isActive: activeFilter,
        searchQuery: searchQuery,
      );
    });

    if (result.hasError && previousState.hasValue) {
      // Retain cached classes in memory if refresh fails due to temporary network glitch
      state = AsyncData(previousState.requireValue);
    } else {
      state = result;
    }
  }

  Future<void> createClass({
    required String name,
    required int levelOrder,
    String? description,
    int? targetFromAyahId,
    int? targetToAyahId,
  }) async {
    final repository = ref.read(classesRepositoryProvider);
    await repository.createClass(
      name: name,
      levelOrder: levelOrder,
      description: description,
      targetFromAyahId: targetFromAyahId,
      targetToAyahId: targetToAyahId,
    );
    await refresh();
    ref.invalidate(teacherAssignedClassesProvider);
  }

  Future<void> updateClass({
    required String id,
    required String name,
    required int levelOrder,
    String? description,
    int? targetFromAyahId,
    int? targetToAyahId,
    bool? isActive,
  }) async {
    final repository = ref.read(classesRepositoryProvider);
    await repository.updateClass(
      id: id,
      name: name,
      levelOrder: levelOrder,
      description: description,
      targetFromAyahId: targetFromAyahId,
      targetToAyahId: targetToAyahId,
      isActive: isActive,
    );
    await refresh();
    ref.invalidate(teacherAssignedClassesProvider);
  }

  Future<void> toggleClassActive(String id, bool isActive) async {
    final repository = ref.read(classesRepositoryProvider);
    await repository.toggleClassActive(id, isActive);
    await refresh();
    ref.invalidate(teacherAssignedClassesProvider);
  }
}

final classesNotifierProvider =
    AsyncNotifierProvider<ClassesNotifier, List<ClassModel>>(
      ClassesNotifier.new,
    );

/// Filtered classes provider that returns:
/// - All active classes if the current user is an Admin
/// - Only classes assigned to the current user if they are a Teacher
///
/// Implemented as an independent [AsyncNotifier] so that:
/// 1. It is never polluted by admin search queries or status filters on ClassesListScreen.
/// 2. Teachers can pull-to-refresh their assigned classes roster independently.
class TeacherAssignedClassesNotifier extends AsyncNotifier<List<ClassModel>> {
  @override
  FutureOr<List<ClassModel>> build() async {
    final authState = ref.watch(authNotifierProvider);
    final user = authState.profile;
    if (user == null) return <ClassModel>[];

    final repository = ref.watch(classesRepositoryProvider);
    final allClasses = await repository.fetchClasses(isActive: true);

    if (user.role == UserRole.admin) {
      return allClasses;
    }

    final teacherId = user.id.trim().toLowerCase();
    return allClasses.where((c) {
      return c.assignedTeacherIds.any(
        (id) => id.trim().toLowerCase() == teacherId,
      );
    }).toList();
  }

  Future<void> refresh() async {
    final previousState = state;
    state = const AsyncLoading<List<ClassModel>>().copyWithPrevious(
      previousState,
    );
    final result = await AsyncValue.guard(() async {
      final authState = ref.read(authNotifierProvider);
      final user = authState.profile;
      if (user == null) return <ClassModel>[];

      final repository = ref.read(classesRepositoryProvider);
      final allClasses = await repository.fetchClasses(isActive: true);

      if (user.role == UserRole.admin) {
        return allClasses;
      }

      final teacherId = user.id.trim().toLowerCase();
      return allClasses.where((c) {
        return c.assignedTeacherIds.any(
          (id) => id.trim().toLowerCase() == teacherId,
        );
      }).toList();
    });

    if (result.hasError && previousState.hasValue) {
      state = AsyncData(previousState.requireValue);
    } else {
      state = result;
    }
  }
}

final teacherAssignedClassesProvider =
    AsyncNotifierProvider<TeacherAssignedClassesNotifier, List<ClassModel>>(
      TeacherAssignedClassesNotifier.new,
    );
