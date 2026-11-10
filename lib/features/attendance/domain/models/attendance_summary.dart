import 'package:itqan/features/attendance/domain/models/attendance_status.dart';

class AttendanceSummary {
  final int total;
  final int present;
  final int absent;
  final int late;
  final int excused;

  const AttendanceSummary({
    this.total = 0,
    this.present = 0,
    this.absent = 0,
    this.late = 0,
    this.excused = 0,
  });

  factory AttendanceSummary.fromStatuses(Iterable<AttendanceStatus> statuses) {
    int p = 0;
    int a = 0;
    int l = 0;
    int e = 0;

    for (final s in statuses) {
      switch (s) {
        case AttendanceStatus.present:
          p++;
          break;
        case AttendanceStatus.absent:
          a++;
          break;
        case AttendanceStatus.late:
          l++;
          break;
        case AttendanceStatus.excused:
          e++;
          break;
      }
    }

    return AttendanceSummary(
      total: statuses.length,
      present: p,
      absent: a,
      late: l,
      excused: e,
    );
  }

  double get presentRate => total > 0 ? (present / total) * 100 : 0.0;
  double get effectiveAttendanceRate =>
      total > 0 ? ((present + late) / total) * 100 : 0.0;
}
