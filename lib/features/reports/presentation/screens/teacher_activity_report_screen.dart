import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/core/design_system/tokens.dart';
import 'package:itqan/core/design_system/widgets/app_card.dart';
import 'package:itqan/core/errors/network_exceptions.dart';
import 'package:itqan/core/export/excel_export_service.dart';
import 'package:itqan/core/export/export_manager.dart';
import 'package:itqan/core/export/pdf_export_service.dart';
import 'package:itqan/core/utils/app_snackbar.dart';
import 'package:itqan/core/utils/date_period_helper.dart';
import 'package:itqan/core/widgets/app_error_view.dart';
import 'package:itqan/core/widgets/empty_state_widget.dart';
import 'package:itqan/features/reports/domain/models/teacher_activity_model.dart';
import 'package:itqan/features/reports/presentation/providers/reports_provider.dart';
import 'package:itqan/features/reports/presentation/providers/teacher_activity_provider.dart';
import 'package:itqan/l10n/app_localizations.dart';

class TeacherActivityReportScreen extends ConsumerWidget {
  const TeacherActivityReportScreen({super.key});

  Future<void> _exportExcel(
    BuildContext context,
    TeacherActivityReportData? data,
    AppLocalizations l10n,
  ) async {
    if (data == null || data.teachers.isEmpty) return;

    try {
      final bytes = ExcelExportService.exportTeacherActivity(
        teachers: data.teachers,
        expectedSchoolDays: data.expectedSchoolDays,
        fromDate: data.fromDate,
        toDate: data.toDate,
      );

      final filename =
          'itqan_teacher_activity_${DatePeriodHelper.toIsoDate(data.fromDate)}_${DatePeriodHelper.toIsoDate(data.toDate)}.xlsx';

      await ExportManager.shareExcel(
        bytes: bytes,
        filename: filename,
        subject: l10n.teacherActivityTitle,
      );
    } catch (e) {
      if (context.mounted) {
        AppSnackBar.showTopError(
          context,
          message: NetworkErrorMapper.toArabicMessage(e, l10n: l10n),
        );
      }
    }
  }

  Future<void> _exportPdf(
    BuildContext context,
    TeacherActivityReportData? data,
    AppLocalizations l10n,
  ) async {
    if (data == null || data.teachers.isEmpty) return;

    try {
      final bytes = await PdfExportService.generateTeacherActivityPdf(
        teachers: data.teachers,
        expectedSchoolDays: data.expectedSchoolDays,
        fromDate: data.fromDate,
        toDate: data.toDate,
      );

      final filename =
          'itqan_teacher_activity_${DatePeriodHelper.toIsoDate(data.fromDate)}_${DatePeriodHelper.toIsoDate(data.toDate)}.pdf';

      await ExportManager.sharePdf(
        bytes: bytes,
        filename: filename,
        subject: l10n.teacherActivityTitle,
      );
    } catch (e) {
      if (context.mounted) {
        AppSnackBar.showTopError(
          context,
          message: NetworkErrorMapper.toArabicMessage(e, l10n: l10n),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final filterState = ref.watch(reportsFilterProvider);
    final reportAsync = ref.watch(teacherActivityReportProvider);

    final (fromDate, toDate) = filterState.dateBounds;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.teacherActivityTitle),
        actions: [
          PopupMenuButton<String>(
            tooltip: l10n.exportReportTooltip,
            icon: const Icon(Icons.share_rounded),
            onSelected: (val) async {
              final data = reportAsync.valueOrNull;
              if (val == 'excel') {
                await _exportExcel(context, data, l10n);
              } else if (val == 'pdf') {
                await _exportPdf(context, data, l10n);
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'excel',
                child: Row(
                  children: [
                    const Icon(Icons.table_view_rounded, color: Colors.green),
                    const SizedBox(width: 8),
                    Text(l10n.exportExcel),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'pdf',
                child: Row(
                  children: [
                    const Icon(Icons.picture_as_pdf_rounded, color: Colors.red),
                    const SizedBox(width: 8),
                    Text(l10n.exportPdf),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Period Selector Bar (Week / Month / Custom)
          Container(
            color: colorScheme.surfaceContainer,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _buildPeriodSegment(
                  context: context,
                  label: l10n.tabWeek,
                  isSelected: filterState.periodType == ReportPeriodType.week,
                  onTap: () => ref
                      .read(reportsFilterProvider.notifier)
                      .setPeriodType(ReportPeriodType.week),
                ),
                const SizedBox(width: 8),
                _buildPeriodSegment(
                  context: context,
                  label: l10n.tabMonth,
                  isSelected: filterState.periodType == ReportPeriodType.month,
                  onTap: () => ref
                      .read(reportsFilterProvider.notifier)
                      .setPeriodType(ReportPeriodType.month),
                ),
                const Spacer(),
                // Date picker button
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showDateRangePicker(
                      context: context,
                      initialDateRange: DateTimeRange(
                        start: fromDate,
                        end: toDate,
                      ),
                      firstDate: DateTime(2024),
                      lastDate: DatePeriodHelper.schoolToday(),
                      locale: const Locale('ar'),
                    );
                    if (picked != null && context.mounted) {
                      ref
                          .read(reportsFilterProvider.notifier)
                          .setCustomRange(picked.start, picked.end);
                    }
                  },
                  icon: const Icon(Icons.calendar_month_rounded, size: 16),
                  label: Text(
                    l10n.periodCustom,
                    style: const TextStyle(fontSize: 12),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    minimumSize: const Size(64, AppTouchTargets.minTarget),
                  ),
                ),
              ],
            ),
          ),

          // Date Navigator Row
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: isDark
                ? colorScheme.surfaceContainerHigh
                : colorScheme.primary.withValues(alpha: 0.05),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_right_rounded),
                  tooltip: l10n.previousPeriodTooltip,
                  onPressed: () =>
                      ref.read(reportsFilterProvider.notifier).previousPeriod(),
                ),
                Text(
                  DatePeriodHelper.formatDateRange(fromDate, toDate),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_left_rounded),
                  tooltip: l10n.nextPeriodTooltip,
                  onPressed: () =>
                      ref.read(reportsFilterProvider.notifier).nextPeriod(),
                ),
              ],
            ),
          ),

          // Activity Cards
          Expanded(
            child: reportAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => AppErrorView(
                error: err,
                onRetry: () => ref.invalidate(teacherActivityReportProvider),
              ),
              data: (data) {
                if (data.teachers.isEmpty) {
                  return EmptyStateWidget(
                    icon: Icons.person_off_rounded,
                    title: l10n.noTeacherActivity,
                    subtitle: l10n.noTeacherActivitySubtitle,
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: data.teachers.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (ctx, idx) {
                    final t = data.teachers[idx];
                    final status = t.calculateStatus(data.expectedSchoolDays);

                    final statusLabel = switch (status) {
                      TeacherActivityStatus.regular => l10n.statusRegular,
                      TeacherActivityStatus.delayed => l10n.statusDelayed,
                      TeacherActivityStatus.inactive => l10n.statusInactive,
                    };

                    final statusColor = switch (status) {
                      TeacherActivityStatus.regular =>
                        isDark ? const Color(0xFF66BB6A) : AppColors.present,
                      TeacherActivityStatus.delayed => AppColors.late,
                      TeacherActivityStatus.inactive => AppColors.absent,
                    };

                    final lastActiveStr = t.lastActiveDate != null
                        ? DatePeriodHelper.formatArabic(t.lastActiveDate!)
                        : l10n.noPreviousActivity;

                    return AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header Row: Teacher Name + Status Badge
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: statusColor.withValues(
                                  alpha: 0.15,
                                ),
                                child: Icon(
                                  Icons.person_rounded,
                                  color: statusColor,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      t.fullName,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: colorScheme.onSurface,
                                      ),
                                    ),
                                    if (t.assignedClasses.isNotEmpty)
                                      Text(
                                        l10n.assignedClassesList(
                                          t.assignedClasses.join("، "),
                                        ),
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: statusColor.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: statusColor.withValues(alpha: 0.4),
                                  ),
                                ),
                                child: Text(
                                  statusLabel,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                    color: statusColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Divider(
                            height: 24,
                            color: colorScheme.outlineVariant,
                          ),

                          // Metrics Row
                          Row(
                            children: [
                              Expanded(
                                child: _buildMetricTile(
                                  context: context,
                                  icon: Icons.how_to_reg_rounded,
                                  color: isDark
                                      ? const Color(0xFF66BB6A)
                                      : AppColors.present,
                                  title: l10n.attendanceRegularity(
                                    t.daysAttendanceRecorded,
                                    data.expectedSchoolDays,
                                  ),
                                  subtitle: data.expectedSchoolDays > 0
                                      ? l10n.attendanceRegularityRate(
                                          ((t.daysAttendanceRecorded /
                                                      data.expectedSchoolDays) *
                                                  100)
                                              .toStringAsFixed(0),
                                        )
                                      : '0%',
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildMetricTile(
                                  context: context,
                                  icon: Icons.record_voice_over_rounded,
                                  color: isDark
                                      ? const Color(0xFF90CAF9)
                                      : const Color(0xFF1565C0),
                                  title: l10n.recitationsTotalCount(
                                    t.recitationsRecorded,
                                  ),
                                  subtitle: l10n.recitationsRecordedSubtitle,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Footer: Last Active
                          Row(
                            children: [
                              Icon(
                                Icons.access_time_rounded,
                                size: 14,
                                color: colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                l10n.lastActiveDate(lastActiveStr),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodSegment({
    required BuildContext context,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? colorScheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected
                ? colorScheme.onPrimary
                : colorScheme.onSurfaceVariant,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildMetricTile({
    required BuildContext context,
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: color,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
