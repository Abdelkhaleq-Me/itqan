import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/features/classes/presentation/providers/classes_provider.dart';
import 'package:itqan/features/teachers/data/teachers_repository.dart';
import 'package:itqan/features/teachers/domain/models/teacher_model.dart';

/// Filter for teacher active status: null = all, true = active only, false = disabled only
final teacherActiveFilterProvider = StateProvider<bool?>((ref) => true);

/// Search query string for teachers
final teacherSearchQueryProvider = StateProvider<String>((ref) => '');

class TeachersNotifier extends AsyncNotifier<List<TeacherModel>> {
  @override
  FutureOr<List<TeacherModel>> build() async {
    final repository = ref.watch(teachersRepositoryProvider);
    final activeFilter = ref.watch(teacherActiveFilterProvider);
    final searchQuery = ref.watch(teacherSearchQueryProvider);

    return repository.fetchTeachers(
      isActive: activeFilter,
      searchQuery: searchQuery,
    );
  }

  Future<void> refresh() async {
    final previousState = state;
    state = const AsyncLoading<List<TeacherModel>>().copyWithPrevious(
      previousState,
    );
    state = await AsyncValue.guard(() async {
      final repository = ref.read(teachersRepositoryProvider);
      final activeFilter = ref.read(teacherActiveFilterProvider);
      final searchQuery = ref.read(teacherSearchQueryProvider);
      return repository.fetchTeachers(
        isActive: activeFilter,
        searchQuery: searchQuery,
      );
    });
  }

  Future<Map<String, dynamic>> createTeacher({
    required String username,
    required String fullName,
    String? phone,
    String? tempPassword,
  }) async {
    final repository = ref.read(teachersRepositoryProvider);
    final result = await repository.createTeacher(
      username: username,
      fullName: fullName,
      phone: phone,
      tempPassword: tempPassword,
    );
    await refresh();
    return result;
  }

  Future<void> updateTeacherProfile({
    required String id,
    required String fullName,
    String? phone,
  }) async {
    final repository = ref.read(teachersRepositoryProvider);
    await repository.updateTeacherProfile(
      id: id,
      fullName: fullName,
      phone: phone,
    );
    await refresh();
  }

  Future<void> toggleTeacherActive({
    required String id,
    required bool isActive,
  }) async {
    final repository = ref.read(teachersRepositoryProvider);
    await repository.toggleTeacherActive(id: id, isActive: isActive);
    await refresh();
    ref.invalidate(classesNotifierProvider);
    ref.invalidate(teacherAssignedClassesProvider);
  }

  Future<String> resetTeacherPassword({
    required String id,
    String? newTempPassword,
  }) async {
    final repository = ref.read(teachersRepositoryProvider);
    final tempPass = await repository.resetTeacherPassword(
      id: id,
      newTempPassword: newTempPassword,
    );
    await refresh();
    return tempPass;
  }

  Future<void> assignTeacherClasses({
    required String teacherId,
    required List<String> classIds,
  }) async {
    final repository = ref.read(teachersRepositoryProvider);
    await repository.assignTeacherClasses(
      teacherId: teacherId,
      classIds: classIds,
    );
    await refresh();
    ref.invalidate(classesNotifierProvider);
    ref.invalidate(teacherAssignedClassesProvider);
  }
}

final teachersNotifierProvider =
    AsyncNotifierProvider<TeachersNotifier, List<TeacherModel>>(
      TeachersNotifier.new,
    );
