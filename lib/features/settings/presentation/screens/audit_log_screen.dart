import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:itqan/core/theme/app_theme.dart';
import 'package:itqan/core/utils/date_period_helper.dart';
import 'package:itqan/core/widgets/app_error_view.dart';
import 'package:itqan/core/widgets/empty_state_widget.dart';
import 'package:itqan/features/settings/domain/models/audit_log_model.dart';
import 'package:itqan/features/settings/presentation/providers/settings_provider.dart';
import 'package:itqan/l10n/app_localizations.dart';

class AuditLogScreen extends ConsumerStatefulWidget {
  const AuditLogScreen({super.key});

  @override
  ConsumerState<AuditLogScreen> createState() => _AuditLogScreenState();
}

class _AuditLogScreenState extends ConsumerState<AuditLogScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(auditLogNotifierProvider.notifier).loadMore();
    }
  }

  String _formatTableArabic(String table, AppLocalizations l10n) {
    return switch (table) {
      'attendance' => l10n.tableAttendance,
      'recitations' => l10n.tableRecitations,
      'students' => l10n.tableStudents,
      'classes' => l10n.tableClasses,
      _ => table,
    };
  }

  String _formatActionArabic(String action, AppLocalizations l10n) {
    return switch (action.toUpperCase()) {
      'UPDATE' => l10n.actionUpdate,
      'DELETE' => l10n.actionDelete,
      'INSERT' => l10n.actionInsert,
      _ => action,
    };
  }

  Color _actionColor(String action) {
    return switch (action.toUpperCase()) {
      'UPDATE' => Colors.amber.shade900,
      'DELETE' => Colors.red.shade700,
      'INSERT' => AppTheme.primaryGreen,
      _ => Colors.blueGrey,
    };
  }

  String _formatAlgiersTime(DateTime utcTime) {
    // Algeria is UTC+1 year-round (no daylight saving time)
    final algiersTime = utcTime.toUtc().add(const Duration(hours: 1));
    return DateFormat('yyyy-MM-dd  hh:mm a', 'ar').format(algiersTime);
  }

  void _showDiffBottomSheet(
    BuildContext context,
    AuditLogModel log,
    AppLocalizations l10n,
  ) {
    final oldData = log.oldData ?? {};
    final newData = log.newData ?? {};

    // Collect all unique keys excluding technical IDs and noise
    final ignoredKeys = {'id', 'created_at', 'updated_at', 'at'};
    final allKeys = <String>{...oldData.keys, ...newData.keys}
      ..removeWhere((k) => ignoredKeys.contains(k));

    final diffs = <({String key, dynamic oldVal, dynamic newVal})>[];
    for (final k in allKeys) {
      final o = oldData[k];
      final n = newData[k];
      if (o != n) {
        diffs.add((key: k, oldVal: o, newVal: n));
      }
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: DraggableScrollableSheet(
            initialChildSize: 0.6,
            minChildSize: 0.4,
            maxChildSize: 0.9,
            expand: false,
            builder: (_, scrollController) {
              final theme = Theme.of(context);
              final isDark = theme.brightness == Brightness.dark;
              final colorScheme = theme.colorScheme;

              return Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: isDark
                              ? colorScheme.outlineVariant
                              : Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Icon(
                          Icons.change_circle_rounded,
                          color: _actionColor(log.action),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          l10n.auditDetailsTitle,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isDark
                                ? colorScheme.primary
                                : AppTheme.primaryGreenDark,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.auditLogEntrySubtitle(
                        _formatTableArabic(log.tableName, l10n),
                        _formatActionArabic(log.action, l10n),
                        log.actorName,
                      ),
                      style: TextStyle(
                        fontSize: 13,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const Divider(height: 24),
                    Expanded(
                      child: diffs.isEmpty
                          ? Center(
                              child: Text(
                                l10n.noChangesDetected,
                                style: TextStyle(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            )
                          : ListView.separated(
                              controller: scrollController,
                              itemCount: diffs.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (_, idx) {
                                final d = diffs[idx];
                                return Card(
                                  elevation: 0,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .surfaceContainerHighest
                                      .withValues(alpha: 0.4),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    side: BorderSide(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .outlineVariant,
                                    ),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          d.key,
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                            color: isDark
                                                ? colorScheme.primary
                                                : AppTheme.primaryGreenDark,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        if (d.oldVal != null)
                                          Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                '${l10n.oldValue}: ',
                                                style: TextStyle(
                                                  color: isDark
                                                      ? const Color(0xFFEF5350)
                                                      : Colors.red.shade700,
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 13,
                                                ),
                                              ),
                                              Expanded(
                                                child: Text(
                                                  d.oldVal.toString(),
                                                  style: TextStyle(
                                                    color: isDark
                                                        ? const Color(
                                                            0xFFFFB4AB,
                                                          )
                                                        : Colors.red.shade900,
                                                    fontSize: 13,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        if (d.newVal != null) ...[
                                          const SizedBox(height: 4),
                                          Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                '${l10n.newValue}: ',
                                                style: TextStyle(
                                                  color: isDark
                                                      ? colorScheme.primary
                                                      : AppTheme
                                                            .primaryGreenDark,
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 13,
                                                ),
                                              ),
                                              Expanded(
                                                child: Text(
                                                  d.newVal.toString(),
                                                  style: TextStyle(
                                                    color: isDark
                                                        ? colorScheme.primary
                                                        : AppTheme
                                                              .primaryGreenDark,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 13,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final auditStateAsync = ref.watch(auditLogNotifierProvider);
    final tableFilter = ref.watch(auditLogTableFilterProvider);
    final dateRange = ref.watch(auditLogDateRangeProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.auditLogTitle),
        actions: [
          IconButton(
            tooltip: l10n.refresh,
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () =>
                ref.read(auditLogNotifierProvider.notifier).refresh(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Row 1: Tables
          Container(
            color: Theme.of(context).cardColor,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildTableChip(
                    label: l10n.allTables,
                    isSelected: tableFilter == null,
                    onTap: () =>
                        ref.read(auditLogTableFilterProvider.notifier).state =
                            null,
                  ),
                  const SizedBox(width: 8),
                  _buildTableChip(
                    label: l10n.tableAttendance,
                    isSelected: tableFilter == 'attendance',
                    onTap: () =>
                        ref.read(auditLogTableFilterProvider.notifier).state =
                            'attendance',
                  ),
                  const SizedBox(width: 8),
                  _buildTableChip(
                    label: l10n.tableRecitations,
                    isSelected: tableFilter == 'recitations',
                    onTap: () =>
                        ref.read(auditLogTableFilterProvider.notifier).state =
                            'recitations',
                  ),
                  const SizedBox(width: 8),
                  _buildTableChip(
                    label: l10n.tableStudents,
                    isSelected: tableFilter == 'students',
                    onTap: () =>
                        ref.read(auditLogTableFilterProvider.notifier).state =
                            'students',
                  ),
                  const SizedBox(width: 8),
                  _buildTableChip(
                    label: l10n.tableClasses,
                    isSelected: tableFilter == 'classes',
                    onTap: () =>
                        ref.read(auditLogTableFilterProvider.notifier).state =
                            'classes',
                  ),
                ],
              ),
            ),
          ),

          // Filter Row 2: Date Range
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            color: Theme.of(context).colorScheme.surfaceContainerHighest
                .withValues(alpha: 0.5),
            child: Row(
              children: [
                const Icon(Icons.date_range_rounded, size: 18),
                const SizedBox(width: 8),
                Text(
                  dateRange != null
                      ? DatePeriodHelper.formatDateRange(
                          dateRange.start,
                          dateRange.end,
                        )
                      : l10n.allTimeRange,
                  style: const TextStyle(fontSize: 13),
                ),
                const Spacer(),
                if (dateRange != null)
                  IconButton(
                    icon: const Icon(Icons.clear_rounded, size: 18),
                    tooltip: l10n.clearDateFilter,
                    onPressed: () =>
                        ref.read(auditLogDateRangeProvider.notifier).state =
                            null,
                  ),
                TextButton.icon(
                  onPressed: () async {
                    final picked = await showDateRangePicker(
                      context: context,
                      initialDateRange: dateRange,
                      firstDate: DateTime(2024),
                      lastDate: DatePeriodHelper.schoolToday(),
                      locale: const Locale('ar'),
                    );
                    if (picked != null && context.mounted) {
                      ref.read(auditLogDateRangeProvider.notifier).state =
                          picked;
                    }
                  },
                  icon: const Icon(Icons.filter_alt_rounded, size: 16),
                  label: Text(l10n.filterByDateRange),
                ),
              ],
            ),
          ),

          // Records List
          Expanded(
            child: auditStateAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => AppErrorView(
                error: err,
                onRetry: () =>
                    ref.read(auditLogNotifierProvider.notifier).refresh(),
              ),
              data: (state) {
                if (state.records.isEmpty) {
                  return EmptyStateWidget(
                    icon: Icons.history_edu_rounded,
                    title: l10n.noAuditRecords,
                    subtitle: l10n.noAuditRecordsSubtitle,
                  );
                }

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: state.records.length + (state.hasMore ? 1 : 0),
                  itemBuilder: (ctx, idx) {
                    if (idx == state.records.length) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }

                    final log = state.records[idx];
                    final color = _actionColor(log.action);
                    final actionLabel = _formatActionArabic(log.action, l10n);
                    final tableLabel = _formatTableArabic(log.tableName, l10n);
                    final timeStr = _formatAlgiersTime(log.at);

                    final theme = Theme.of(context);
                    final isDark = theme.brightness == Brightness.dark;
                    final colorScheme = theme.colorScheme;

                    return Card(
                      elevation: 0,
                      color: isDark ? colorScheme.surfaceContainerHigh : null,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: isDark
                              ? colorScheme.outlineVariant
                              : Colors.grey.shade200,
                        ),
                      ),
                      child: InkWell(
                        onTap: () => _showDiffBottomSheet(context, log, l10n),
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: color.withValues(
                                        alpha: isDark ? 0.22 : 0.15,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: color.withValues(
                                          alpha: isDark ? 0.45 : 0.3,
                                        ),
                                      ),
                                    ),
                                    child: Text(
                                      actionLabel,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                        color: color,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    tableLabel,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                      color: colorScheme.onSurface,
                                    ),
                                  ),
                                  const Spacer(),
                                  Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    size: 14,
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Icon(
                                    Icons.person_outline_rounded,
                                    size: 16,
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    log.actorName,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: colorScheme.onSurface,
                                    ),
                                  ),
                                  const Spacer(),
                                  Icon(
                                    Icons.access_time_rounded,
                                    size: 16,
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    timeStr,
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

  Widget _buildTableChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      height: 48,
      child: FilterChip(
        label: Text(
          label,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? Colors.white : null,
          ),
        ),
        selected: isSelected,
        selectedColor: AppTheme.primaryGreen,
        checkmarkColor: Colors.white,
        onSelected: (_) => onTap(),
      ),
    );
  }
}
