import 'dart:convert';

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
        final term = searchQuery.trim();
        query = query.or('full_name.ilike.%$term%,username.ilike.%$term%');
      }

      final response = await query.order('created_at', ascending: true);
      final rawList = response as List<dynamic>;

      return rawList
          .map((item) => TeacherModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      throw Exception('فشل جلب قائمة المعلمين. يرجى التحقق من الاتصال.');
    }
  }

  Map<String, dynamic> _parseFunctionResponse(
    dynamic raw,
    int status,
    String defaultErrorMessage,
  ) {
    Map<String, dynamic> data;
    if (raw is Map) {
      data = Map<String, dynamic>.from(raw);
    } else if (raw is String && raw.trim().startsWith('{')) {
      try {
        data = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      } catch (_) {
        throw Exception(defaultErrorMessage);
      }
    } else {
      throw Exception(defaultErrorMessage);
    }

    if (status >= 400 || data.containsKey('error')) {
      throw Exception(data['error']?.toString() ?? defaultErrorMessage);
    }
    return data;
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

      return _parseFunctionResponse(
        res.data,
        res.status,
        'فشل إنشاء حساب المعلم',
      );
    } on FunctionException catch (e) {
      final details = e.details;
      if (details is Map && details['error'] != null) {
        throw Exception(details['error'].toString());
      }
      if (details is String && details.isNotEmpty) {
        try {
          final decoded = jsonDecode(details);
          if (decoded is Map && decoded['error'] != null) {
            throw Exception(decoded['error'].toString());
          }
        } catch (_) {
          throw Exception(details);
        }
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
    } on PostgrestException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      if (e is Exception) rethrow;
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

      _parseFunctionResponse(res.data, res.status, 'فشل تعديل حالة الحساب');
    } on FunctionException catch (e) {
      final details = e.details;
      if (details is Map && details['error'] != null) {
        throw Exception(details['error'].toString());
      }
      if (details is String && details.isNotEmpty) {
        try {
          final decoded = jsonDecode(details);
          if (decoded is Map && decoded['error'] != null) {
            throw Exception(decoded['error'].toString());
          }
        } catch (_) {
          throw Exception(details);
        }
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

      final data = _parseFunctionResponse(
        res.data,
        res.status,
        'فشل إعادة تعيين كلمة السر',
      );
      return data['temp_password']?.toString() ?? '';
    } on FunctionException catch (e) {
      final details = e.details;
      if (details is Map && details['error'] != null) {
        throw Exception(details['error'].toString());
      }
      if (details is String && details.isNotEmpty) {
        try {
          final decoded = jsonDecode(details);
          if (decoded is Map && decoded['error'] != null) {
            throw Exception(decoded['error'].toString());
          }
        } catch (_) {
          throw Exception(details);
        }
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
    // 1. Client-side sanity check
    if (classIds.length > 2) {
      throw Exception('لا يمكن للمعلم أن يتولى أكثر من طبقتين في نفس الوقت');
    }

    try {
      // 2. Remove existing class associations for this teacher
      await _client.from('class_teachers').delete().eq('teacher_id', teacherId);

      // 3. Insert newly assigned classes (if any)
      if (classIds.isNotEmpty) {
        final rows = classIds
            .map((cid) => {'teacher_id': teacherId, 'class_id': cid})
            .toList();

        await _client.from('class_teachers').insert(rows);
      }
    } on PostgrestException catch (e) {
      // Show exact Arabic error from DB trigger trg_limit_teacher_classes
      if (e.message.contains('لا يمكن للمعلم أن يتولى أكثر من طبقتين')) {
        throw Exception('لا يمكن للمعلم أن يتولى أكثر من طبقتين في نفس الوقت');
      }
      throw Exception(e.message);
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
