import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/core/export/excel_export_service.dart';
import 'package:itqan/features/reports/domain/models/attendance_matrix_model.dart';
import 'package:itqan/features/reports/domain/models/period_summary_model.dart';

void main() {
  group('ExcelExportService', () {
    final summary = PeriodSummaryModel(
      fromDate: DateTime(2026, 11, 1),
      toDate: DateTime(2026, 11, 7),
      attendance: const PeriodAttendanceSummary(
        totalSessions: 20,
        presentCount: 18,
        absentCount: 2,
        attendanceRate: 90.0,
      ),
      recitations: const PeriodRecitationSummary(
        totalCount: 15,
        newCount: 10,
        newAyahsCount: 80,
        avgGradeScore: 91.0,
      ),
      students: const [
        StudentPeriodPerformance(
          studentId: '1',
          studentNo: 101,
          fullName: 'علي حسن',
          className: 'حلقة الفرقان',
          presentAttendance: 5,
          totalAttendance: 5,
          attendanceRate: 100.0,
          recitationsCount: 3,
          newAyahs: 25,
          avgScore: 95.0,
        ),
      ],
    );

    final matrix = AttendanceMatrixModel(
      classId: '1',
      className: 'حلقة الفرقان',
      fromDate: DateTime(2026, 11, 8),
      toDate: DateTime(2026, 11, 10),
      dates: [
        DateTime(2026, 11, 8),
        DateTime(2026, 11, 9),
        DateTime(2026, 11, 10),
      ],
      students: const [
        StudentMatrixRow(
          studentId: '1',
          studentNo: 101,
          fullName: 'علي حسن',
          records: {
            '2026-11-08': 'present',
            '2026-11-09': 'present',
            '2026-11-10': 'late',
          },
          presentCount: 2,
          lateCount: 1,
          totalRecorded: 3,
          attendanceRate: 100.0,
        ),
      ],
    );

    test('exportPeriodSummary generates valid excel bytes', () {
      final bytes = ExcelExportService.exportPeriodSummary(summary: summary);
      expect(bytes, isNotEmpty);
      expect(bytes.length, greaterThan(100));
    });

    test('exportAttendanceMatrix generates valid excel bytes', () {
      final bytes = ExcelExportService.exportAttendanceMatrix(matrix: matrix);
      expect(bytes, isNotEmpty);
      expect(bytes.length, greaterThan(100));
    });
  });
}
