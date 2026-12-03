import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/features/attendance/presentation/providers/attendance_provider.dart';
import 'package:itqan/features/dashboard/presentation/providers/admin_dashboard_provider.dart';
import 'package:itqan/features/reports/presentation/providers/reports_provider.dart';
import 'package:itqan/features/reports/presentation/providers/teacher_activity_provider.dart';
import 'package:itqan/features/settings/data/settings_repository.dart';
import 'package:itqan/features/settings/domain/models/audit_log_model.dart';
import 'package:itqan/features/settings/domain/models/grade_scale_model.dart';
import 'package:itqan/features/settings/domain/models/holiday_model.dart';
import 'package:itqan/features/settings/domain/models/school_settings_model.dart';

// ============================================================================
// 1. School Settings Notifier
// ============================================================================
class SchoolSettingsNotifier extends AsyncNotifier<SchoolSettingsModel> {
  @override
  FutureOr<SchoolSettingsModel> build() async {
    final repo = ref.watch(settingsRepositoryProvider);
    return repo.fetchSchoolSettings();
  }

  Future<void> updateSettings(SchoolSettingsModel updated) async {
    final repo = ref.read(settingsRepositoryProvider);
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await repo.updateSchoolSettings(updated);
      return updated;
    });

    if (!state.hasError) {
      ref.invalidate(adminDashboardProvider);
      ref.invalidate(periodSummaryProvider);
      ref.invalidate(attendanceMatrixProvider);
      ref.invalidate(attendanceProvider);
      ref.invalidate(teacherActivityReportProvider);
    }
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }
}

final schoolSettingsProvider =
    AsyncNotifierProvider<SchoolSettingsNotifier, SchoolSettingsModel>(
      SchoolSettingsNotifier.new,
    );

// ============================================================================
// 2. Holidays Notifier
// ============================================================================
class HolidaysNotifier extends AsyncNotifier<List<HolidayModel>> {
  @override
  FutureOr<List<HolidayModel>> build() async {
    final repo = ref.watch(settingsRepositoryProvider);
    return repo.fetchHolidays();
  }

  Future<void> saveHoliday(HolidayModel holiday) async {
    final repo = ref.read(settingsRepositoryProvider);
    await repo.saveHoliday(holiday);
    ref.invalidateSelf();
    await future;
    _invalidateDependentProviders();
  }

  Future<void> addHoliday(DateTime date, String label) async {
    final repo = ref.read(settingsRepositoryProvider);
    await repo.addHoliday(date, label);
    ref.invalidateSelf();
    await future;
    _invalidateDependentProviders();
  }

  Future<void> deleteHolidayModel(HolidayModel holiday) async {
    final repo = ref.read(settingsRepositoryProvider);
    await repo.deleteHolidayModel(holiday);
    ref.invalidateSelf();
    await future;
    _invalidateDependentProviders();
  }

  Future<void> deleteHoliday(DateTime date) async {
    final repo = ref.read(settingsRepositoryProvider);
    await repo.deleteHoliday(date);
    ref.invalidateSelf();
    await future;
    _invalidateDependentProviders();
  }

  void _invalidateDependentProviders() {
    ref.invalidate(teacherActivityReportProvider);
    ref.invalidate(adminDashboardProvider);
    ref.invalidate(periodSummaryProvider);
    ref.invalidate(attendanceMatrixProvider);
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }
}

final holidaysProvider =
    AsyncNotifierProvider<HolidaysNotifier, List<HolidayModel>>(
      HolidaysNotifier.new,
    );

// ============================================================================
// 3. Grade Scale Notifier
// ============================================================================
class GradeScaleNotifier extends AsyncNotifier<List<GradeScaleModel>> {
  @override
  FutureOr<List<GradeScaleModel>> build() async {
    final repo = ref.watch(settingsRepositoryProvider);
    return repo.fetchGradeScale();
  }

  Future<void> updateGrade(GradeScaleModel model) async {
    final repo = ref.read(settingsRepositoryProvider);
    await repo.updateGradeScale(model);
    ref.invalidateSelf();
    await future;
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }
}

final gradeScaleProvider =
    AsyncNotifierProvider<GradeScaleNotifier, List<GradeScaleModel>>(
      GradeScaleNotifier.new,
    );

final gradeScaleScoresProvider = Provider<Map<String, int>>((ref) {
  final gradeScaleAsync = ref.watch(gradeScaleProvider);
  final list = gradeScaleAsync.valueOrNull ?? [];
  return {for (final g in list) g.code: g.score};
});

// ============================================================================
// 4. Audit Log Filter & Pagination Notifier
// ============================================================================
final auditLogTableFilterProvider = StateProvider<String?>((ref) => null);
final auditLogDateRangeProvider = StateProvider<DateTimeRange?>((ref) => null);

class AuditLogState {
  final List<AuditLogModel> records;
  final bool hasMore;
  final bool isLoadingMore;

  const AuditLogState({
    required this.records,
    this.hasMore = true,
    this.isLoadingMore = false,
  });

  AuditLogState copyWith({
    List<AuditLogModel>? records,
    bool? hasMore,
    bool? isLoadingMore,
  }) {
    return AuditLogState(
      records: records ?? this.records,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

class AuditLogNotifier extends AsyncNotifier<AuditLogState> {
  static const int pageSize = 20;

  @override
  FutureOr<AuditLogState> build() async {
    final repo = ref.watch(settingsRepositoryProvider);
    final table = ref.watch(auditLogTableFilterProvider);
    final range = ref.watch(auditLogDateRangeProvider);

    final initialList = await repo.fetchAuditLogs(
      tableName: table,
      fromDate: range?.start,
      toDate: range?.end,
    );

    return AuditLogState(
      records: initialList,
      hasMore: initialList.length == pageSize,
    );
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || !current.hasMore || current.isLoadingMore) return;

    state = AsyncData(current.copyWith(isLoadingMore: true));

    final repo = ref.read(settingsRepositoryProvider);
    final table = ref.read(auditLogTableFilterProvider);
    final range = ref.read(auditLogDateRangeProvider);

    try {
      final nextList = await repo.fetchAuditLogs(
        offset: current.records.length,
        tableName: table,
        fromDate: range?.start,
        toDate: range?.end,
      );

      state = AsyncData(
        current.copyWith(
          records: [...current.records, ...nextList],
          hasMore: nextList.length == pageSize,
          isLoadingMore: false,
        ),
      );
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }
}

final auditLogNotifierProvider =
    AsyncNotifierProvider<AuditLogNotifier, AuditLogState>(
      AuditLogNotifier.new,
    );
