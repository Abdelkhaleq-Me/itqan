import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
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
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(classesRepositoryProvider);
      final activeFilter = ref.read(classActiveFilterProvider);
      final searchQuery = ref.read(classSearchQueryProvider);
      return repository.fetchClasses(
        isActive: activeFilter,
        searchQuery: searchQuery,
      );
    });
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
