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
  }

  Future<void> toggleClassActive(String id, bool isActive) async {
    final repository = ref.read(classesRepositoryProvider);
    await repository.toggleClassActive(id, isActive);
    await refresh();
  }
}

final classesNotifierProvider =
    AsyncNotifierProvider<ClassesNotifier, List<ClassModel>>(
      ClassesNotifier.new,
    );

/// Filtered classes provider that returns:
/// - All active classes if the current user is an Admin
/// - Only classes assigned to the current user if they are a Teacher
final teacherAssignedClassesProvider = Provider<AsyncValue<List<ClassModel>>>((
  ref,
) {
  final authState = ref.watch(authNotifierProvider);
  final classesState = ref.watch(classesNotifierProvider);

  return classesState.whenData((classes) {
    if (authState.profile?.role == UserRole.admin) {
      return classes;
    }
    final teacherId = authState.profile?.id;
    if (teacherId == null) return <ClassModel>[];

    return classes
        .where((c) => c.assignedTeacherIds.contains(teacherId))
        .toList();
  });
});
