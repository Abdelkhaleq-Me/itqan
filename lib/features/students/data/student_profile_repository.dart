import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/core/supabase/supabase_client.dart';
import 'package:itqan/features/attendance/domain/models/attendance_model.dart';
import 'package:itqan/features/recitation/domain/models/recitation_model.dart';
import 'package:itqan/features/students/domain/models/student_history_model.dart';
import 'package:itqan/features/students/domain/models/student_model.dart';
import 'package:itqan/features/students/domain/models/student_note_model.dart';
import 'package:itqan/features/students/domain/models/student_progress_model.dart';
import 'package:itqan/features/students/domain/models/student_quality_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class StudentProfileRepository {
  Future<StudentModel?> fetchStudentById(String studentId);
  Future<StudentProgressModel?> fetchStudentProgress(String studentId);
  Future<StudentQualityModel> fetchStudentQuality(
    String studentId, {
    int weeks = 12,
    int? days,
  });
  Future<List<StudentHistoryModel>> fetchStudentClassHistory(String studentId);
  Future<List<StudentNoteModel>> fetchStudentNotes(String studentId);
  Future<StudentNoteModel> createStudentNote(String studentId, String body);
  Future<List<AttendanceModel>> fetchStudentAttendance(
    String studentId, {
    int limit = 50,
  });
  Future<List<RecitationModel>> fetchStudentRecitations(
    String studentId, {
    int limit = 50,
  });
  Future<List<(int, int)>> fetchStudentMemorizedRanges(String studentId);
  Future<int> promoteStudents(List<String> studentIds, String targetClassId);
}

class SupabaseStudentProfileRepository implements StudentProfileRepository {
  final SupabaseClient _client;

  SupabaseStudentProfileRepository(this._client);

  @override
  Future<StudentModel?> fetchStudentById(String studentId) async {
    try {
      final res = await _client
          .from('students')
          .select('''
            id,
            student_no,
            full_name,
            birth_date,
            guardian_name,
            guardian_phone,
            class_id,
            status,
            enrolled_on,
            notes,
            created_at,
            classes(id, name)
          ''')
          .eq('id', studentId)
          .maybeSingle();

      if (res == null) return null;
      return StudentModel.fromJson(res);
    } catch (e) {
      throw Exception('فشل جلب بيانات الطالب: $e');
    }
  }

  @override
  Future<StudentProgressModel?> fetchStudentProgress(String studentId) async {
    try {
      final res = await _client
          .from('student_progress')
          .select()
          .eq('student_id', studentId)
          .maybeSingle();

      if (res == null) return null;
      return StudentProgressModel.fromJson(res);
    } catch (e) {
      throw Exception('فشل جلب إنجاز حفظ الطالب: $e');
    }
  }

  @override
  Future<StudentQualityModel> fetchStudentQuality(
    String studentId, {
    int weeks = 12,
    int? days,
  }) async {
    try {
      final params = <String, dynamic>{
        'p_student_id': studentId,
        'p_weeks': weeks,
      };
      if (days != null) {
        params['p_days'] = days;
      }

      final res = await _client.rpc('student_quality', params: params);

      return StudentQualityModel.fromJson(res as Map<String, dynamic>);
    } catch (e) {
      throw Exception('فشل جلب إحصائيات الجودة للطالب: $e');
    }
  }

  @override
  Future<List<StudentHistoryModel>> fetchStudentClassHistory(
    String studentId,
  ) async {
    try {
      final res = await _client
          .from('student_class_history')
          .select('''
            id,
            student_id,
            from_class_id,
            to_class_id,
            moved_at,
            from_class:classes!from_class_id(name),
            to_class:classes!to_class_id(name),
            profiles:profiles!moved_by(full_name)
          ''')
          .eq('student_id', studentId)
          .order('moved_at', ascending: false);

      final list = res as List<dynamic>;
      return list
          .map(
            (item) =>
                StudentHistoryModel.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      throw Exception('فشل جلب سجل تنقل الطالب: $e');
    }
  }

  @override
  Future<List<StudentNoteModel>> fetchStudentNotes(String studentId) async {
    try {
      final res = await _client
          .from('student_notes')
          .select('''
            id,
            student_id,
            author_id,
            body,
            created_at,
            profiles:profiles!author_id(full_name)
          ''')
          .eq('student_id', studentId)
          .order('created_at', ascending: false);

      final list = res as List<dynamic>;
      return list
          .map(
            (item) => StudentNoteModel.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      throw Exception('فشل جلب ملاحظات الطالب: $e');
    }
  }

  @override
  Future<StudentNoteModel> createStudentNote(
    String studentId,
    String body,
  ) async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw Exception('المستخدم غير مسجل الدخول');
    }
    try {
      final res = await _client
          .from('student_notes')
          .insert({
            'student_id': studentId,
            'author_id': user.id,
            'body': body.trim(),
          })
          .select('''
            id,
            student_id,
            author_id,
            body,
            created_at,
            profiles:profiles!author_id(full_name)
          ''')
          .single();

      return StudentNoteModel.fromJson(res);
    } catch (e) {
      throw Exception('فشل إضافة الملاحظة: $e');
    }
  }

  @override
  Future<List<AttendanceModel>> fetchStudentAttendance(
    String studentId, {
    int limit = 50,
  }) async {
    try {
      final res = await _client
          .from('attendance')
          .select('''
            id,
            student_id,
            class_id,
            session_date,
            session,
            status,
            note,
            recorded_by,
            created_at,
            updated_at,
            students(full_name)
          ''')
          .eq('student_id', studentId)
          .order('session_date', ascending: false)
          .limit(limit);

      final list = res as List<dynamic>;
      return list
          .map((item) => AttendanceModel.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('فشل جلب سجل حضور الطالب: $e');
    }
  }

  @override
  Future<List<RecitationModel>> fetchStudentRecitations(
    String studentId, {
    int limit = 50,
  }) async {
    try {
      final res = await _client
          .from('recitations')
          .select('''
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
          ''')
          .eq('student_id', studentId)
          .order('session_date', ascending: false)
          .limit(limit);

      final list = res as List<dynamic>;
      return list
          .map((item) => RecitationModel.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('فشل جلب سجل تسميع الطالب: $e');
    }
  }

  @override
  Future<List<(int, int)>> fetchStudentMemorizedRanges(String studentId) async {
    try {
      final res = await _client.rpc(
        'get_student_memorization_range',
        params: {'p_student_id': studentId},
      );

      final list = res as List<dynamic>? ?? [];
      return list.map((r) {
        final m = r as Map<String, dynamic>;
        return ((m['from'] as num).toInt(), (m['to'] as num).toInt());
      }).toList();
    } on PostgrestException {
      rethrow;
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('تعذر جلب خريطة الحفظ للطالب: $e');
    }
  }

  @override
  Future<int> promoteStudents(
    List<String> studentIds,
    String targetClassId,
  ) async {
    try {
      final res = await _client.rpc(
        'promote_students',
        params: {'p_student_ids': studentIds, 'p_to_class_id': targetClassId},
      );
      return (res as num?)?.toInt() ?? 0;
    } catch (e) {
      throw Exception('فشل ترقية الطلبة: $e');
    }
  }
}

final studentProfileRepositoryProvider = Provider<StudentProfileRepository>((
  ref,
) {
  final client = ref.watch(supabaseClientProvider);
  return SupabaseStudentProfileRepository(client);
});
