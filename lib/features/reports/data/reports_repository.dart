import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/core/errors/network_exceptions.dart';
import 'package:itqan/core/supabase/supabase_client.dart';
import 'package:itqan/core/utils/date_period_helper.dart';
import 'package:itqan/features/reports/domain/models/attendance_matrix_model.dart';
import 'package:itqan/features/reports/domain/models/period_summary_model.dart';
import 'package:itqan/features/reports/domain/models/teacher_activity_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class ReportsRepository {
  Future<PeriodSummaryModel> fetchPeriodSummary({
    required DateTime fromDate,
    required DateTime toDate,
    String? classId,
    String? studentId,
  });

  Future<AttendanceMatrixModel> fetchAttendanceMatrix({
    String? classId,
    required DateTime fromDate,
    required DateTime toDate,
  });

  Future<List<TeacherActivityModel>> fetchTeachersActivity({
    required DateTime fromDate,
    required DateTime toDate,
  });

  Future<int> fetchSchoolWeekStart();
  Future<List<int>> fetchSchoolDays();
}

class SupabaseReportsRepository implements ReportsRepository {
  final SupabaseClient _client;

  SupabaseReportsRepository(this._client);

  @override
  Future<PeriodSummaryModel> fetchPeriodSummary({
    required DateTime fromDate,
    required DateTime toDate,
    String? classId,
    String? studentId,
  }) async {
    try {
      final res = await _client.rpc(
        'rpt_period_summary',
        params: {
          'p_from_date': DatePeriodHelper.toIsoDate(fromDate),
          'p_to_date': DatePeriodHelper.toIsoDate(toDate),
          if (classId != null && classId.isNotEmpty) 'p_class_id': classId,
          if (studentId != null && studentId.isNotEmpty)
            'p_student_id': studentId,
        },
      );

      return PeriodSummaryModel.fromJson(res as Map<String, dynamic>);
    } on PostgrestException catch (e) {
      throw Exception(NetworkErrorMapper.toArabicMessage(e));
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('فشل جلب تقرير الفترة');
    }
  }

  @override
  Future<AttendanceMatrixModel> fetchAttendanceMatrix({
    String? classId,
    required DateTime fromDate,
    required DateTime toDate,
  }) async {
    try {
      final res = await _client.rpc(
        'rpt_attendance_matrix',
        params: {
          'p_class_id': (classId != null && classId.isNotEmpty)
              ? classId
              : null,
          'p_from_date': DatePeriodHelper.toIsoDate(fromDate),
          'p_to_date': DatePeriodHelper.toIsoDate(toDate),
        },
      );

      return AttendanceMatrixModel.fromJson(res as Map<String, dynamic>);
    } on PostgrestException catch (e) {
      throw Exception(NetworkErrorMapper.toArabicMessage(e));
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('فشل جلب جدول حضور الطبقة');
    }
  }

  @override
  Future<List<TeacherActivityModel>> fetchTeachersActivity({
    required DateTime fromDate,
    required DateTime toDate,
  }) async {
    try {
      final res = await _client.rpc(
        'rpt_teachers_activity',
        params: {
          'p_from': DatePeriodHelper.toIsoDate(fromDate),
          'p_to': DatePeriodHelper.toIsoDate(toDate),
        },
      );

      final list = res as List<dynamic>;
      return list
          .map(
            (item) =>
                TeacherActivityModel.fromMap(item as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      throw Exception('فشل استرجاع تقرير نشاط المعلمين: $e');
    }
  }

  @override
  Future<List<int>> fetchSchoolDays() async {
    try {
      final res = await _client
          .from('school_settings')
          .select('school_days')
          .eq('id', 1)
          .maybeSingle();

      if (res != null && res['school_days'] is List) {
        return (res['school_days'] as List)
            .map((e) => (e as num).toInt())
            .toList();
      }
      return [6, 0, 1, 2, 3];
    } catch (_) {
      return [6, 0, 1, 2, 3];
    }
  }

  @override
  Future<int> fetchSchoolWeekStart() async {
    try {
      final res = await _client
          .from('school_settings')
          .select('week_start')
          .eq('id', 1)
          .maybeSingle();

      return (res?['week_start'] as num?)?.toInt() ?? 6;
    } catch (_) {
      return 6; // Default Saturday
    }
  }
}

final reportsRepositoryProvider = Provider<ReportsRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return SupabaseReportsRepository(client);
});
