import 'package:excel/excel.dart';
import 'package:itqan/core/utils/date_period_helper.dart';
import 'package:itqan/features/reports/domain/models/attendance_matrix_model.dart';
import 'package:itqan/features/reports/domain/models/period_summary_model.dart';
import 'package:itqan/features/reports/domain/models/teacher_activity_model.dart';

class ExcelExportService {
  /// Exports Period Summary to Excel bytes.
  static List<int> exportPeriodSummary({
    required PeriodSummaryModel summary,
    String schoolName = 'المدرسة القرآنية',
  }) {
    final excel = Excel.createExcel();
    final defaultSheet = excel.getDefaultSheet();
    if (defaultSheet != null) {
      excel.delete(defaultSheet);
    }

    final sheet = excel['ملخص الأداء'];
    sheet.isRTL = true;

    int rowIndex = 0;

    // Header Title
    sheet
        .cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowIndex))
        .value = TextCellValue(
      schoolName,
    );
    rowIndex++;

    sheet
        .cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowIndex))
        .value = TextCellValue(
      'تقرير الفترة: ${DatePeriodHelper.formatDateRange(summary.fromDate, summary.toDate)}',
    );
    rowIndex += 2;

    // KPIs Row
    sheet
        .cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowIndex))
        .value = TextCellValue(
      'نسبة الحضور: ${summary.attendance.attendanceRate}%',
    );
    sheet
        .cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: rowIndex))
        .value = TextCellValue(
      'إجمالي التسميعات: ${summary.recitations.totalCount}',
    );
    sheet
        .cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: rowIndex))
        .value = TextCellValue(
      'الآيات المحفوظة: ${summary.recitations.newAyahsCount}',
    );
    sheet
        .cell(CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: rowIndex))
        .value = TextCellValue(
      'متوسط التقييم: ${summary.recitations.avgGradeScore}',
    );
    rowIndex += 2;

    // Students Table Headers
    final headers = [
      'الرقم',
      'اسم الطالب',
      'الحلقة',
      'حضور',
      'غياب',
      'نسبة الحضور',
      'التسميعات',
      'الحفظ الجديد (آيات)',
      'المعدل',
      'الأخطاء',
      'التردد',
    ];

    for (var col = 0; col < headers.length; col++) {
      sheet
          .cell(
            CellIndex.indexByColumnRow(columnIndex: col, rowIndex: rowIndex),
          )
          .value = TextCellValue(
        headers[col],
      );
    }
    rowIndex++;

    // Student Rows
    for (final s in summary.students) {
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowIndex))
          .value = IntCellValue(
        s.studentNo,
      );
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: rowIndex))
          .value = TextCellValue(
        s.fullName,
      );
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: rowIndex))
          .value = TextCellValue(
        s.className,
      );
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: rowIndex))
          .value = IntCellValue(
        s.presentAttendance,
      );
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: rowIndex))
          .value = IntCellValue(
        s.absentAttendance,
      );
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 5, rowIndex: rowIndex))
          .value = TextCellValue(
        '${s.attendanceRate.toStringAsFixed(0)}%',
      );
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 6, rowIndex: rowIndex))
          .value = IntCellValue(
        s.recitationsCount,
      );
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 7, rowIndex: rowIndex))
          .value = IntCellValue(
        s.newAyahs,
      );
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 8, rowIndex: rowIndex))
          .value = DoubleCellValue(
        s.avgScore,
      );
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 9, rowIndex: rowIndex))
          .value = IntCellValue(
        s.mistakes,
      );
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 10, rowIndex: rowIndex))
          .value = IntCellValue(
        s.hesitations,
      );
      rowIndex++;
    }

    return excel.save() ?? [];
  }

  /// Exports Attendance Matrix to Excel bytes.
  static List<int> exportAttendanceMatrix({
    required AttendanceMatrixModel matrix,
    String schoolName = 'المدرسة القرآنية',
  }) {
    final excel = Excel.createExcel();
    final defaultSheet = excel.getDefaultSheet();
    if (defaultSheet != null) {
      excel.delete(defaultSheet);
    }

    final sheet = excel['مصفوفة الحضور'];
    sheet.isRTL = true;

    int rowIndex = 0;

    // Title
    sheet
        .cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowIndex))
        .value = TextCellValue(
      schoolName,
    );
    rowIndex++;

    sheet
        .cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowIndex))
        .value = TextCellValue(
      'جدول حضور: ${matrix.className} (${DatePeriodHelper.formatDateRange(matrix.fromDate, matrix.toDate)})',
    );
    rowIndex += 2;

    // Headers: Student No, Name, Dates, Present, Absent, Rate
    int colIndex = 0;
    sheet
        .cell(
          CellIndex.indexByColumnRow(
            columnIndex: colIndex++,
            rowIndex: rowIndex,
          ),
        )
        .value = TextCellValue(
      'الرقم',
    );
    sheet
        .cell(
          CellIndex.indexByColumnRow(
            columnIndex: colIndex++,
            rowIndex: rowIndex,
          ),
        )
        .value = TextCellValue(
      'اسم الطالب',
    );

    for (final d in matrix.dates) {
      final dayLabel = '${DatePeriodHelper.getDayNameShortAr(d)} ${d.day}';
      sheet
          .cell(
            CellIndex.indexByColumnRow(
              columnIndex: colIndex++,
              rowIndex: rowIndex,
            ),
          )
          .value = TextCellValue(
        dayLabel,
      );
    }

    sheet
        .cell(
          CellIndex.indexByColumnRow(
            columnIndex: colIndex++,
            rowIndex: rowIndex,
          ),
        )
        .value = TextCellValue(
      'حاضر',
    );
    sheet
        .cell(
          CellIndex.indexByColumnRow(
            columnIndex: colIndex++,
            rowIndex: rowIndex,
          ),
        )
        .value = TextCellValue(
      'غائب',
    );
    sheet
        .cell(
          CellIndex.indexByColumnRow(
            columnIndex: colIndex++,
            rowIndex: rowIndex,
          ),
        )
        .value = TextCellValue(
      'النسبة',
    );
    rowIndex++;

    // Rows
    for (final s in matrix.students) {
      colIndex = 0;
      sheet
          .cell(
            CellIndex.indexByColumnRow(
              columnIndex: colIndex++,
              rowIndex: rowIndex,
            ),
          )
          .value = IntCellValue(
        s.studentNo,
      );
      sheet
          .cell(
            CellIndex.indexByColumnRow(
              columnIndex: colIndex++,
              rowIndex: rowIndex,
            ),
          )
          .value = TextCellValue(
        s.fullName,
      );

      for (final d in matrix.dates) {
        final key = DatePeriodHelper.toIsoDate(d);
        final status = s.records[key];
        String letter = '—';
        if (status == 'present') letter = 'ح';
        if (status == 'absent') letter = 'غ';
        if (status == 'late') letter = 'م';
        if (status == 'excused') letter = 'ع';

        sheet
            .cell(
              CellIndex.indexByColumnRow(
                columnIndex: colIndex++,
                rowIndex: rowIndex,
              ),
            )
            .value = TextCellValue(
          letter,
        );
      }

      sheet
          .cell(
            CellIndex.indexByColumnRow(
              columnIndex: colIndex++,
              rowIndex: rowIndex,
            ),
          )
          .value = IntCellValue(
        s.presentCount + s.lateCount,
      );
      sheet
          .cell(
            CellIndex.indexByColumnRow(
              columnIndex: colIndex++,
              rowIndex: rowIndex,
            ),
          )
          .value = IntCellValue(
        s.absentCount,
      );
      sheet
          .cell(
            CellIndex.indexByColumnRow(
              columnIndex: colIndex++,
              rowIndex: rowIndex,
            ),
          )
          .value = TextCellValue(
        '${s.attendanceRate.toStringAsFixed(0)}%',
      );
      rowIndex++;
    }

    return excel.save() ?? [];
  }

  /// Exports Teacher Activity report to Excel.
  static List<int> exportTeacherActivity({
    required List<TeacherActivityModel> teachers,
    required int expectedSchoolDays,
    required DateTime fromDate,
    required DateTime toDate,
    String schoolName = 'المدرسة القرآنية',
  }) {
    final excel = Excel.createExcel();
    final defaultSheet = excel.getDefaultSheet();
    if (defaultSheet != null) {
      excel.delete(defaultSheet);
    }

    final sheet = excel['نشاط المعلمين'];
    sheet.isRTL = true;

    int rowIndex = 0;
    sheet
        .cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowIndex))
        .value = TextCellValue(
      schoolName,
    );
    rowIndex++;

    sheet
        .cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowIndex))
        .value = TextCellValue(
      'تقرير نشاط وانضباط المعلمين (${DatePeriodHelper.formatDateRange(fromDate, toDate)})',
    );
    rowIndex += 2;

    final headers = [
      'اسم المعلم',
      'الطبقات المسندة',
      'أيام الحضور المسجلة',
      'إجمالي أيام الدوام',
      'نسبة الانتظام',
      'إجمالي التسميعات',
      'الحالة',
      'آخر نشاط',
    ];

    for (int i = 0; i < headers.length; i++) {
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: rowIndex))
          .value = TextCellValue(
        headers[i],
      );
    }
    rowIndex++;

    for (final t in teachers) {
      final status = t.calculateStatus(expectedSchoolDays);
      final statusText = switch (status) {
        TeacherActivityStatus.regular => 'منتظم',
        TeacherActivityStatus.delayed => 'متأخر في الحضور',
        TeacherActivityStatus.inactive => 'منقطع',
      };

      final rateText = expectedSchoolDays > 0
          ? '${((t.daysAttendanceRecorded / expectedSchoolDays) * 100).toStringAsFixed(0)}%'
          : '0%';

      final lastActiveStr = t.lastActiveDate != null
          ? DatePeriodHelper.toIsoDate(t.lastActiveDate!)
          : 'لا يوجد';

      int col = 0;
      sheet
          .cell(
            CellIndex.indexByColumnRow(columnIndex: col++, rowIndex: rowIndex),
          )
          .value = TextCellValue(
        t.fullName,
      );
      sheet
          .cell(
            CellIndex.indexByColumnRow(columnIndex: col++, rowIndex: rowIndex),
          )
          .value = TextCellValue(
        t.assignedClasses.join('، '),
      );
      sheet
          .cell(
            CellIndex.indexByColumnRow(columnIndex: col++, rowIndex: rowIndex),
          )
          .value = IntCellValue(
        t.daysAttendanceRecorded,
      );
      sheet
          .cell(
            CellIndex.indexByColumnRow(columnIndex: col++, rowIndex: rowIndex),
          )
          .value = IntCellValue(
        expectedSchoolDays,
      );
      sheet
          .cell(
            CellIndex.indexByColumnRow(columnIndex: col++, rowIndex: rowIndex),
          )
          .value = TextCellValue(
        rateText,
      );
      sheet
          .cell(
            CellIndex.indexByColumnRow(columnIndex: col++, rowIndex: rowIndex),
          )
          .value = IntCellValue(
        t.recitationsRecorded,
      );
      sheet
          .cell(
            CellIndex.indexByColumnRow(columnIndex: col++, rowIndex: rowIndex),
          )
          .value = TextCellValue(
        statusText,
      );
      sheet
          .cell(
            CellIndex.indexByColumnRow(columnIndex: col++, rowIndex: rowIndex),
          )
          .value = TextCellValue(
        lastActiveStr,
      );
      rowIndex++;
    }

    return excel.save() ?? [];
  }
}
