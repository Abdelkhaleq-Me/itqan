import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:itqan/app/router/app_routes.dart';
import 'package:itqan/core/design_system/tokens.dart';
import 'package:itqan/core/design_system/widgets/app_bottom_nav_bar.dart';
import 'package:itqan/core/design_system/widgets/app_card.dart';
import 'package:itqan/core/design_system/widgets/section_header.dart';
import 'package:itqan/core/export/excel_export_service.dart';
import 'package:itqan/core/export/export_manager.dart';
import 'package:itqan/core/export/pdf_export_service.dart';
import 'package:itqan/core/utils/date_period_helper.dart';
import 'package:itqan/core/widgets/app_error_view.dart';
import 'package:itqan/features/auth/domain/models/user_role.dart';
import 'package:itqan/features/auth/presentation/providers/auth_provider.dart';
import 'package:itqan/features/classes/domain/models/class_model.dart';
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
  bool _didAutoSelectTeacherClass = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final authState = ref.read(authNotifierProvider);
      final isTeacher = authState.profile?.role == UserRole.teacher;
      final assignedClassesAsync = ref.read(teacherAssignedClassesProvider);
      final filterState = ref.read(reportsFilterProvider);
      assignedClassesAsync.whenData((classList) {
        _ensureTeacherValidClassSelection(classList, filterState, isTeacher);
      });
    });
  }

  void _ensureTeacherValidClassSelection(
    List<ClassModel> assignedClasses,
    ReportsFilterState filterState,
    bool isTeacher,
  ) {
    if (!isTeacher || assignedClasses.isEmpty) return;

    final currentId = filterState.selectedClassId;
    final isValidAssigned =
        currentId != null && assignedClasses.any((c) => c.id == currentId);

    if (assignedClasses.length == 1 && !isValidAssigned) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ref
              .read(reportsFilterProvider.notifier)
              .setClassFilter(assignedClasses.first.id);
        }
      });
    } else if (assignedClasses.length > 1) {
      if (!_didAutoSelectTeacherClass && currentId == null) {
        _didAutoSelectTeacherClass = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            ref
                .read(reportsFilterProvider.notifier)
                .setClassFilter(assignedClasses.first.id);
          }
        });
      } else if (currentId != null && !isValidAssigned) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            ref
                .read(reportsFilterProvider.notifier)
                .setClassFilter(assignedClasses.first.id);
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final authState = ref.watch(authNotifierProvider);
    final isTeacher = authState.profile?.role == UserRole.teacher;
    final filterState = ref.watch(reportsFilterProvider);
    final classesState = ref.watch(teacherAssignedClassesProvider);
    final summaryAsync = ref.watch(periodSummaryProvider);

    ref.listen<AsyncValue<List<ClassModel>>>(teacherAssignedClassesProvider, (
      previous,
      next,
    ) {
      next.whenData((classList) {
        _ensureTeacherValidClassSelection(
          classList,
          ref.read(reportsFilterProvider),
          isTeacher,
        );
      });
    });

    final (fromDate, toDate) = filterState.dateBounds;
    final dateRangeStr = DatePeriodHelper.formatDateRange(fromDate, toDate);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.reportsTitle),
        actions: [
          if (!isTeacher)
            IconButton(
              tooltip: l10n.teacherActivityTitle,
              icon: const Icon(Icons.manage_accounts_rounded),
              onPressed: () => context.push(AppRoutes.teacherActivityReport),
            ),
          PopupMenuButton<String>(
            tooltip: 'تصدير التقرير',
            icon: const Icon(Icons.share_rounded),
            onSelected: (val) async {
              if (val == 'excel') {
                await _exportExcel(summaryAsync.valueOrNull, l10n);
              } else if (val == 'pdf') {
                await _exportPdf(summaryAsync.valueOrNull, l10n);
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
            color: colorScheme.surfaceContainer,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _buildPeriodSegment(
                  context: context,
                  label: l10n.tabDay,
                  isSelected: filterState.periodType == ReportPeriodType.day,
                  onTap: () => ref
                      .read(reportsFilterProvider.notifier)
                      .setPeriodType(ReportPeriodType.day),
                ),
                const SizedBox(width: 8),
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
            color: isDark
                ? colorScheme.surfaceContainerHigh
                : colorScheme.primary.withValues(alpha: 0.05),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_right_rounded),
                  tooltip: 'الفترة السابقة',
                  onPressed: () =>
                      ref.read(reportsFilterProvider.notifier).previousPeriod(),
                ),
                InkWell(
                  onTap: () => _pickCustomRange(context, fromDate, toDate),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.date_range_rounded,
                          size: 18,
                          color: isDark
                              ? const Color(0xFF81C784)
                              : colorScheme.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          dateRangeStr,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_left_rounded),
                  tooltip: 'الفترة التالية',
                  onPressed: () =>
                      ref.read(reportsFilterProvider.notifier).nextPeriod(),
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
                if (isTeacher && classList.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.absentDarkContainer
                          : AppColors.absentLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          color: isDark
                              ? const Color(0xFFFF8A80)
                              : AppColors.absent,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n.noAssignedClassesReport,
                            style: TextStyle(
                              fontSize: 13,
                              color: isDark
                                  ? const Color(0xFFFF8A80)
                                  : AppColors.absent,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                final safeSelectedClassId = (isTeacher && classList.length == 1)
                    ? classList.first.id
                    : (classList.any((c) => c.id == filterState.selectedClassId)
                          ? filterState.selectedClassId
                          : null);

                return DropdownButtonFormField<String?>(
                  key: ValueKey(safeSelectedClassId),
                  initialValue: safeSelectedClassId,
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
                    if (!isTeacher)
                      DropdownMenuItem<String?>(
                        child: Text(l10n.filterAllClasses),
                      )
                    else if (classList.length > 1)
                      DropdownMenuItem<String?>(
                        child: Text(l10n.filterAllMyClasses),
                      ),
                    ...classList.map((c) {
                      return DropdownMenuItem<String?>(
                        value: c.id,
                        child: Text(c.name),
                      );
                    }),
                  ],
                  onChanged: (isTeacher && classList.length == 1)
                      ? null
                      : (val) {
                          ref
                              .read(reportsFilterProvider.notifier)
                              .setClassFilter(val);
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
                    isTeacher,
                  )
                : _buildSummaryContent(
                    context,
                    summaryAsync,
                    l10n,
                    isDark,
                    colorScheme,
                  ),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNavBar(
        currentRoute: AppRoutes.reports,
      ),
    );
  }

  Widget _buildSummaryContent(
    BuildContext context,
    AsyncValue<PeriodSummaryModel> summaryAsync,
    AppLocalizations l10n,
    bool isDark,
    ColorScheme colorScheme,
  ) {
    return summaryAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => AppErrorView(
        error: err,
        onRetry: () => ref.invalidate(periodSummaryProvider),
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
                        context,
                        '${summary.attendance.attendanceRate}%',
                        l10n.kpiAttendanceRate,
                        Icons.how_to_reg_rounded,
                        isDark ? const Color(0xFF81C784) : AppColors.present,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildKpiCard(
                        context,
                        summary.recitations.totalCount.toString(),
                        l10n.kpiRecitationsCount,
                        Icons.record_voice_over_rounded,
                        isDark
                            ? const Color(0xFF4DD0E1)
                            : const Color(0xFF00838F),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _buildKpiCard(
                        context,
                        summary.recitations.newAyahsCount.toString(),
                        l10n.kpiNewAyahs,
                        Icons.auto_stories_rounded,
                        isDark
                            ? const Color(0xFF90CAF9)
                            : const Color(0xFF1565C0),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildKpiCard(
                        context,
                        summary.recitations.avgGradeScore.toString(),
                        l10n.kpiAvgScore,
                        Icons.stars_rounded,
                        isDark ? const Color(0xFFFFD54F) : AppColors.gold,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Breakdown section
                SectionHeader(
                  title: 'تفاصيل أداء الطلبة (${summary.students.length} طالب)',
                  padding: const EdgeInsets.only(bottom: 12),
                ),

                if (summary.students.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: Text(
                        l10n.emptyPeriodPerformance,
                        style: TextStyle(color: colorScheme.onSurfaceVariant),
                      ),
                    ),
                  )
                else
                  ...summary.students.map((st) {
                    final badgeBgColor = isDark
                        ? AppColors.presentDarkContainer
                        : AppColors.presentLight;
                    final badgeTextColor = isDark
                        ? const Color(0xFF81C784)
                        : AppColors.present;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: AppCard(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    st.fullName,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: colorScheme.onSurface,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: badgeBgColor,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: badgeTextColor.withValues(
                                        alpha: 0.3,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    l10n.reportAverageScore(
                                      st.avgScore.toString(),
                                    ),
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                      color: badgeTextColor,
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
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  l10n.reportAttendanceRatio(
                                    st.presentAttendance,
                                    st.totalAttendance,
                                    st.attendanceRate.toStringAsFixed(0),
                                  ),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                Text(
                                  l10n.reportRecitationsCount(
                                    st.recitationsCount,
                                    st.newAyahs,
                                  ),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: colorScheme.onSurfaceVariant,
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
    bool isTeacher,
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
              Text(
                isTeacher
                    ? l10n.selectClassForMatrixTeacher
                    : 'يرجى اختيار حلقة من القائمة أعلاه لعرض جدول الحضور',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14),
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
      error: (err, _) => AppErrorView(
        error: err,
        title: 'فشل جلب جدول الحضور',
        onRetry: () => ref.invalidate(attendanceMatrixProvider),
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
    required BuildContext context,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final unselectedBg = isDark
        ? colorScheme.surfaceContainerHigh
        : Colors.white;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? colorScheme.primary : unselectedBg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected
                ? colorScheme.primary
                : colorScheme.outlineVariant,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected
                ? colorScheme.onPrimary
                : colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  Widget _buildKpiCard(
    BuildContext context,
    String value,
    String label,
    IconData icon,
    Color color,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: color.withValues(alpha: 0.15),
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

  Future<void> _pickCustomRange(
    BuildContext context,
    DateTime fromDate,
    DateTime toDate,
  ) async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      initialDateRange: DateTimeRange(start: fromDate, end: toDate),
    );

    if (picked != null && context.mounted) {
      ref
          .read(reportsFilterProvider.notifier)
          .setCustomRange(picked.start, picked.end);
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
