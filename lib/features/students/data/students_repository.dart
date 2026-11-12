import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/core/errors/network_exceptions.dart';
import 'package:itqan/core/supabase/supabase_client.dart';
import 'package:itqan/features/students/domain/models/student_model.dart';
import 'package:itqan/features/students/domain/models/student_status.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class StudentsRepository {
  Future<List<StudentModel>> fetchStudents({
    String? classId,
    StudentStatus? status,
    String? searchQuery,
    int? limit,
    int? offset,
  });

  Future<StudentModel> createStudent(StudentModel student);

  Future<StudentModel> updateStudent(StudentModel student);

  Future<void> updateStudentStatus(String id, StudentStatus newStatus);

  Future<void> moveStudent({
    required String studentId,
    required String targetClassId,
  });

  Future<int> bulkMoveStudents({
    required List<String> studentIds,
    required String targetClassId,
  });

  Future<int> bulkImportStudents(List<Map<String, dynamic>> studentsData);

  Future<List<StudentModel>> fetchPendingStudents();

  Future<void> approveStudentRegistration({
    required String studentId,
    required String action,
  });
}

class SupabaseStudentsRepository implements StudentsRepository {
  final SupabaseClient _client;

  SupabaseStudentsRepository(this._client);

  static const String _selectQuery = '''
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
  ''';

  @override
  Future<List<StudentModel>> fetchStudents({
    String? classId,
    StudentStatus? status,
    String? searchQuery,
    int? limit,
    int? offset,
  }) async {
    try {
      var query = _client.from('students').select(_selectQuery);

      if (classId != null && classId.isNotEmpty) {
        if (classId == 'unassigned') {
          query = query.isFilter('class_id', null);
        } else {
          query = query.eq('class_id', classId);
        }
      }

      if (status != null) {
        query = query.eq('status', status.value);
      }

      if (searchQuery != null && searchQuery.trim().isNotEmpty) {
        final term = searchQuery.trim();
        final isNum = int.tryParse(term) != null;
        if (isNum) {
          query = query.or(
            'full_name.ilike.%$term%,student_no.eq.$term,guardian_name.ilike.%$term%',
          );
        } else {
          query = query.or(
            'full_name.ilike.%$term%,guardian_name.ilike.%$term%',
          );
        }
      }

      var orderedQuery = query.order('student_no', ascending: true);

      if (limit != null && offset != null) {
        orderedQuery = orderedQuery.range(offset, offset + limit - 1);
      }

      final response = await orderedQuery;
      final rawList = response as List<dynamic>;

      return rawList
          .map((item) => StudentModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw Exception(NetworkErrorMapper.toArabicMessage(e));
    } catch (e) {
      throw Exception('فشل جلب قائمة الطلبة. يرجى التحقق من الاتصال.');
    }
  }

  @override
  Future<StudentModel> createStudent(StudentModel student) async {
    try {
      final data = student.toMap();
      final response = await _client
          .from('students')
          .insert(data)
          .select(_selectQuery)
          .single();

      return StudentModel.fromJson(response);
    } on PostgrestException catch (e) {
      throw Exception(NetworkErrorMapper.toArabicMessage(e));
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('فشل تسجيل الطالب');
    }
  }

  @override
  Future<StudentModel> updateStudent(StudentModel student) async {
    try {
      final data = student.toMap();
      final response = await _client
          .from('students')
          .update(data)
          .eq('id', student.id)
          .select(_selectQuery)
          .single();

      return StudentModel.fromJson(response);
    } on PostgrestException catch (e) {
      throw Exception(NetworkErrorMapper.toArabicMessage(e));
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('فشل تحديث بيانات الطالب');
    }
  }

  @override
  Future<void> updateStudentStatus(String id, StudentStatus newStatus) async {
    try {
      await _client
          .from('students')
          .update({'status': newStatus.value})
          .eq('id', id);
    } on PostgrestException catch (e) {
      throw Exception(NetworkErrorMapper.toArabicMessage(e));
    } catch (e) {
      throw Exception('فشل تعديل حالة الطالب');
    }
  }

  @override
  Future<void> moveStudent({
    required String studentId,
    required String targetClassId,
  }) async {
    try {
      await _client
          .from('students')
          .update({'class_id': targetClassId})
          .eq('id', studentId);
    } on PostgrestException catch (e) {
      throw Exception(NetworkErrorMapper.toArabicMessage(e));
    } catch (e) {
      throw Exception('فشل نقل الطالب إلى الطبقة المستهدفة');
    }
  }

  @override
  Future<int> bulkMoveStudents({
    required List<String> studentIds,
    required String targetClassId,
  }) async {
    if (studentIds.isEmpty) return 0;
    try {
      final res = await _client
          .from('students')
          .update({'class_id': targetClassId})
          .inFilter('id', studentIds)
          .select('id');
      return (res as List<dynamic>).length;
    } on PostgrestException catch (e) {
      throw Exception(NetworkErrorMapper.toArabicMessage(e));
    } catch (e) {
      throw Exception('فشل نقل الطلبة المحددين');
    }
  }

  @override
  Future<int> bulkImportStudents(
    List<Map<String, dynamic>> studentsData,
  ) async {
    if (studentsData.isEmpty) return 0;
    try {
      final res = await _client
          .from('students')
          .insert(studentsData)
          .select('id');
      return (res as List<dynamic>).length;
    } on PostgrestException catch (e) {
      throw Exception(NetworkErrorMapper.toArabicMessage(e));
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('فشل استيراد بيانات الطلبة');
    }
  }

  @override
  Future<List<StudentModel>> fetchPendingStudents() async {
    try {
      final response = await _client
          .from('students')
          .select(_selectQuery)
          .eq('status', StudentStatus.pendingApproval.value)
          .order('created_at', ascending: false);

      final rawList = response as List<dynamic>;
      return rawList
          .map((item) => StudentModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw Exception(NetworkErrorMapper.toArabicMessage(e));
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('فشل جلب طلبات تسجيل الطلبة المعلقة');
    }
  }

  @override
  Future<void> approveStudentRegistration({
    required String studentId,
    required String action,
  }) async {
    try {
      await _client.rpc(
        'approve_student_registration',
        params: {'p_student_id': studentId, 'p_action': action},
      );
    } on PostgrestException catch (e) {
      throw Exception(NetworkErrorMapper.toArabicMessage(e));
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('فشل معالجة طلب تسجيل التلميذ');
    }
  }
}

final studentsRepositoryProvider = Provider<StudentsRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return SupabaseStudentsRepository(client);
});
