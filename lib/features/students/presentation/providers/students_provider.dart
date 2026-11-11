import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/features/students/data/students_repository.dart';
import 'package:itqan/features/students/domain/models/student_model.dart';
import 'package:itqan/features/students/domain/models/student_status.dart';

/// Class filter for students: null = all, 'unassigned' = without class, uuid = specific class
final studentClassFilterProvider = StateProvider<String?>((ref) => null);

/// Status filter for students: null = all, or specific StudentStatus
final studentStatusFilterProvider = StateProvider<StudentStatus?>(
  (ref) => StudentStatus.active,
);

/// Search query string for students
final studentSearchQueryProvider = StateProvider<String>((ref) => '');

/// Set of selected student IDs for bulk operations
final selectedStudentIdsProvider = StateProvider<Set<String>>((ref) => {});

/// Pagination indicators for students list
final studentsHasMoreProvider = StateProvider<bool>((ref) => true);
final studentsLoadingMoreProvider = StateProvider<bool>((ref) => false);

class StudentsNotifier extends AsyncNotifier<List<StudentModel>> {
  static const int pageSize = 25;

  @override
  FutureOr<List<StudentModel>> build() async {
    final repository = ref.watch(studentsRepositoryProvider);
    final classFilter = ref.watch(studentClassFilterProvider);
    final statusFilter = ref.watch(studentStatusFilterProvider);
    final searchQuery = ref.watch(studentSearchQueryProvider);

    final initialList = await repository.fetchStudents(
      classId: classFilter,
      status: statusFilter,
      searchQuery: searchQuery,
      limit: pageSize,
      offset: 0,
    );

    Future.microtask(() {
      ref.read(studentsHasMoreProvider.notifier).state =
          initialList.length == pageSize;
      ref.read(studentsLoadingMoreProvider.notifier).state = false;
    });

    return initialList;
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    final hasMore = ref.read(studentsHasMoreProvider);
    final isLoadingMore = ref.read(studentsLoadingMoreProvider);

    if (current == null || !hasMore || isLoadingMore) return;

    ref.read(studentsLoadingMoreProvider.notifier).state = true;

    try {
      final repository = ref.read(studentsRepositoryProvider);
      final classFilter = ref.read(studentClassFilterProvider);
      final statusFilter = ref.read(studentStatusFilterProvider);
      final searchQuery = ref.read(studentSearchQueryProvider);

      final nextList = await repository.fetchStudents(
        classId: classFilter,
        status: statusFilter,
        searchQuery: searchQuery,
        limit: pageSize,
        offset: current.length,
      );

      ref.read(studentsHasMoreProvider.notifier).state =
          nextList.length == pageSize;
      state = AsyncData([...current, ...nextList]);
    } catch (_) {
      // Ignore error to keep existing data
    } finally {
      ref.read(studentsLoadingMoreProvider.notifier).state = false;
    }
  }

  Future<void> refresh() async {
    final previousState = state;
    state = const AsyncLoading<List<StudentModel>>().copyWithPrevious(
      previousState,
    );
    final result = await AsyncValue.guard(() async {
      final repository = ref.read(studentsRepositoryProvider);
      final classFilter = ref.read(studentClassFilterProvider);
      final statusFilter = ref.read(studentStatusFilterProvider);
      final searchQuery = ref.read(studentSearchQueryProvider);

      final list = await repository.fetchStudents(
        classId: classFilter,
        status: statusFilter,
        searchQuery: searchQuery,
        limit: pageSize,
        offset: 0,
      );

      ref.read(studentsHasMoreProvider.notifier).state =
          list.length == pageSize;
      ref.read(studentsLoadingMoreProvider.notifier).state = false;
      return list;
    });

    if (result.hasError && previousState.hasValue) {
      state = AsyncData(previousState.requireValue);
    } else {
      state = result;
    }
  }

  Future<StudentModel> createStudent(StudentModel student) async {
    final repository = ref.read(studentsRepositoryProvider);
    final created = await repository.createStudent(student);
    await refresh();
    return created;
  }

  Future<StudentModel> updateStudent(StudentModel student) async {
    final repository = ref.read(studentsRepositoryProvider);
    final updated = await repository.updateStudent(student);
    await refresh();
    return updated;
  }

  Future<void> updateStatus(String id, StudentStatus newStatus) async {
    final repository = ref.read(studentsRepositoryProvider);
    await repository.updateStudentStatus(id, newStatus);
    await refresh();
  }

  Future<void> moveStudent({
    required String studentId,
    required String targetClassId,
  }) async {
    final repository = ref.read(studentsRepositoryProvider);
    await repository.moveStudent(
      studentId: studentId,
      targetClassId: targetClassId,
    );
    await refresh();
  }

  Future<int> bulkMoveStudents({
    required List<String> studentIds,
    required String targetClassId,
  }) async {
    final repository = ref.read(studentsRepositoryProvider);
    final count = await repository.bulkMoveStudents(
      studentIds: studentIds,
      targetClassId: targetClassId,
    );
    ref.read(selectedStudentIdsProvider.notifier).state = {};
    await refresh();
    return count;
  }

  void toggleSelectStudent(String id) {
    final current = Set<String>.from(ref.read(selectedStudentIdsProvider));
    if (current.contains(id)) {
      current.remove(id);
    } else {
      current.add(id);
    }
    ref.read(selectedStudentIdsProvider.notifier).state = current;
  }

  void selectAllStudents(List<StudentModel> students) {
    ref.read(selectedStudentIdsProvider.notifier).state = students
        .map((s) => s.id)
        .toSet();
  }

  void clearSelection() {
    ref.read(selectedStudentIdsProvider.notifier).state = {};
  }
}

final studentsNotifierProvider =
    AsyncNotifierProvider<StudentsNotifier, List<StudentModel>>(
      StudentsNotifier.new,
    );

class PendingStudentsNotifier
    extends AutoDisposeAsyncNotifier<List<StudentModel>> {
  @override
  FutureOr<List<StudentModel>> build() async {
    final repo = ref.watch(studentsRepositoryProvider);
    return repo.fetchPendingStudents();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => ref.read(studentsRepositoryProvider).fetchPendingStudents(),
    );
  }

  Future<void> approveStudent(String studentId) async {
    await ref
        .read(studentsRepositoryProvider)
        .approveStudentRegistration(studentId: studentId, action: 'approve');
    await refresh();
    ref.invalidate(studentsNotifierProvider);
  }

  Future<void> rejectStudent(String studentId) async {
    await ref
        .read(studentsRepositoryProvider)
        .approveStudentRegistration(studentId: studentId, action: 'reject');
    await refresh();
    ref.invalidate(studentsNotifierProvider);
  }
}

final pendingStudentsProvider =
    AutoDisposeAsyncNotifierProvider<
      PendingStudentsNotifier,
      List<StudentModel>
    >(PendingStudentsNotifier.new);
