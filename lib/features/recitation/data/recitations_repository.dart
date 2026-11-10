import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/core/supabase/supabase_client.dart';
import 'package:itqan/features/recitation/domain/models/recitation_kind.dart';
import 'package:itqan/features/recitation/domain/models/recitation_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class RecitationsRepository {
  Future<List<RecitationModel>> fetchRecitations({
    String? studentId,
    String? classId,
    DateTime? date,
    int? session,
    int? limit,
  });

  Future<RecitationModel?> fetchRecitationById(String id);

  Future<RecitationModel?> fetchStudentLastRecitation(
    String studentId, {
    RecitationKind? kind,
  });

  Future<int?> fetchStudentLastNewAyahId(String studentId);

  Future<int> fetchEditWindowDays();

  Future<RecitationModel> createRecitation(RecitationModel recitation);

  Future<RecitationModel> updateRecitation(RecitationModel recitation);

  Future<void> deleteRecitation(String id);
}

class SupabaseRecitationsRepository implements RecitationsRepository {
  final SupabaseClient _client;

  SupabaseRecitationsRepository(this._client);

  static const String _selectQuery = '''
    id,
    student_id,
    class_id,
    session_date,
    session,
    kind,
    from_ayah_id,
    to_ayah_id,
    grade_code,
    mistakes,
    hesitations,
    note,
    recorded_by,
    created_at,
    updated_at,
    students(full_name)
  ''';

  @override
  Future<List<RecitationModel>> fetchRecitations({
    String? studentId,
    String? classId,
    DateTime? date,
    int? session,
    int? limit,
  }) async {
    try {
      var query = _client.from('recitations').select(_selectQuery);

      if (studentId != null) {
        query = query.eq('student_id', studentId);
      }
      if (classId != null) {
        query = query.eq('class_id', classId);
      }
      if (date != null) {
        final dateStr =
            '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
        query = query.eq('session_date', dateStr);
      }
      if (session != null) {
        query = query.eq('session', session);
      }

      final res = await query
          .order('session_date', ascending: false)
          .order('created_at', ascending: false)
          .limit(limit ?? 100);

      return (res as List<dynamic>)
          .map((item) => RecitationModel.fromMap(item as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('فشل استرجاع سجلات التسميع');
    }
  }

  @override
  Future<RecitationModel?> fetchRecitationById(String id) async {
    try {
      final res = await _client
          .from('recitations')
          .select(_selectQuery)
          .eq('id', id)
          .maybeSingle();

      if (res == null) return null;
      return RecitationModel.fromMap(res);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<RecitationModel?> fetchStudentLastRecitation(
    String studentId, {
    RecitationKind? kind,
  }) async {
    try {
      var query = _client
          .from('recitations')
          .select(_selectQuery)
          .eq('student_id', studentId);

      if (kind != null) {
        query = query.eq('kind', kind.code);
      }

      final res = await query
          .order('session_date', ascending: false)
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();

      if (res == null) return null;
      return RecitationModel.fromMap(res);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<int?> fetchStudentLastNewAyahId(String studentId) async {
    try {
      final res = await _client
          .from('student_progress')
          .select('last_new_ayah_id')
          .eq('student_id', studentId)
          .maybeSingle();

      if (res != null && res['last_new_ayah_id'] != null) {
        return (res['last_new_ayah_id'] as num).toInt();
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  @override
  Future<int> fetchEditWindowDays() async {
    try {
      final res = await _client
          .from('school_settings')
          .select('edit_window_days')
          .eq('id', 1)
          .maybeSingle();

      if (res != null && res['edit_window_days'] != null) {
        return (res['edit_window_days'] as num).toInt();
      }
      return 3;
    } catch (_) {
      return 3;
    }
  }

  @override
  Future<RecitationModel> createRecitation(RecitationModel recitation) async {
    try {
      final currentUserId = _client.auth.currentUser?.id;
      final payload = recitation.toMap(actorId: currentUserId);

      final res = await _client
          .from('recitations')
          .insert(payload)
          .select(_selectQuery)
          .single();

      return RecitationModel.fromMap(res);
    } on PostgrestException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('فشل تسجيل التسميع');
    }
  }

  @override
  Future<RecitationModel> updateRecitation(RecitationModel recitation) async {
    try {
      final currentUserId = _client.auth.currentUser?.id;
      final payload = recitation.toMap(actorId: currentUserId);

      final res = await _client
          .from('recitations')
          .update(payload)
          .eq('id', recitation.id)
          .select(_selectQuery)
          .single();

      return RecitationModel.fromMap(res);
    } on PostgrestException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('فشل تحديث سجل التسميع');
    }
  }

  @override
  Future<void> deleteRecitation(String id) async {
    try {
      await _client.from('recitations').delete().eq('id', id);
    } on PostgrestException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('فشل حذف سجل التسميع');
    }
  }
}

final recitationsRepositoryProvider = Provider<RecitationsRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return SupabaseRecitationsRepository(client);
});
