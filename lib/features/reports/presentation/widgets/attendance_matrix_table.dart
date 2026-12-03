import 'package:flutter/material.dart';
import 'package:itqan/core/design_system/tokens.dart';
import 'package:itqan/core/theme/app_theme.dart';
import 'package:itqan/core/utils/date_period_helper.dart';
import 'package:itqan/features/reports/domain/models/attendance_matrix_model.dart';
import 'package:itqan/l10n/app_localizations.dart';

class AttendanceMatrixTable extends StatelessWidget {
  final AttendanceMatrixModel matrix;

  const AttendanceMatrixTable({super.key, required this.matrix});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (matrix.students.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            matrix.classId.isEmpty
                ? l10n.noStudentsEnrolled
                : l10n.noStudentsInThisClass,
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ),
      );
    }

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SingleChildScrollView(
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(
              AppTheme.primaryGreen.withValues(alpha: 0.08),
            ),
            columnSpacing: 14,
            horizontalMargin: 12,
            columns: [
              DataColumn(
                label: Text(
                  l10n.colStudentName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
              ...matrix.dates.map((d) {
                final dayShort = DatePeriodHelper.getDayNameShortAr(d);
                return DataColumn(
                  label: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          dayShort,
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey.shade700,
                          ),
                        ),
                        Text(
                          '${d.day}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              DataColumn(
                label: Text(
                  l10n.attendanceColPresent,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
              DataColumn(
                label: Text(
                  l10n.attendanceColAbsent,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
              DataColumn(
                label: Text(
                  l10n.attendanceColRate,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
            rows: matrix.students.map((student) {
              return DataRow(
                cells: [
                  DataCell(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          student.fullName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                        if (matrix.classId.isEmpty &&
                            student.className != null &&
                            student.className!.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            student.className!,
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  ...matrix.dates.map((d) {
                    final dateKey = DatePeriodHelper.toIsoDate(d);
                    final status = student.records[dateKey];
                    return DataCell(
                      Center(child: _buildStatusCell(status, l10n)),
                    );
                  }),
                  DataCell(
                    Center(
                      child: Text(
                        '${student.presentCount + student.lateCount}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? const Color(0xFF81C784)
                              : AppTheme.primaryGreen,
                        ),
                      ),
                    ),
                  ),
                  DataCell(
                    Center(
                      child: Text(
                        '${student.absentCount}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: student.absentCount > 0
                              ? Colors.red.shade700
                              : Colors.grey.shade600,
                        ),
                      ),
                    ),
                  ),
                  DataCell(
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: _getRateColor(
                            student.attendanceRate,
                            context,
                          ).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${student.attendanceRate.toStringAsFixed(0)}%',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: _getRateColor(
                              student.attendanceRate,
                              context,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusCell(String? status, AppLocalizations l10n) {
    if (status == null) {
      return Text(
        '—',
        style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
      );
    }

    String letter = '—';
    Color color = Colors.grey;

    switch (status) {
      case 'present':
        letter = l10n.attendanceLetterPresent;
        color = AppTheme.primaryGreen;
        break;
      case 'absent':
        letter = l10n.attendanceLetterAbsent;
        color = Colors.red.shade700;
        break;
      case 'late':
        letter = l10n.attendanceLetterLate;
        color = Colors.orange.shade800;
        break;
      case 'excused':
        letter = l10n.attendanceLetterExcused;
        color = Colors.blue.shade700;
        break;
    }

    return Container(
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        shape: BoxShape.circle,
      ),
      child: Text(
        letter,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  Color _getRateColor(double rate, BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (rate >= 85) return isDark ? const Color(0xFF81C784) : AppColors.present;
    if (rate >= 65) return AppColors.late;
    return AppColors.absent;
  }
}
