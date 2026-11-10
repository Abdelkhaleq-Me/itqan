import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/features/dashboard/data/dashboard_repository.dart';
import 'package:itqan/features/dashboard/domain/models/dashboard_metrics_model.dart';
import 'package:itqan/features/dashboard/domain/models/student_alert_model.dart';

class AdminDashboardState {
  final DashboardMetricsModel metrics;
  final List<StudentAlertModel> alerts;

  const AdminDashboardState({required this.metrics, required this.alerts});
}

class AdminDashboardNotifier
    extends AutoDisposeAsyncNotifier<AdminDashboardState> {
  @override
  Future<AdminDashboardState> build() async {
    final repo = ref.watch(dashboardRepositoryProvider);
    final metricsFuture = repo.fetchDashboardToday();
    final alertsFuture = repo.fetchStudentAlerts();

    final results = await Future.wait([metricsFuture, alertsFuture]);
    final metrics = results[0] as DashboardMetricsModel;
    final alerts = results[1] as List<StudentAlertModel>;

    return AdminDashboardState(metrics: metrics, alerts: alerts);
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => build());
  }
}

final adminDashboardProvider =
    AutoDisposeAsyncNotifierProvider<
      AdminDashboardNotifier,
      AdminDashboardState
    >(AdminDashboardNotifier.new);
