import 'package:flutter/services.dart';
import 'package:itqan/core/utils/date_period_helper.dart';
import 'package:itqan/features/reports/domain/models/attendance_matrix_model.dart';
import 'package:itqan/features/reports/domain/models/period_summary_model.dart';
import 'package:itqan/features/reports/domain/models/teacher_activity_model.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class PdfExportService {
  static pw.Font? _fontRegular;
  static pw.Font? _fontBold;

  static Future<void> _loadFonts() async {
    if (_fontRegular != null && _fontBold != null) return;
    final regularData = await rootBundle.load(
      'assets/fonts/Tajawal-Regular.ttf',
    );
    final boldData = await rootBundle.load('assets/fonts/Tajawal-Bold.ttf');
    _fontRegular = pw.Font.ttf(regularData);
    _fontBold = pw.Font.ttf(boldData);
  }

  /// Generates a styled A4 PDF document for Period Summary.
  static Future<Uint8List> generatePeriodSummaryPdf({
    required PeriodSummaryModel summary,
    String schoolName = 'المدرسة القرآنية',
  }) async {
    await _loadFonts();
    final doc = pw.Document();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        textDirection: pw.TextDirection.rtl,
        theme: pw.ThemeData.withFont(base: _fontRegular, bold: _fontBold),
        header: (context) => _buildHeader(
          schoolName,
          'تقرير الفترة: ${DatePeriodHelper.formatDateRange(summary.fromDate, summary.toDate)}',
        ),
        build: (context) {
          return [
            pw.SizedBox(height: 12),
            // KPI Summary Cards
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                _buildKpiCard(
                  'نسبة الحضور',
                  '${summary.attendance.attendanceRate}%',
                ),
                _buildKpiCard(
                  'عدد التسميعات',
                  '${summary.recitations.totalCount}',
                ),
                _buildKpiCard(
                  'الآيات المحفوظة',
                  '${summary.recitations.newAyahsCount}',
                ),
                _buildKpiCard(
                  'متوسط التقييم',
                  '${summary.recitations.avgGradeScore}',
                ),
              ],
            ),
            pw.SizedBox(height: 16),
            pw.Text(
              'تفاصيل أداء الطلبة في الفترة',
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 8),

            // Performance Table
            pw.TableHelper.fromTextArray(
              border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
              headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                fontSize: 10,
              ),
              cellStyle: const pw.TextStyle(fontSize: 9),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColors.grey100,
              ),
              headers: [
                'الرقم',
                'اسم الطالب',
                'الحلقة',
                'حضور',
                'غياب',
                'النسبة',
                'التسميع',
                'الحفظ',
                'المعدل',
                'أخطاء',
                'تردد',
              ],
              data: summary.students.map((s) {
                return [
                  s.studentNo.toString(),
                  s.fullName,
                  s.className,
                  s.presentAttendance.toString(),
                  s.absentAttendance.toString(),
                  '${s.attendanceRate.toStringAsFixed(0)}%',
                  s.recitationsCount.toString(),
                  s.newAyahs.toString(),
                  s.avgScore.toString(),
                  s.mistakes.toString(),
                  s.hesitations.toString(),
                ];
              }).toList(),
            ),
          ];
        },
      ),
    );

    return doc.save();
  }

  /// Generates a styled A4 Landscape PDF for Attendance Matrix.
  static Future<Uint8List> generateAttendanceMatrixPdf({
    required AttendanceMatrixModel matrix,
    String schoolName = 'المدرسة القرآنية',
  }) async {
    await _loadFonts();
    final doc = pw.Document();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        textDirection: pw.TextDirection.rtl,
        theme: pw.ThemeData.withFont(base: _fontRegular, bold: _fontBold),
        header: (context) => _buildHeader(
          schoolName,
          'جدول حضور: ${matrix.className} (${DatePeriodHelper.formatDateRange(matrix.fromDate, matrix.toDate)})',
        ),
        build: (context) {
          final headers = <String>[
            'الرقم',
            'اسم الطالب',
            ...matrix.dates.map(
              (d) => '${DatePeriodHelper.getDayNameShortAr(d)} ${d.day}',
            ),
            'حاضر',
            'غائب',
            'النسبة',
          ];

          final data = matrix.students.map((s) {
            final row = <String>[s.studentNo.toString(), s.fullName];

            for (final d in matrix.dates) {
              final key = DatePeriodHelper.toIsoDate(d);
              final status = s.records[key];
              String letter = '—';
              if (status == 'present') letter = 'ح';
              if (status == 'absent') letter = 'غ';
              if (status == 'late') letter = 'م';
              if (status == 'excused') letter = 'ع';
              row.add(letter);
            }

            row.add((s.presentCount + s.lateCount).toString());
            row.add(s.absentCount.toString());
            row.add('${s.attendanceRate.toStringAsFixed(0)}%');
            return row;
          }).toList();

          return [
            pw.SizedBox(height: 12),
            pw.TableHelper.fromTextArray(
              border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
              headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                fontSize: 8,
              ),
              cellStyle: const pw.TextStyle(fontSize: 8),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColors.grey100,
              ),
              headers: headers,
              data: data,
            ),
          ];
        },
      ),
    );

    return doc.save();
  }

  static pw.Widget _buildHeader(String title, String subtitle) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              title,
              style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
            ),
            pw.Text(
              '«إِتْقَان»',
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
          ],
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          subtitle,
          style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
        ),
        pw.Divider(thickness: 1, color: PdfColors.grey400),
      ],
    );
  }

  static pw.Widget _buildKpiCard(String label, String value) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey400, width: 0.8),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
      ),
      child: pw.Column(
        children: [
          pw.Text(
            value,
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 2),
          pw.Text(
            label,
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
          ),
        ],
      ),
    );
  }

  /// Generates a styled A4 PDF document for Teacher Activity Report.
  static Future<Uint8List> generateTeacherActivityPdf({
    required List<TeacherActivityModel> teachers,
    required int expectedSchoolDays,
    required DateTime fromDate,
    required DateTime toDate,
    String schoolName = 'المدرسة القرآنية',
  }) async {
    await _loadFonts();
    final doc = pw.Document();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        textDirection: pw.TextDirection.rtl,
        theme: pw.ThemeData.withFont(base: _fontRegular, bold: _fontBold),
        header: (context) => _buildHeader(
          schoolName,
          'تقرير نشاط وانضباط المعلمين (${DatePeriodHelper.formatDateRange(fromDate, toDate)})',
        ),
        build: (context) {
          return [
            pw.SizedBox(height: 12),
            pw.TableHelper.fromTextArray(
              border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
              headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                fontSize: 10,
                color: PdfColors.white,
              ),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColor.fromInt(0xFF1E5631),
              ),
              cellAlignment: pw.Alignment.center,
              cellStyle: const pw.TextStyle(fontSize: 9),
              headers: [
                'اسم المعلم',
                'الطبقات المسندة',
                'أيام الحضور',
                'أيام الدوام',
                'نسبة الانتظام',
                'التسميعات',
                'الحالة',
                'آخر نشاط',
              ],
              data: teachers.map((t) {
                final status = t.calculateStatus(expectedSchoolDays);
                final statusText = switch (status) {
                  TeacherActivityStatus.regular => 'منتظم',
                  TeacherActivityStatus.delayed => 'متأخر',
                  TeacherActivityStatus.inactive => 'منقطع',
                };

                final rateText = expectedSchoolDays > 0
                    ? '${((t.daysAttendanceRecorded / expectedSchoolDays) * 100).toStringAsFixed(0)}%'
                    : '0%';

                final lastActive = t.lastActiveDate;
                final lastActiveStr = lastActive != null
                    ? DatePeriodHelper.toIsoDate(lastActive)
                    : '—';

                return [
                  t.fullName,
                  t.assignedClasses.join('، '),
                  t.daysAttendanceRecorded.toString(),
                  expectedSchoolDays.toString(),
                  rateText,
                  t.recitationsRecorded.toString(),
                  statusText,
                  lastActiveStr,
                ];
              }).toList(),
            ),
          ];
        },
      ),
    );

    return doc.save();
  }
}
