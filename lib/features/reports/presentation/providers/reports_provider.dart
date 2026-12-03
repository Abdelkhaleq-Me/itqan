import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/core/utils/date_period_helper.dart';
import 'package:itqan/features/reports/data/reports_repository.dart';
import 'package:itqan/features/reports/domain/models/attendance_matrix_model.dart';
import 'package:itqan/features/reports/domain/models/period_summary_model.dart';

enum ReportPeriodType { day, week, month, custom }

class ReportsFilterState {
  final ReportPeriodType periodType;
  final DateTime anchorDate;
  final DateTime? customFromDate;
  final DateTime? customToDate;
  final int schoolWeekStart;
  final String? selectedClassId;
  final String? selectedStudentId;

  const ReportsFilterState({
    this.periodType = ReportPeriodType.week,
    required this.anchorDate,
    this.customFromDate,
    this.customToDate,
    this.schoolWeekStart = 0,
    this.selectedClassId,
    this.selectedStudentId,
  });

  (DateTime, DateTime) get dateBounds {
    switch (periodType) {
      case ReportPeriodType.day:
        return DatePeriodHelper.getDayBounds(anchorDate);
      case ReportPeriodType.week:
        return DatePeriodHelper.getWeekBounds(anchorDate, schoolWeekStart);
      case ReportPeriodType.month:
        return DatePeriodHelper.getMonthBounds(anchorDate);
      case ReportPeriodType.custom:
        final from = customFromDate ?? anchorDate;
        final to = customToDate ?? anchorDate;
        return (from, to);
    }
  }

  ReportsFilterState copyWith({
    ReportPeriodType? periodType,
    DateTime? anchorDate,
    DateTime? customFromDate,
    DateTime? customToDate,
    int? schoolWeekStart,
    String? selectedClassId,
    bool clearClassId = false,
    String? selectedStudentId,
    bool clearStudentId = false,
  }) {
    return ReportsFilterState(
      periodType: periodType ?? this.periodType,
      anchorDate: anchorDate ?? this.anchorDate,
      customFromDate: customFromDate ?? this.customFromDate,
      customToDate: customToDate ?? this.customToDate,
      schoolWeekStart: schoolWeekStart ?? this.schoolWeekStart,
      selectedClassId: clearClassId
          ? null
          : (selectedClassId ?? this.selectedClassId),
      selectedStudentId: clearStudentId
          ? null
          : (selectedStudentId ?? this.selectedStudentId),
    );
  }
}

class ReportsFilterNotifier extends Notifier<ReportsFilterState> {
  bool _disposed = false;

  @override
  ReportsFilterState build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    _loadWeekStart();
    return ReportsFilterState(anchorDate: DatePeriodHelper.schoolToday());
  }

  Future<void> _loadWeekStart() async {
    try {
      final repo = ref.read(reportsRepositoryProvider);
      final ws = await repo.fetchSchoolWeekStart();
      if (_disposed) return;
      state = state.copyWith(schoolWeekStart: ws);
    } catch (e, st) {
      assert(() {
        debugPrint('ReportsFilterNotifier._loadWeekStart failed: $e\n$st');
        return true;
      }());
      // Retain default schoolWeekStart (0 = Sunday) if offline or in tests
    }
  }

  void setPeriodType(ReportPeriodType type) {
    state = state.copyWith(periodType: type);
  }

  void previousPeriod() {
    switch (state.periodType) {
      case ReportPeriodType.day:
        state = state.copyWith(
          anchorDate: state.anchorDate.subtract(const Duration(days: 1)),
        );
      case ReportPeriodType.week:
        state = state.copyWith(
          anchorDate: state.anchorDate.subtract(const Duration(days: 7)),
        );
      case ReportPeriodType.month:
        state = state.copyWith(
          anchorDate: DateTime(
            state.anchorDate.year,
            state.anchorDate.month - 1,
          ),
        );
      case ReportPeriodType.custom:
        break;
    }
  }

  void nextPeriod() {
    switch (state.periodType) {
      case ReportPeriodType.day:
        state = state.copyWith(
          anchorDate: state.anchorDate.add(const Duration(days: 1)),
        );
      case ReportPeriodType.week:
        state = state.copyWith(
          anchorDate: state.anchorDate.add(const Duration(days: 7)),
        );
      case ReportPeriodType.month:
        state = state.copyWith(
          anchorDate: DateTime(
            state.anchorDate.year,
            state.anchorDate.month + 1,
          ),
        );
      case ReportPeriodType.custom:
        break;
    }
  }

  void setAnchorDate(DateTime date) {
    state = state.copyWith(anchorDate: date);
  }

  void setCustomRange(DateTime from, DateTime to) {
    state = state.copyWith(
      periodType: ReportPeriodType.custom,
      customFromDate: from,
      customToDate: to,
    );
  }

  void setClassFilter(String? classId) {
    state = state.copyWith(
      selectedClassId: classId,
      clearClassId: classId == null || classId.isEmpty,
      clearStudentId: true,
    );
  }

  void setStudentFilter(String? studentId) {
    state = state.copyWith(
      selectedStudentId: studentId,
      clearStudentId: studentId == null || studentId.isEmpty,
    );
  }
}

final reportsFilterProvider =
    NotifierProvider<ReportsFilterNotifier, ReportsFilterState>(
      ReportsFilterNotifier.new,
    );

final periodSummaryProvider = FutureProvider.autoDispose<PeriodSummaryModel>((
  ref,
) async {
  final filter = ref.watch(reportsFilterProvider);
  final repo = ref.watch(reportsRepositoryProvider);
  final (fromDate, toDate) = filter.dateBounds;

  return repo.fetchPeriodSummary(
    fromDate: fromDate,
    toDate: toDate,
    classId: filter.selectedClassId,
    studentId: filter.selectedStudentId,
  );
});

final attendanceMatrixProvider = FutureProvider.autoDispose
    .family<
      AttendanceMatrixModel,
      ({String? classId, DateTime from, DateTime to})
    >((ref, arg) async {
      final repo = ref.watch(reportsRepositoryProvider);
      return repo.fetchAttendanceMatrix(
        classId: arg.classId,
        fromDate: arg.from,
        toDate: arg.to,
      );
    });
