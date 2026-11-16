import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/core/supabase/supabase_client.dart';
import 'package:itqan/features/classes/domain/models/class_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class ClassesRepository {
  Future<List<ClassModel>> fetchClasses({bool? isActive, String? searchQuery});

  Future<ClassModel> createClass({
    required String name,
    required int levelOrder,
    String? description,
    int? targetFromAyahId,
    int? targetToAyahId,
  });

  Future<ClassModel> updateClass({
    required String id,
    required String name,
    required int levelOrder,
    String? description,
    int? targetFromAyahId,
    int? targetToAyahId,
    bool? isActive,
  });

  Future<void> toggleClassActive(String id, bool isActive);

  Future<ClassModel?> fetchClassById(String id);
}

class SupabaseClassesRepository implements ClassesRepository {
  final SupabaseClient _client;

  SupabaseClassesRepository(this._client);

  static const String _selectQuery = '''
    id,
    name,
    level_order,
    description,
    target_from_ayah_id,
    target_to_ayah_id,
    is_active,
    created_at,
    students(count),
    class_teachers(teacher_id, profiles(full_name))
  ''';

  @override
  Future<List<ClassModel>> fetchClasses({
    bool? isActive,
    String? searchQuery,
  }) async {
    try {
      var query = _client
          .from('classes')
          .select(_selectQuery)
          .eq('students.status', 'active');

      if (isActive != null) {
        query = query.eq('is_active', isActive);
      }

      if (searchQuery != null && searchQuery.trim().isNotEmpty) {
        query = query.ilike('name', '%${searchQuery.trim()}%');
      }

      final response = await query.order('level_order', ascending: true);
      final rawList = response as List<dynamic>;

      return rawList.map((item) {
        return ClassModel.fromJson(item as Map<String, dynamic>);
      }).toList();
    } on PostgrestException {
      rethrow;
    } catch (_) {
      throw Exception('فشل جلب قائمة الطبقات. يرجى التحقق من الاتصال.');
    }
  }

  @override
  Future<ClassModel> createClass({
    required String name,
    required int levelOrder,
    String? description,
    int? targetFromAyahId,
    int? targetToAyahId,
  }) async {
    try {
      final insertData = {
        'name': name.trim(),
        'level_order': levelOrder,
        if (description != null && description.trim().isNotEmpty)
          'description': description.trim(),
        'target_from_ayah_id': ?targetFromAyahId,
        'target_to_ayah_id': ?targetToAyahId,
        'is_active': true,
      };

      final response = await _client
          .from('classes')
          .insert(insertData)
          .select(_selectQuery)
          .single();

      return ClassModel.fromJson(response);
    } on PostgrestException catch (e) {
      if (e.code == '23505' || e.message.contains('unique')) {
        throw Exception('يوجد بالفعل طبقة بهذا الاسم');
      }
      rethrow;
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('فشل إنشاء الطبقة');
    }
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
    try {
      final updateData = <String, dynamic>{
        'name': name.trim(),
        'level_order': levelOrder,
        'description': description?.trim(),
        'target_from_ayah_id': ?targetFromAyahId,
        'target_to_ayah_id': ?targetToAyahId,
        'is_active': ?isActive,
      };

      final response = await _client
          .from('classes')
          .update(updateData)
          .eq('id', id)
          .select(_selectQuery)
          .single();

      return ClassModel.fromJson(response);
    } on PostgrestException catch (e) {
      if (e.code == '23505' || e.message.contains('unique')) {
        throw Exception('يوجد بالفعل طبقة بهذا الاسم');
      }
      rethrow;
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('فشل تحديث بيانات الطبقة');
    }
  }

  @override
  Future<void> toggleClassActive(String id, bool isActive) async {
    try {
      await _client
          .from('classes')
          .update({'is_active': isActive})
          .eq('id', id);
    } on PostgrestException {
      rethrow;
    } catch (_) {
      throw Exception('فشل تغيير حالة الطبقة');
    }
  }

  @override
  Future<ClassModel?> fetchClassById(String id) async {
    try {
      final response = await _client
          .from('classes')
          .select(_selectQuery)
          .eq('students.status', 'active')
          .eq('id', id)
          .maybeSingle();

      if (response == null) return null;
      return ClassModel.fromJson(response);
    } catch (_) {
      return null;
    }
  }
}

final classesRepositoryProvider = Provider<ClassesRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return SupabaseClassesRepository(client);
});
