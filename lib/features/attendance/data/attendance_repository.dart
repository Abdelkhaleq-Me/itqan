import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/core/supabase/supabase_client.dart';
import 'package:itqan/core/utils/date_period_helper.dart';
import 'package:itqan/features/attendance/domain/models/attendance_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class AttendanceRepository {
  Future<List<AttendanceModel>> fetchClassAttendance({
    String? classId,
    required DateTime date,
    int session = 1,
  });

  Future<int> fetchEditWindowDays();

  Future<void> batchUpsertAttendance(List<AttendanceModel> records);

  Future<void> deleteAttendance(String id);
}

class SupabaseAttendanceRepository implements AttendanceRepository {
  final SupabaseClient _client;

  SupabaseAttendanceRepository(this._client);

  static const String _selectQuery = '''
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
    students(full_name, student_no)
  ''';

  @override
  Future<List<AttendanceModel>> fetchClassAttendance({
    String? classId,
    required DateTime date,
    int session = 1,
  }) async {
    try {
      final dateStr =
          '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

      var query = _client
          .from('attendance')
          .select(_selectQuery)
          .eq('session_date', dateStr)
          .eq('session', session);

      if (classId != null && classId.isNotEmpty) {
        query = query.eq('class_id', classId);
      }

      final res = await query;

      return (res as List<dynamic>)
          .map((item) => AttendanceModel.fromMap(item as Map<String, dynamic>))
          .toList();
    } on PostgrestException {
      rethrow;
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('فشل استرجاع سجلات الحضور');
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
      return 3; // Default 3 days as specified in SPEC.md
    }
  }

  @override
  Future<void> batchUpsertAttendance(List<AttendanceModel> records) async {
    if (records.isEmpty) return;

    final today = DatePeriodHelper.schoolToday();
    for (final r in records) {
      final targetDate = DateTime(
        r.sessionDate.year,
        r.sessionDate.month,
        r.sessionDate.day,
      );
      if (targetDate.isAfter(today)) {
        throw Exception('لا يمكن تسجيل أو تقييم الحضور لتاريخ في المستقبل');
      }
    }

    try {
      final payload = records.map((r) {
        final map = r.toMap();
        map.remove(
          'id',
        ); // Ensure uniform keys across all objects in batch upsert
        return map;
      }).toList();

      // One batch upsert on unique(student_id, session_date, session)
      await _client
          .from('attendance')
          .upsert(payload, onConflict: 'student_id,session_date,session');
    } on PostgrestException {
      rethrow;
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('فشل حفظ سجل الحضور');
    }
  }

  @override
  Future<void> deleteAttendance(String id) async {
    try {
      await _client.from('attendance').delete().eq('id', id);
    } on PostgrestException {
      rethrow;
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('فشل حذف سجل الحضور');
    }
  }
}

/// Pure helper function to verify if editing is within the allowed window.
bool isAttendanceEditable({
  required DateTime sessionDate,
  required bool isAdmin,
  required int editWindowDays,
  DateTime? now,
}) {
  final currentDate = now ?? DatePeriodHelper.schoolToday();
  final today = DateTime(currentDate.year, currentDate.month, currentDate.day);
  final targetDate = DateTime(
    sessionDate.year,
    sessionDate.month,
    sessionDate.day,
  );

  // Future dates are rejected by the database trigger for everyone
  if (targetDate.isAfter(today)) return false;

  if (isAdmin) return true;

  final diffDays = today.difference(targetDate).inDays;

  // Teachers can only edit within edit_window_days up to current day
  // (session_date >= current_date - edit_window_days)
  return diffDays >= 0 && diffDays <= editWindowDays;
}

final attendanceRepositoryProvider = Provider<AttendanceRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return SupabaseAttendanceRepository(client);
});
