import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/core/export/excel_export_service.dart';
import 'package:itqan/features/reports/domain/models/attendance_matrix_model.dart';
import 'package:itqan/features/reports/domain/models/period_summary_model.dart';

void main() {
  group('ExcelExportService Detailed Verification', () {
    test('exportAttendanceMatrix with all classes (empty classId) embeds class names in student labels', () {
      final multiClassMatrix = AttendanceMatrixModel(
        classId: '',
        className: '',
        fromDate: DateTime(2026, 11, 14),
        toDate: DateTime(2026, 11, 20),
        dates: [
          DateTime(2026, 11, 14),
          DateTime(2026, 11, 15),
          DateTime(2026, 11, 16),
        ],
        students: const [
          StudentMatrixRow(
            studentId: 'student_1',
            studentNo: 101,
            fullName: 'أحمد بن علي',
            classId: 'class_a',
            className: 'حلقة الفرقان',
            records: {
              '2026-11-14': 'present',
              '2026-11-15': 'absent',
              '2026-11-16': 'present',
            },
            presentCount: 2,
            absentCount: 1,
            totalRecorded: 3,
            attendanceRate: 66.7,
          ),
          StudentMatrixRow(
            studentId: 'student_2',
            studentNo: 102,
            fullName: 'عمر التلمساني',
            classId: 'class_b',
            className: 'حلقة النور',
            records: {
              '2026-11-14': 'late',
              '2026-11-15': 'excused',
              '2026-11-16': 'present',
            },
            presentCount: 1,
            lateCount: 1,
            excusedCount: 1,
            totalRecorded: 3,
            attendanceRate: 66.7,
          ),
        ],
      );

      final bytes = ExcelExportService.exportAttendanceMatrix(
        matrix: multiClassMatrix,
        schoolName: 'مدرسة الشيخ عبد الحي داحيا',
      );

      expect(bytes, isNotEmpty);
      final excel = Excel.decodeBytes(bytes);
      final sheet = excel.tables['مصفوفة الحضور'];
      expect(sheet, isNotNull);

      // Verify sheet content has student names with class names
      bool foundStudentWithClass1 = false;
      bool foundStudentWithClass2 = false;

      for (final row in sheet!.rows) {
        for (final cell in row) {
          final val = cell?.value?.toString() ?? '';
          if (val.contains('أحمد بن علي (حلقة الفرقان)')) {
            foundStudentWithClass1 = true;
          }
          if (val.contains('عمر التلمساني (حلقة النور)')) {
            foundStudentWithClass2 = true;
          }
        }
      }

      expect(
        foundStudentWithClass1,
        isTrue,
        reason: 'Student 1 should have class name in parenthesis',
      );
      expect(
        foundStudentWithClass2,
        isTrue,
        reason: 'Student 2 should have class name in parenthesis',
      );
    });

    test('exportAttendanceMatrix for single class shows only student full name without class suffix', () {
      final singleClassMatrix = AttendanceMatrixModel(
        classId: 'class_single',
        className: 'حلقة الفرقان',
        fromDate: DateTime(2026, 11, 14),
        toDate: DateTime(2026, 11, 16),
        dates: [DateTime(2026, 11, 14), DateTime(2026, 11, 15)],
        students: const [
          StudentMatrixRow(
            studentId: 'student_1',
            studentNo: 101,
            fullName: 'حمزة الجزائري',
            classId: 'class_single',
            className: 'حلقة الفرقان',
            records: {'2026-11-14': 'present', '2026-11-15': 'present'},
            presentCount: 2,
            totalRecorded: 2,
            attendanceRate: 100.0,
          ),
        ],
      );

      final bytes = ExcelExportService.exportAttendanceMatrix(
        matrix: singleClassMatrix,
      );
      final excel = Excel.decodeBytes(bytes);
      final sheet = excel.tables['مصفوفة الحضور']!;

      bool foundBareName = false;
      bool foundNameWithSuffix = false;

      for (final row in sheet.rows) {
        for (final cell in row) {
          final val = cell?.value?.toString() ?? '';
          if (val == 'حمزة الجزائري') {
            foundBareName = true;
          }
          if (val.contains('حمزة الجزائري (حلقة الفرقان)')) {
            foundNameWithSuffix = true;
          }
        }
      }

      expect(foundBareName, isTrue);
      expect(foundNameWithSuffix, isFalse);
    });

    test('exportPeriodSummary properly includes totals and KPIs for multiple students', () {
      final summary = PeriodSummaryModel(
        fromDate: DateTime(2026, 11, 14),
        toDate: DateTime(2026, 11, 20),
        attendance: const PeriodAttendanceSummary(
          totalSessions: 10,
          presentCount: 9,
          absentCount: 1,
          attendanceRate: 90.0,
        ),
        recitations: const PeriodRecitationSummary(
          totalCount: 8,
          newCount: 6,
          newAyahsCount: 64,
          avgGradeScore: 88.5,
        ),
        students: [
          const StudentPeriodPerformance(
            studentId: 'st_1',
            studentNo: 1,
            fullName: 'ياسين بلحاج',
            className: 'حلقة الفرقان',
            presentAttendance: 5,
            totalAttendance: 5,
            attendanceRate: 100.0,
            recitationsCount: 4,
            newAyahs: 40,
            avgScore: 92.0,
          ),
          const StudentPeriodPerformance(
            studentId: 'st_2',
            studentNo: 2,
            fullName: 'بلال الورتلاني',
            className: 'حلقة النور',
            presentAttendance: 4,
            absentAttendance: 1,
            totalAttendance: 5,
            attendanceRate: 80.0,
            recitationsCount: 4,
            newAyahs: 24,
            avgScore: 85.0,
          ),
        ],
      );

      final bytes = ExcelExportService.exportPeriodSummary(
        summary: summary,
        schoolName: 'مدرسة القرآن الكريم',
      );

      expect(bytes, isNotEmpty);
      final excel = Excel.decodeBytes(bytes);
      final sheet = excel.tables['ملخص الأداء'];
      expect(sheet, isNotNull);

      // Check that Total row exists
      bool foundTotalLabel = false;
      for (final row in sheet!.rows) {
        for (final cell in row) {
          final val = cell?.value?.toString() ?? '';
          if (val.contains('المجموع الكلي')) {
            foundTotalLabel = true;
          }
        }
      }
      expect(
        foundTotalLabel,
        isTrue,
        reason: 'Totals row should be present in period summary',
      );
    });

    test('neutralizes Excel formula injection prefixes in exported cells', () {
      final matrixWithFormulas = AttendanceMatrixModel(
        classId: 'cls_sec',
        className: 'حلقة الاختبار',
        fromDate: DateTime(2026, 11, 14),
        toDate: DateTime(2026, 11, 15),
        dates: [DateTime(2026, 11, 14)],
        students: const [
          StudentMatrixRow(
            studentId: 'st_inj1',
            studentNo: 991,
            fullName: '=cmd|"/C calc"!A0',
            classId: 'cls_sec',
            className: 'حلقة الاختبار',
            records: {'2026-11-14': 'present'},
            presentCount: 1,
            totalRecorded: 1,
            attendanceRate: 100.0,
          ),
          StudentMatrixRow(
            studentId: 'st_inj2',
            studentNo: 992,
            fullName: '+1+2',
            classId: 'cls_sec',
            className: 'حلقة الاختبار',
            records: {'2026-11-14': 'present'},
            presentCount: 1,
            totalRecorded: 1,
            attendanceRate: 100.0,
          ),
          StudentMatrixRow(
            studentId: 'st_inj3',
            studentNo: 993,
            fullName: '-2+3',
            classId: 'cls_sec',
            className: 'حلقة الاختبار',
            records: {'2026-11-14': 'present'},
            presentCount: 1,
            totalRecorded: 1,
            attendanceRate: 100.0,
          ),
        ],
      );

      final bytes = ExcelExportService.exportAttendanceMatrix(
        matrix: matrixWithFormulas,
        schoolName: '@SchoolFormula',
      );

      final excel = Excel.decodeBytes(bytes);
      final sheet = excel.tables.values.first;

      bool foundSanitizedEq = false;
      bool foundSanitizedPlus = false;
      bool foundSanitizedMinus = false;
      bool foundSanitizedAt = false;

      for (final row in sheet.rows) {
        for (final cell in row) {
          final val = cell?.value?.toString() ?? '';
          if (val == "'=cmd|\"/C calc\"!A0") {
            foundSanitizedEq = true;
          }
          if (val == "'+1+2") {
            foundSanitizedPlus = true;
          }
          if (val == "'-2+3") {
            foundSanitizedMinus = true;
          }
          if (val.contains("'@SchoolFormula")) {
            foundSanitizedAt = true;
          }
        }
      }

      expect(foundSanitizedEq, isTrue);
      expect(foundSanitizedPlus, isTrue);
      expect(foundSanitizedMinus, isTrue);
      expect(foundSanitizedAt, isTrue);
    });
  });
}
