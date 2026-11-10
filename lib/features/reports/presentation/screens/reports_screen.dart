import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/core/export/excel_export_service.dart';
import 'package:itqan/core/export/export_manager.dart';
import 'package:itqan/core/export/pdf_export_service.dart';
import 'package:itqan/core/theme/app_theme.dart';
import 'package:itqan/core/utils/date_period_helper.dart';
import 'package:itqan/features/classes/presentation/providers/classes_provider.dart';
import 'package:itqan/features/reports/domain/models/period_summary_model.dart';
import 'package:itqan/features/reports/presentation/providers/reports_provider.dart';
import 'package:itqan/features/reports/presentation/widgets/attendance_matrix_table.dart';
import 'package:itqan/l10n/app_localizations.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  bool _showAttendanceMatrix = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final filterState = ref.watch(reportsFilterProvider);
    final filterNotifier = ref.read(reportsFilterProvider.notifier);
    final classesState = ref.watch(classesNotifierProvider);
    final summaryAsync = ref.watch(periodSummaryProvider);

    final (fromDate, toDate) = filterState.dateBounds;
    final dateRangeStr = DatePeriodHelper.formatDateRange(fromDate, toDate);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.reportsTitle),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'تصدير التقرير',
            icon: const Icon(Icons.share_rounded),
            onSelected: (val) async {
              if (val == 'excel') {
                _exportExcel(summaryAsync.valueOrNull, l10n);
              } else if (val == 'pdf') {
                _exportPdf(summaryAsync.valueOrNull, l10n);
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
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Period Selector Bar (Day / Week / Month)
          Container(
            color: Theme.of(context).cardColor,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _buildPeriodSegment(
                  label: l10n.tabDay,
                  isSelected: filterState.periodType == ReportPeriodType.day,
                  onTap: () =>
                      filterNotifier.setPeriodType(ReportPeriodType.day),
                ),
                const SizedBox(width: 8),
                _buildPeriodSegment(
                  label: l10n.tabWeek,
                  isSelected: filterState.periodType == ReportPeriodType.week,
                  onTap: () =>
                      filterNotifier.setPeriodType(ReportPeriodType.week),
                ),
                const SizedBox(width: 8),
                _buildPeriodSegment(
                  label: l10n.tabMonth,
                  isSelected: filterState.periodType == ReportPeriodType.month,
                  onTap: () =>
                      filterNotifier.setPeriodType(ReportPeriodType.month),
                ),
                const Spacer(),
                // View Switcher (Summary vs Matrix)
                SegmentedButton<bool>(
                  segments: [
                    ButtonSegment(
                      value: false,
                      icon: const Icon(Icons.analytics_outlined, size: 16),
                      tooltip: l10n.periodSummaryView,
                    ),
                    ButtonSegment(
                      value: true,
                      icon: const Icon(Icons.grid_on_rounded, size: 16),
                      tooltip: l10n.attendanceMatrixView,
                    ),
                  ],
                  selected: {_showAttendanceMatrix},
                  onSelectionChanged: (val) {
                    setState(() {
                      _showAttendanceMatrix = val.first;
                    });
                  },
                ),
              ],
            ),
          ),

          // Date Navigator Row
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: AppTheme.primaryGreen.withValues(alpha: 0.05),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_right_rounded),
                  tooltip: 'الفترة السابقة',
                  onPressed: () => filterNotifier.previousPeriod(),
                ),
                InkWell(
                  onTap: () => _pickCustomRange(
                    context,
                    filterNotifier,
                    fromDate,
                    toDate,
                  ),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.date_range_rounded,
                          size: 18,
                          color: AppTheme.primaryGreen,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          dateRangeStr,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryGreenDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_left_rounded),
                  tooltip: 'الفترة التالية',
                  onPressed: () => filterNotifier.nextPeriod(),
                ),
              ],
            ),
          ),

          // Class Filter Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: classesState.when(
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const SizedBox.shrink(),
              data: (classList) {
                return DropdownButtonFormField<String?>(
                  initialValue: filterState.selectedClassId,
                  decoration: InputDecoration(
                    labelText: l10n.filterClass,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  items: [
                    DropdownMenuItem<String?>(
                      value: null,
                      child: Text(l10n.filterAllClasses),
                    ),
                    ...classList.map((c) {
                      return DropdownMenuItem<String?>(
                        value: c.id,
                        child: Text(c.name),
                      );
                    }),
                  ],
                  onChanged: (val) {
                    filterNotifier.setClassFilter(val);
                  },
                );
              },
            ),
          ),

          // Main Content View: Summary or Attendance Matrix
          Expanded(
            child: _showAttendanceMatrix
                ? _buildMatrixContent(
                    context,
                    filterState,
                    fromDate,
                    toDate,
                    l10n,
                  )
                : _buildSummaryContent(context, summaryAsync, l10n),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryContent(
    BuildContext context,
    AsyncValue<PeriodSummaryModel> summaryAsync,
    AppLocalizations l10n,
  ) {
    return summaryAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: Colors.red,
                size: 40,
              ),
              const SizedBox(height: 8),
              Text('خطأ: $err', textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => ref.invalidate(periodSummaryProvider),
                child: Text(l10n.retry),
              ),
            ],
          ),
        ),
      ),
      data: (summary) {
        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(periodSummaryProvider),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top KPI Cards Grid
                Row(
                  children: [
                    Expanded(
                      child: _buildKpiCard(
                        '${summary.attendance.attendanceRate}%',
                        l10n.kpiAttendanceRate,
                        Icons.how_to_reg_rounded,
                        AppTheme.primaryGreen,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildKpiCard(
                        summary.recitations.totalCount.toString(),
                        l10n.kpiRecitationsCount,
                        Icons.record_voice_over_rounded,
                        Colors.teal.shade700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _buildKpiCard(
                        summary.recitations.newAyahsCount.toString(),
                        l10n.kpiNewAyahs,
                        Icons.auto_stories_rounded,
                        Colors.indigo.shade700,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildKpiCard(
                        summary.recitations.avgGradeScore.toString(),
                        l10n.kpiAvgScore,
                        Icons.stars_rounded,
                        Colors.amber.shade900,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Breakdown section
                Text(
                  'تفاصيل أداء الطلبة (${summary.students.length} طالب)',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),

                if (summary.students.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: Text(
                        'لا توجد سجلات أداء مسجلة في هذه الفترة',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ),
                  )
                else
                  ...summary.students.map((st) {
                    return Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      margin: const EdgeInsets.only(bottom: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  st.fullName,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryGreen.withValues(
                                      alpha: 0.1,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    'معدل: ${st.avgScore}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                      color: AppTheme.primaryGreenDark,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              st.className,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'حضور: ${st.presentAttendance}/${st.totalAttendance} (${st.attendanceRate.toStringAsFixed(0)}%)',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                                Text(
                                  'تسميع: ${st.recitationsCount} (${st.newAyahs} آية جديدة)',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMatrixContent(
    BuildContext context,
    ReportsFilterState filterState,
    DateTime fromDate,
    DateTime toDate,
    AppLocalizations l10n,
  ) {
    if (filterState.selectedClassId == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.school_rounded, size: 48, color: Colors.grey),
              const SizedBox(height: 12),
              const Text(
                'يرجى اختيار حلقة من القائمة أعلاه لعرض جدول الحضور',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14),
              ),
            ],
          ),
        ),
      );
    }

    final matrixAsync = ref.watch(
      attendanceMatrixProvider((
        classId: filterState.selectedClassId!,
        from: fromDate,
        to: toDate,
      )),
    );

    return matrixAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text('فشل جلب جدول الحضور: $err'),
        ),
      ),
      data: (matrix) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: AttendanceMatrixTable(matrix: matrix),
        );
      },
    );
  }

  Widget _buildPeriodSegment({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryGreen : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? Colors.white : Colors.black87,
          ),
        ),
      ),
    );
  }

  Widget _buildKpiCard(String value, String label, IconData icon, Color color) {
    return Card(
      elevation: 0.5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: color.withValues(alpha: 0.2)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: color.withValues(alpha: 0.12),
              foregroundColor: color,
              child: Icon(icon, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  Text(
                    label,
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickCustomRange(
    BuildContext context,
    ReportsFilterNotifier filterNotifier,
    DateTime fromDate,
    DateTime toDate,
  ) async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      initialDateRange: DateTimeRange(start: fromDate, end: toDate),
    );

    if (picked != null) {
      filterNotifier.setCustomRange(picked.start, picked.end);
    }
  }

  Future<void> _exportExcel(
    PeriodSummaryModel? summary,
    AppLocalizations l10n,
  ) async {
    if (summary == null) return;
    try {
      final bytes = ExcelExportService.exportPeriodSummary(summary: summary);
      final filename =
          'itqan_report_${DatePeriodHelper.toIsoDate(summary.fromDate)}_${DatePeriodHelper.toIsoDate(summary.toDate)}.xlsx';
      await ExportManager.shareExcel(
        bytes: bytes,
        filename: filename,
        subject: 'تقرير مدرسة إتقان القرآنية',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('فشل تصدير Excel: $e')));
      }
    }
  }

  Future<void> _exportPdf(
    PeriodSummaryModel? summary,
    AppLocalizations l10n,
  ) async {
    if (summary == null) return;
    try {
      final bytes = await PdfExportService.generatePeriodSummaryPdf(
        summary: summary,
      );
      final filename =
          'itqan_report_${DatePeriodHelper.toIsoDate(summary.fromDate)}_${DatePeriodHelper.toIsoDate(summary.toDate)}.pdf';
      await ExportManager.sharePdf(
        bytes: bytes,
        filename: filename,
        subject: 'تقرير مدرسة إتقان القرآنية',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('فشل تصدير PDF: $e')));
      }
    }
  }
}
