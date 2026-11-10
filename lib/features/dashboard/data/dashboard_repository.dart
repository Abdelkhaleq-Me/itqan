import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/core/supabase/supabase_client.dart';
import 'package:itqan/core/utils/date_period_helper.dart';
import 'package:itqan/features/dashboard/domain/models/dashboard_metrics_model.dart';
import 'package:itqan/features/dashboard/domain/models/student_alert_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class DashboardRepository {
  Future<DashboardMetricsModel> fetchDashboardToday({DateTime? date});
  Future<List<StudentAlertModel>> fetchStudentAlerts({String? classId});
}

class SupabaseDashboardRepository implements DashboardRepository {
  final SupabaseClient _client;

  SupabaseDashboardRepository(this._client);

  @override
  Future<DashboardMetricsModel> fetchDashboardToday({DateTime? date}) async {
    try {
      final res = await _client.rpc(
        'dashboard_today',
        params: {if (date != null) 'p_date': DatePeriodHelper.toIsoDate(date)},
      );

      return DashboardMetricsModel.fromJson(res as Map<String, dynamic>);
    } catch (e) {
      throw Exception('فشل جلب مؤشرات لوحة المتابعة: $e');
    }
  }

  @override
  Future<List<StudentAlertModel>> fetchStudentAlerts({String? classId}) async {
    try {
      final res = await _client.rpc(
        'student_alerts',
        params: {
          if (classId != null && classId.isNotEmpty) 'p_class_id': classId,
        },
      );

      final list = res as List<dynamic>? ?? [];
      return list
          .map((a) => StudentAlertModel.fromJson(a as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('فشل جلب تنبيهات الطلبة: $e');
    }
  }
}

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return SupabaseDashboardRepository(client);
});
