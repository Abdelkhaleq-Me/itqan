import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/core/supabase/supabase_client.dart';
import 'package:itqan/features/teachers/domain/models/teacher_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class TeachersRepository {
  Future<List<TeacherModel>> fetchTeachers({
    bool? isActive,
    String? searchQuery,
  });

  Future<Map<String, dynamic>> createTeacher({
    required String username,
    required String fullName,
    String? phone,
    String? tempPassword,
  });

  Future<void> updateTeacherProfile({
    required String id,
    required String fullName,
    String? phone,
  });

  Future<void> toggleTeacherActive({
    required String id,
    required bool isActive,
  });

  Future<String> resetTeacherPassword({
    required String id,
    String? newTempPassword,
  });

  Future<void> assignTeacherClasses({
    required String teacherId,
    required List<String> classIds,
  });
}

class SupabaseTeachersRepository implements TeachersRepository {
  final SupabaseClient _client;

  SupabaseTeachersRepository(this._client);

  static const String _selectQuery = '''
    id,
    full_name,
    username,
    phone,
    avatar_url,
    bio,
    whatsapp,
    is_active,
    must_change_password,
    created_at,
    class_teachers(class_id, classes(name))
  ''';

  @override
  Future<List<TeacherModel>> fetchTeachers({
    bool? isActive,
    String? searchQuery,
  }) async {
    try {
      var query = _client
          .from('profiles')
          .select(_selectQuery)
          .eq('role', 'teacher');

      if (isActive != null) {
        query = query.eq('is_active', isActive);
      }

      if (searchQuery != null && searchQuery.trim().isNotEmpty) {
        final sanitized = searchQuery
            .trim()
            .replaceAll(RegExp(r'[,().*%_\\]'), ' ')
            .trim();
        if (sanitized.isNotEmpty) {
          query = query.or(
            'full_name.ilike.%$sanitized%,username.ilike.%$sanitized%',
          );
        }
      }

      final response = await query.order('created_at', ascending: true);
      final rawList = response as List<dynamic>;

      return rawList
          .map((item) => TeacherModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw Exception(e.message);
    } catch (_) {
      throw Exception('فشل جلب قائمة المعلمين. يرجى التحقق من الاتصال.');
    }
  }

  @override
  Future<Map<String, dynamic>> createTeacher({
    required String username,
    required String fullName,
    String? phone,
    String? tempPassword,
  }) async {
    try {
      final res = await _client.functions.invoke(
        'admin-create-user',
        body: {
          'username': username.trim().toLowerCase(),
          'full_name': fullName.trim(),
          'role': 'teacher',
          if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
          if (tempPassword != null && tempPassword.trim().isNotEmpty)
            'temp_password': tempPassword.trim(),
        },
      );

      final data = res.data;
      if (data is Map<String, dynamic>) {
        if (res.status >= 400 || data.containsKey('error')) {
          throw Exception(data['error']?.toString() ?? 'فشل إنشاء حساب المعلم');
        }
        return data;
      }
      throw Exception('فشل إنشاء حساب المعلم');
    } on FunctionException catch (e) {
      final details = e.details;
      if (details is Map && details['error'] != null) {
        throw Exception(details['error'].toString());
      }
      throw Exception(e.reasonPhrase ?? 'فشل الاتصال بخدمة إنشاء الحسابات');
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('حدث خطأ أثناء إنشاء حساب المعلم');
    }
  }

  @override
  Future<void> updateTeacherProfile({
    required String id,
    required String fullName,
    String? phone,
  }) async {
    try {
      await _client
          .from('profiles')
          .update({'full_name': fullName.trim(), 'phone': phone?.trim()})
          .eq('id', id);
    } on PostgrestException {
      rethrow;
    } catch (_) {
      throw Exception('فشل تحديث بيانات المعلم');
    }
  }

  @override
  Future<void> toggleTeacherActive({
    required String id,
    required bool isActive,
  }) async {
    try {
      final res = await _client.functions.invoke(
        'admin-set-active',
        body: {'user_id': id, 'is_active': isActive},
      );

      final data = res.data;
      if (data is Map<String, dynamic>) {
        if (res.status >= 400 || data.containsKey('error')) {
          throw Exception(data['error']?.toString() ?? 'فشل تعديل حالة الحساب');
        }
      }
    } on FunctionException catch (e) {
      final details = e.details;
      if (details is Map && details['error'] != null) {
        throw Exception(details['error'].toString());
      }
      throw Exception(e.reasonPhrase ?? 'فشل الاتصال بخدمة تعديل الحالة');
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('حدث خطأ أثناء تعديل حالة حساب المعلم');
    }
  }

  @override
  Future<String> resetTeacherPassword({
    required String id,
    String? newTempPassword,
  }) async {
    try {
      final res = await _client.functions.invoke(
        'admin-reset-password',
        body: {
          'user_id': id,
          if (newTempPassword != null && newTempPassword.trim().isNotEmpty)
            'new_temp_password': newTempPassword.trim(),
        },
      );

      final data = res.data;
      if (data is Map<String, dynamic>) {
        if (res.status >= 400 || data.containsKey('error')) {
          throw Exception(
            data['error']?.toString() ?? 'فشل إعادة تعيين كلمة السر',
          );
        }
        return data['temp_password']?.toString() ?? '';
      }
      throw Exception('فشل إعادة تعيين كلمة السر');
    } on FunctionException catch (e) {
      final details = e.details;
      if (details is Map && details['error'] != null) {
        throw Exception(details['error'].toString());
      }
      throw Exception(
        e.reasonPhrase ?? 'فشل الاتصال بخدمة إعادة تعيين كلمة السر',
      );
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('حدث خطأ أثناء إعادة تعيين كلمة السر');
    }
  }

  @override
  Future<void> assignTeacherClasses({
    required String teacherId,
    required List<String> classIds,
  }) async {
    // 1. Client-side sanity check (deduplicated)
    if (classIds.toSet().length > 2) {
      throw Exception('لا يمكن للمعلم أن يتولى أكثر من طبقتين في نفس الوقت');
    }

    try {
      await _client.rpc(
        'assign_teacher_classes',
        params: {
          'p_teacher_id': teacherId,
          'p_class_ids': classIds.toSet().toList(),
        },
      );
    } on PostgrestException catch (e) {
      // Show exact Arabic error from DB trigger or RPC
      if (e.message.contains('لا يمكن للمعلم أن يتولى أكثر من طبقتين')) {
        throw Exception('لا يمكن للمعلم أن يتولى أكثر من طبقتين في نفس الوقت');
      }
      rethrow;
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('فشل تعيين الطبقات للمعلم');
    }
  }
}

final teachersRepositoryProvider = Provider<TeachersRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return SupabaseTeachersRepository(client);
});
