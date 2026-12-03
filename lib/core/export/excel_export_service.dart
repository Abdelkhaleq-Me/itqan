import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:excel/excel.dart';
import 'package:itqan/core/utils/date_period_helper.dart';
import 'package:itqan/features/reports/domain/models/attendance_matrix_model.dart';
import 'package:itqan/features/reports/domain/models/period_summary_model.dart';
import 'package:itqan/features/reports/domain/models/teacher_activity_model.dart';

// ─────────────────────────── لوحة الألوان (ARGB بتنسيق OpenXML) ──────────────
// ملاحظة هامة: يجب أن تبدأ جميع ألوان Hex بـ FF (Alpha) من 8 خانات،
// لأن حزمة excel تتطلب ذلك لإدراج عناصر <fill> وتجنب تلف styles.xml في برنامج Microsoft Excel.

/// أزرق كحلي فخم لعنوان المدرسة
const _colorHeaderBg = 'FF1B4F72';
const _colorHeaderText = 'FFFFFFFF';

/// أزرق هادئ للفترة الزمنية
const _colorSubHeaderBg = 'FF2874A6';
const _colorSubHeaderText = 'FFFFFFFF';

/// رمادي ثلجي لمؤشرات الأداء KPI
const _colorKpiBg = 'FFEAECEE';
const _colorKpiText = 'FF1B4F72';

/// أخضر إسلامي مميز لرأس الجدول
const _colorTableHeaderBg = 'FF117A65';
const _colorTableHeaderText = 'FFFFFFFF';

/// صفوف البيانات المتبادلة (Zebra Striping)
const _colorRowEven = 'FFF4F9F8'; // أخضر نعناعي فائق الهدوء
const _colorRowOdd = 'FFFFFFFF'; // أبيض ناصع

/// صف الإجماليات
const _colorTotalBg = 'FF1B4F72';
const _colorTotalText = 'FFFFFFFF';

/// مؤشرات نسب الحضور والتقييم
const _colorHighRateBg = 'FFD4EFDF';
const _colorHighRateText = 'FF145A32';

const _colorMidRateBg = 'FFFCF3CF';
const _colorMidRateText = 'FF7D6608';

const _colorLowRateBg = 'FFFADBD8';
const _colorLowRateText = 'FF78281F';

/// ألوان حالات الحضور في المصفوفة
const _colorPresentBg = 'FFD4EFDF';
const _colorPresentText = 'FF145A32';

const _colorAbsentBg = 'FFFADBD8';
const _colorAbsentText = 'FF78281F';

const _colorLateBg = 'FFFCF3CF';
const _colorLateText = 'FF7D6608';

const _colorExcusedBg = 'FFE8F8F5';
const _colorExcusedText = 'FF117A65';

/// حدود الخلايا
const _colorCellBorder = 'FFD0D7DE';
const _colorHeaderBorder = 'FF0E6655';

/// نوع الخط (Calibri المعتمد في Excel)
const _fontFamily = 'Calibri';

// ─────────────────────────── دوال مساعدة للألوان والأنماط ──────────────────────

/// تحويل Hex مع ضمان البادئة FF لتوافق تام مع OpenXML
ExcelColor _ec(String hex) {
  var clean = hex.replaceAll('#', '').trim().toUpperCase();
  if (clean.length == 6) {
    clean = 'FF$clean';
  }
  return ExcelColor.fromHexString(clean);
}

/// حد رفيع أنيق لخلايا البيانات
Border get _thinBorder => Border(
  borderStyle: BorderStyle.Thin,
  borderColorHex: _ec(_colorCellBorder),
);

/// حد متوسط لرأس الجدول والإجماليات
Border get _headerBorder => Border(
  borderStyle: BorderStyle.Medium,
  borderColorHex: _ec(_colorHeaderBorder),
);

/// نمط عنوان المدرسة (كبير، غامق، كحلي مع نص أبيض)
CellStyle get _styleSchoolTitle => CellStyle(
  fontFamily: _fontFamily,
  fontSize: 15,
  bold: true,
  fontColorHex: _ec(_colorHeaderText),
  backgroundColorHex: _ec(_colorHeaderBg),
  horizontalAlign: HorizontalAlign.Center,
  verticalAlign: VerticalAlign.Center,
  leftBorder: _headerBorder,
  rightBorder: _headerBorder,
  topBorder: _headerBorder,
  bottomBorder: _headerBorder,
);

/// نمط فترة التقرير
CellStyle get _styleDateRow => CellStyle(
  fontFamily: _fontFamily,
  fontSize: 12,
  bold: true,
  fontColorHex: _ec(_colorSubHeaderText),
  backgroundColorHex: _ec(_colorSubHeaderBg),
  horizontalAlign: HorizontalAlign.Center,
  verticalAlign: VerticalAlign.Center,
  leftBorder: _thinBorder,
  rightBorder: _thinBorder,
  topBorder: _thinBorder,
  bottomBorder: _thinBorder,
);

/// نمط بطاقات مؤشرات الأداء (KPIs)
CellStyle get _styleKpi => CellStyle(
  fontFamily: _fontFamily,
  fontSize: 11,
  bold: true,
  fontColorHex: _ec(_colorKpiText),
  backgroundColorHex: _ec(_colorKpiBg),
  horizontalAlign: HorizontalAlign.Center,
  verticalAlign: VerticalAlign.Center,
  leftBorder: _thinBorder,
  rightBorder: _thinBorder,
  topBorder: _thinBorder,
  bottomBorder: _thinBorder,
);

/// نمط رأس الجدول (أخضر إسلامي مع نص أبيض عريض)
CellStyle get _styleTableHeader => CellStyle(
  fontFamily: _fontFamily,
  fontSize: 11,
  bold: true,
  fontColorHex: _ec(_colorTableHeaderText),
  backgroundColorHex: _ec(_colorTableHeaderBg),
  horizontalAlign: HorizontalAlign.Center,
  verticalAlign: VerticalAlign.Center,
  textWrapping: TextWrapping.WrapText,
  leftBorder: _headerBorder,
  rightBorder: _headerBorder,
  topBorder: _headerBorder,
  bottomBorder: _headerBorder,
);

/// نمط خلية البيانات الرقمية — صف زوجي
CellStyle get _styleDataEven => CellStyle(
  fontFamily: _fontFamily,
  fontSize: 11,
  fontColorHex: _ec('FF2C3E50'),
  backgroundColorHex: _ec(_colorRowEven),
  horizontalAlign: HorizontalAlign.Center,
  verticalAlign: VerticalAlign.Center,
  leftBorder: _thinBorder,
  rightBorder: _thinBorder,
  topBorder: _thinBorder,
  bottomBorder: _thinBorder,
);

/// نمط خلية البيانات الرقمية — صف فردي
CellStyle get _styleDataOdd => CellStyle(
  fontFamily: _fontFamily,
  fontSize: 11,
  fontColorHex: _ec('FF2C3E50'),
  backgroundColorHex: _ec(_colorRowOdd),
  horizontalAlign: HorizontalAlign.Center,
  verticalAlign: VerticalAlign.Center,
  leftBorder: _thinBorder,
  rightBorder: _thinBorder,
  topBorder: _thinBorder,
  bottomBorder: _thinBorder,
);

/// نمط خلايا النصوص والأسماء (محاذاة لليمين)
CellStyle _styleNameCell(bool isEven) => CellStyle(
  fontFamily: _fontFamily,
  fontSize: 11,
  fontColorHex: _ec('FF1C2833'),
  backgroundColorHex: _ec(isEven ? _colorRowEven : _colorRowOdd),
  horizontalAlign: HorizontalAlign.Right,
  verticalAlign: VerticalAlign.Center,
  leftBorder: _thinBorder,
  rightBorder: _thinBorder,
  topBorder: _thinBorder,
  bottomBorder: _thinBorder,
);

/// نمط صف الإجماليات
CellStyle get _styleTotals => CellStyle(
  fontFamily: _fontFamily,
  fontSize: 11,
  bold: true,
  fontColorHex: _ec(_colorTotalText),
  backgroundColorHex: _ec(_colorTotalBg),
  horizontalAlign: HorizontalAlign.Center,
  verticalAlign: VerticalAlign.Center,
  leftBorder: _headerBorder,
  rightBorder: _headerBorder,
  topBorder: _headerBorder,
  bottomBorder: _headerBorder,
);

// ─────────────────────────── دوال الكتابة والتنسيق ─────────────────────────────

String _neutralizeFormula(String value) {
  if (value.isNotEmpty &&
      const {'=', '+', '-', '@', '\t', '\r'}.contains(value[0])) {
    return "'$value";
  }
  return value;
}

void _writeText(
  Sheet sheet,
  int col,
  int row,
  String value, {
  CellStyle? style,
}) {
  final cell = sheet.cell(
    CellIndex.indexByColumnRow(columnIndex: col, rowIndex: row),
  );
  cell.value = TextCellValue(_neutralizeFormula(value));
  if (style != null) cell.cellStyle = style;
}

void _writeInt(Sheet sheet, int col, int row, int value, {CellStyle? style}) {
  final cell = sheet.cell(
    CellIndex.indexByColumnRow(columnIndex: col, rowIndex: row),
  );
  cell.value = IntCellValue(value);
  if (style != null) cell.cellStyle = style;
}

void _writeDouble(
  Sheet sheet,
  int col,
  int row,
  double value, {
  CellStyle? style,
}) {
  final cell = sheet.cell(
    CellIndex.indexByColumnRow(columnIndex: col, rowIndex: row),
  );
  cell.value = DoubleCellValue(value);
  if (style != null) cell.cellStyle = style;
}

void _setColumnWidths(Sheet sheet, List<double> widths) {
  for (var i = 0; i < widths.length; i++) {
    sheet.setColumnWidth(i, widths[i]);
  }
}

// ─────────────────────────── الخدمة الرئيسية ─────────────────────────────────

class ExcelExportService {
  // ════════════════════════════════════════════════════════════════════════
  //  1. تقرير ملخص الأداء
  // ════════════════════════════════════════════════════════════════════════
  static List<int> exportPeriodSummary({
    required PeriodSummaryModel summary,
    String schoolName = 'المدرسة القرآنية',
  }) {
    final excel = Excel.createExcel();
    final defaultSheet = excel.getDefaultSheet();
    if (defaultSheet != null) {
      excel.rename(defaultSheet, 'ملخص الأداء');
    }

    final sheet = excel['ملخص الأداء'];
    sheet.isRTL = true;

    // أبعاد الأعمدة المدروسة بعناية لتناسب النصوص العربية
    _setColumnWidths(sheet, [10, 28, 24, 10, 10, 15, 14, 22, 12, 10, 10]);

    int row = 0;
    const totalCols = 11;

    // ── رأس المدرسة ──
    sheet.setRowHeight(row, 30);
    _writeText(sheet, 0, row, schoolName, style: _styleSchoolTitle);
    for (var c = 1; c < totalCols; c++) {
      _writeText(sheet, c, row, '', style: _styleSchoolTitle);
    }
    sheet.merge(
      CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row),
      CellIndex.indexByColumnRow(columnIndex: totalCols - 1, rowIndex: row),
    );
    row++;

    // ── سطر الفترة الزمنية ──
    sheet.setRowHeight(row, 24);
    final dateLabel =
        'تقرير الفترة: ${DatePeriodHelper.formatDateRange(summary.fromDate, summary.toDate)}';
    _writeText(sheet, 0, row, dateLabel, style: _styleDateRow);
    for (var c = 1; c < totalCols; c++) {
      _writeText(sheet, c, row, '', style: _styleDateRow);
    }
    sheet.merge(
      CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row),
      CellIndex.indexByColumnRow(columnIndex: totalCols - 1, rowIndex: row),
    );
    row++;

    // فراغ فاصل
    sheet.setRowHeight(row, 12);
    row++;

    // ── بطاقات مؤشرات الأداء السريعة (KPIs) موزعة ومدمجة بعرض الجدول كاملاً ──
    sheet.setRowHeight(row, 28);
    final kpiCards = [
      (
        start: 0,
        end: 1,
        text: 'نسبة الحضور: ${summary.attendance.attendanceRate}%',
      ),
      (
        start: 2,
        end: 4,
        text: 'إجمالي التسميعات: ${summary.recitations.totalCount}',
      ),
      (
        start: 5,
        end: 7,
        text: 'الآيات المحفوظة: ${summary.recitations.newAyahsCount}',
      ),
      (
        start: 8,
        end: 10,
        text: 'متوسط التقييم: ${summary.recitations.avgGradeScore}',
      ),
    ];
    for (final card in kpiCards) {
      _writeText(sheet, card.start, row, card.text, style: _styleKpi);
      for (var c = card.start + 1; c <= card.end; c++) {
        _writeText(sheet, c, row, '', style: _styleKpi);
      }
      sheet.merge(
        CellIndex.indexByColumnRow(columnIndex: card.start, rowIndex: row),
        CellIndex.indexByColumnRow(columnIndex: card.end, rowIndex: row),
      );
    }
    row++;

    // فراغ فاصل
    sheet.setRowHeight(row, 12);
    row++;

    // ── رأس جدول الطلاب ──
    sheet.setRowHeight(row, 34);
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
    for (var c = 0; c < headers.length; c++) {
      _writeText(sheet, c, row, headers[c], style: _styleTableHeader);
    }
    row++;

    // ── بيانات الطلاب ──
    int totalPresent = 0, totalAbsent = 0, totalRec = 0, totalAyahs = 0;
    for (final s in summary.students) {
      sheet.setRowHeight(row, 22);
      final isEven = (row % 2 == 0);
      final datStyle = isEven ? _styleDataEven : _styleDataOdd;
      final nameStyle = _styleNameCell(isEven);

      _writeInt(sheet, 0, row, s.studentNo, style: datStyle);
      _writeText(sheet, 1, row, s.fullName, style: nameStyle);
      _writeText(sheet, 2, row, s.className, style: nameStyle);
      _writeInt(sheet, 3, row, s.presentAttendance, style: datStyle);
      _writeInt(sheet, 4, row, s.absentAttendance, style: datStyle);
      _writeText(
        sheet,
        5,
        row,
        '${s.attendanceRate.toStringAsFixed(0)}%',
        style: _attendanceRateStyle(s.attendanceRate, isEven),
      );
      _writeInt(sheet, 6, row, s.recitationsCount, style: datStyle);
      _writeInt(sheet, 7, row, s.newAyahs, style: datStyle);
      _writeDouble(sheet, 8, row, s.avgScore, style: datStyle);
      _writeInt(sheet, 9, row, s.mistakes, style: datStyle);
      _writeInt(sheet, 10, row, s.hesitations, style: datStyle);

      totalPresent += s.presentAttendance;
      totalAbsent += s.absentAttendance;
      totalRec += s.recitationsCount;
      totalAyahs += s.newAyahs;
      row++;
    }

    // ── صف الإجماليات ──
    if (summary.students.isNotEmpty) {
      sheet.setRowHeight(row, 25);
      _writeText(sheet, 0, row, '—', style: _styleTotals);
      _writeText(sheet, 1, row, 'المجموع الكلي', style: _styleTotals);
      _writeText(sheet, 2, row, '—', style: _styleTotals);
      _writeInt(sheet, 3, row, totalPresent, style: _styleTotals);
      _writeInt(sheet, 4, row, totalAbsent, style: _styleTotals);
      _writeText(sheet, 5, row, '—', style: _styleTotals);
      _writeInt(sheet, 6, row, totalRec, style: _styleTotals);
      _writeInt(sheet, 7, row, totalAyahs, style: _styleTotals);
      _writeText(sheet, 8, row, '—', style: _styleTotals);
      _writeText(sheet, 9, row, '—', style: _styleTotals);
      _writeText(sheet, 10, row, '—', style: _styleTotals);
    }

    return _finalizeExcel(excel);
  }

  // ════════════════════════════════════════════════════════════════════════
  //  2. مصفوفة الحضور
  // ════════════════════════════════════════════════════════════════════════
  static List<int> exportAttendanceMatrix({
    required AttendanceMatrixModel matrix,
    String schoolName = 'المدرسة القرآنية',
  }) {
    final excel = Excel.createExcel();
    final defaultSheet = excel.getDefaultSheet();
    if (defaultSheet != null) {
      excel.rename(defaultSheet, 'مصفوفة الحضور');
    }

    final sheet = excel['مصفوفة الحضور'];
    sheet.isRTL = true;

    final dateCount = matrix.dates.length;
    _setColumnWidths(sheet, [
      10.0, // رقم الطالب
      28.0, // الاسم
      ...List.filled(dateCount, 9.0), // تواريخ الأيام
      11.0, // حاضر
      11.0, // غائب
      14.0, // النسبة
    ]);

    int row = 0;
    final totalCols = 2 + dateCount + 3;

    // ── رأس المدرسة ──
    sheet.setRowHeight(row, 30);
    _writeText(sheet, 0, row, schoolName, style: _styleSchoolTitle);
    for (var c = 1; c < totalCols; c++) {
      _writeText(sheet, c, row, '', style: _styleSchoolTitle);
    }
    sheet.merge(
      CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row),
      CellIndex.indexByColumnRow(columnIndex: totalCols - 1, rowIndex: row),
    );
    row++;

    // ── سطر عنوان الحلقة والفترة ──
    sheet.setRowHeight(row, 24);
    final subtitle =
        'جدول حضور: ${matrix.className}  |  ${DatePeriodHelper.formatDateRange(matrix.fromDate, matrix.toDate)}';
    _writeText(sheet, 0, row, subtitle, style: _styleDateRow);
    for (var c = 1; c < totalCols; c++) {
      _writeText(sheet, c, row, '', style: _styleDateRow);
    }
    sheet.merge(
      CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row),
      CellIndex.indexByColumnRow(columnIndex: totalCols - 1, rowIndex: row),
    );
    row++;

    // فراغ فاصل
    sheet.setRowHeight(row, 12);
    row++;

    // ── رأس جدول المصفوفة ──
    sheet.setRowHeight(row, 34);
    int col = 0;
    _writeText(sheet, col++, row, 'الرقم', style: _styleTableHeader);
    _writeText(sheet, col++, row, 'اسم الطالب', style: _styleTableHeader);
    for (final d in matrix.dates) {
      final dayLabel = '${DatePeriodHelper.getDayNameShortAr(d)}\n${d.day}';
      _writeText(sheet, col++, row, dayLabel, style: _styleTableHeader);
    }
    _writeText(sheet, col++, row, 'حاضر', style: _styleTableHeader);
    _writeText(sheet, col++, row, 'غائب', style: _styleTableHeader);
    _writeText(sheet, col++, row, 'النسبة', style: _styleTableHeader);
    row++;

    // ── بيانات الطلاب ──
    int totalPresent = 0, totalAbsent = 0;
    for (final s in matrix.students) {
      sheet.setRowHeight(row, 22);
      final isEven = (row % 2 == 0);
      final baseStyle = isEven ? _styleDataEven : _styleDataOdd;

      col = 0;
      _writeInt(sheet, col++, row, s.studentNo, style: baseStyle);
      final clsName = s.className;
      final displayName =
          (matrix.classId.isEmpty && clsName != null && clsName.isNotEmpty)
          ? '${s.fullName} ($clsName)'
          : s.fullName;
      _writeText(sheet, col++, row, displayName, style: _styleNameCell(isEven));

      for (final d in matrix.dates) {
        final key = DatePeriodHelper.toIsoDate(d);
        final status = s.records[key];
        String letter = '—';
        CellStyle cellStyle = baseStyle;

        if (status == 'present') {
          letter = 'ح';
          cellStyle = _statusStyle(_colorPresentBg, _colorPresentText);
        } else if (status == 'absent') {
          letter = 'غ';
          cellStyle = _statusStyle(_colorAbsentBg, _colorAbsentText);
        } else if (status == 'late') {
          letter = 'م';
          cellStyle = _statusStyle(_colorLateBg, _colorLateText);
        } else if (status == 'excused') {
          letter = 'ع';
          cellStyle = _statusStyle(_colorExcusedBg, _colorExcusedText);
        }

        _writeText(sheet, col++, row, letter, style: cellStyle);
      }

      final present = s.presentCount + s.lateCount;
      final absent = s.absentCount;
      _writeInt(sheet, col++, row, present, style: baseStyle);
      _writeInt(sheet, col++, row, absent, style: baseStyle);
      _writeText(
        sheet,
        col++,
        row,
        '${s.attendanceRate.toStringAsFixed(0)}%',
        style: _attendanceRateStyle(s.attendanceRate, isEven),
      );

      totalPresent += present;
      totalAbsent += absent;
      row++;
    }

    // ── صف الإجماليات ──
    if (matrix.students.isNotEmpty) {
      sheet.setRowHeight(row, 25);
      col = 0;
      _writeText(sheet, col++, row, '—', style: _styleTotals);
      _writeText(sheet, col++, row, 'المجموع الكلي', style: _styleTotals);
      for (final _ in matrix.dates) {
        _writeText(sheet, col++, row, '—', style: _styleTotals);
      }
      _writeInt(sheet, col++, row, totalPresent, style: _styleTotals);
      _writeInt(sheet, col++, row, totalAbsent, style: _styleTotals);
      _writeText(sheet, col++, row, '—', style: _styleTotals);
    }

    return _finalizeExcel(excel);
  }

  // ════════════════════════════════════════════════════════════════════════
  //  3. تقرير نشاط المعلمين
  // ════════════════════════════════════════════════════════════════════════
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
      excel.rename(defaultSheet, 'نشاط المعلمين');
    }

    final sheet = excel['نشاط المعلمين'];
    sheet.isRTL = true;

    _setColumnWidths(sheet, [24, 30, 15, 15, 16, 14, 16, 16]);

    int row = 0;
    const totalCols = 8;

    // ── رأس المدرسة ──
    sheet.setRowHeight(row, 30);
    _writeText(sheet, 0, row, schoolName, style: _styleSchoolTitle);
    for (var c = 1; c < totalCols; c++) {
      _writeText(sheet, c, row, '', style: _styleSchoolTitle);
    }
    sheet.merge(
      CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row),
      CellIndex.indexByColumnRow(columnIndex: totalCols - 1, rowIndex: row),
    );
    row++;

    // ── سطر الفترة ──
    sheet.setRowHeight(row, 24);
    final subtitle =
        'تقرير نشاط وانضباط المعلمين  |  ${DatePeriodHelper.formatDateRange(fromDate, toDate)}';
    _writeText(sheet, 0, row, subtitle, style: _styleDateRow);
    for (var c = 1; c < totalCols; c++) {
      _writeText(sheet, c, row, '', style: _styleDateRow);
    }
    sheet.merge(
      CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row),
      CellIndex.indexByColumnRow(columnIndex: totalCols - 1, rowIndex: row),
    );
    row++;

    // فراغ فاصل
    sheet.setRowHeight(row, 12);
    row++;

    // ── رأس جدول المعلمين ──
    sheet.setRowHeight(row, 34);
    final headers = [
      'اسم المعلم',
      'الحلقات المسندة',
      'أيام الحضور',
      'أيام الدوام',
      'نسبة الانتظام',
      'التسميعات',
      'الحالة',
      'آخر نشاط',
    ];
    for (var c = 0; c < headers.length; c++) {
      _writeText(sheet, c, row, headers[c], style: _styleTableHeader);
    }
    row++;

    // ── بيانات المعلمين ──
    for (final t in teachers) {
      sheet.setRowHeight(row, 22);
      final isEven = (row % 2 == 0);
      final baseStyle = isEven ? _styleDataEven : _styleDataOdd;
      final nameStyle = _styleNameCell(isEven);

      final status = t.calculateStatus(expectedSchoolDays);
      final statusText = switch (status) {
        TeacherActivityStatus.regular => 'منتظم',
        TeacherActivityStatus.delayed => 'متأخر',
        TeacherActivityStatus.inactive => 'منقطع',
      };
      final statusBg = switch (status) {
        TeacherActivityStatus.regular => _colorHighRateBg,
        TeacherActivityStatus.delayed => _colorMidRateBg,
        TeacherActivityStatus.inactive => _colorLowRateBg,
      };
      final statusFg = switch (status) {
        TeacherActivityStatus.regular => _colorHighRateText,
        TeacherActivityStatus.delayed => _colorMidRateText,
        TeacherActivityStatus.inactive => _colorLowRateText,
      };

      final rate = expectedSchoolDays > 0
          ? ((t.daysAttendanceRecorded / expectedSchoolDays) * 100)
          : 0.0;
      final rateText = '${rate.toStringAsFixed(0)}%';

      final lastActive = t.lastActiveDate;
      final lastActiveStr = lastActive != null
          ? DatePeriodHelper.toIsoDate(lastActive)
          : '—';

      int col = 0;
      _writeText(sheet, col++, row, t.fullName, style: nameStyle);
      _writeText(
        sheet,
        col++,
        row,
        t.assignedClasses.join('، '),
        style: nameStyle,
      );
      _writeInt(sheet, col++, row, t.daysAttendanceRecorded, style: baseStyle);
      _writeInt(sheet, col++, row, expectedSchoolDays, style: baseStyle);
      _writeText(
        sheet,
        col++,
        row,
        rateText,
        style: _attendanceRateStyle(rate, isEven),
      );
      _writeInt(sheet, col++, row, t.recitationsRecorded, style: baseStyle);
      _writeText(
        sheet,
        col++,
        row,
        statusText,
        style: _statusStyle(statusBg, statusFg),
      );
      _writeText(sheet, col++, row, lastActiveStr, style: baseStyle);

      row++;
    }

    return _finalizeExcel(excel);
  }

  // ════════════════════════════════════════════════════════════════════════
  //  معالجة إضافية لضمان توافق OpenXML الصارم و اتجاه RTL الحقيقي
  // ════════════════════════════════════════════════════════════════════════

  /// يضمن تطبيق خاصية rightToLeft="1" على مستوى مواصفة OpenXML القياسية داخل الأرشيف
  static List<int> _finalizeExcel(Excel excel) {
    // نستخدم encode() بدلاً من save() لمنع حزمة excel من إطلاق تنزيل تلقائي لملف اسمه FlutterExcel.xlsx في المتصفح
    final rawBytes = excel.encode() ?? [];
    if (rawBytes.isEmpty) return [];

    try {
      final archive = ZipDecoder().decodeBytes(rawBytes);
      final newArchive = Archive();

      for (final file in archive) {
        if (file.name.startsWith('xl/worksheets/sheet') &&
            file.name.endsWith('.xml')) {
          var xml = utf8.decode(file.content as List<int>);

          // 1. فرض اتجاه اليمين لليسار RTL في عرض الصفحة
          if (!xml.contains('rightToLeft="1"')) {
            if (xml.contains('<sheetView ')) {
              xml = xml.replaceAll(
                '<sheetView ',
                '<sheetView rightToLeft="1" ',
              );
            } else if (xml.contains('<sheetViews>')) {
              xml = xml.replaceAll(
                '<sheetViews>',
                '<sheetViews><sheetView rightToLeft="1" workbookViewId="0"/>',
              );
            }
          }

          final newBytes = utf8.encode(xml);
          newArchive.addFile(ArchiveFile(file.name, newBytes.length, newBytes));
        } else {
          newArchive.addFile(file);
        }
      }

      return ZipEncoder().encode(newArchive) ?? rawBytes;
    } catch (_) {
      return rawBytes;
    }
  }

  /// نمط ملوّن لنسبة الحضور حسب المستوى
  static CellStyle _attendanceRateStyle(double rate, bool isEven) {
    final String bg;
    final String fg;
    if (rate >= 90) {
      bg = _colorHighRateBg;
      fg = _colorHighRateText;
    } else if (rate >= 70) {
      bg = _colorMidRateBg;
      fg = _colorMidRateText;
    } else {
      bg = _colorLowRateBg;
      fg = _colorLowRateText;
    }
    return _statusStyle(bg, fg);
  }

  /// نمط خلية مميزة بلون خلفية ونص
  static CellStyle _statusStyle(String bgColor, String fgColor) {
    return CellStyle(
      fontFamily: _fontFamily,
      fontSize: 11,
      bold: true,
      fontColorHex: _ec(fgColor),
      backgroundColorHex: _ec(bgColor),
      horizontalAlign: HorizontalAlign.Center,
      verticalAlign: VerticalAlign.Center,
      leftBorder: _thinBorder,
      rightBorder: _thinBorder,
      topBorder: _thinBorder,
      bottomBorder: _thinBorder,
    );
  }
}
