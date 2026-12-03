import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/core/errors/network_exceptions.dart';
import 'package:itqan/core/theme/app_theme.dart';
import 'package:itqan/core/utils/app_snackbar.dart';
import 'package:itqan/core/utils/date_period_helper.dart';
import 'package:itqan/core/widgets/app_error_view.dart';
import 'package:itqan/core/widgets/empty_state_widget.dart';
import 'package:itqan/features/settings/domain/models/holiday_model.dart';
import 'package:itqan/features/settings/presentation/providers/settings_provider.dart';
import 'package:itqan/l10n/app_localizations.dart';

class HolidaysScreen extends ConsumerWidget {
  const HolidaysScreen({super.key});

  Future<void> _showAddHolidayDialog(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) async {
    final result = await showDialog<HolidayModel>(
      context: context,
      builder: (ctx) => const _HolidayFormDialog(),
    );

    if (!context.mounted) return;

    if (result != null) {
      try {
        await ref.read(holidaysProvider.notifier).saveHoliday(result);
        if (context.mounted) {
          AppSnackBar.showSuccess(context, message: l10n.holidayAddedSuccess);
        }
      } catch (e) {
        if (context.mounted) {
          AppSnackBar.showTopError(
            context,
            message: NetworkErrorMapper.toArabicMessage(e, l10n: l10n),
          );
        }
      }
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    HolidayModel holiday,
    AppLocalizations l10n,
  ) async {
    final String message;
    if (holiday.isAnnual) {
      message = l10n.confirmDeleteHolidayMessageAnnual(
        holiday.label,
        DatePeriodHelper.formatArabicDayMonth(holiday.startDate),
      );
    } else if (holiday.isMultiDay) {
      message = l10n.confirmDeleteHolidayMessageRange(
        holiday.label,
        DatePeriodHelper.formatArabic(holiday.startDate),
        DatePeriodHelper.formatArabic(holiday.endDate),
        holiday.durationDays,
      );
    } else {
      message = l10n.confirmDeleteHolidayMessage(
        holiday.label,
        DatePeriodHelper.formatArabic(holiday.startDate),
      );
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(l10n.confirmDeleteHolidayTitle),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.actionDelete),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      try {
        await ref.read(holidaysProvider.notifier).deleteHolidayModel(holiday);
        if (context.mounted) {
          AppSnackBar.showSuccess(context, message: l10n.holidayDeletedSuccess);
        }
      } catch (e) {
        if (context.mounted) {
          AppSnackBar.showTopError(
            context,
            message: NetworkErrorMapper.toArabicMessage(e, l10n: l10n),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final holidaysAsync = ref.watch(holidaysProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.holidaysTitle),
        actions: [
          IconButton(
            tooltip: l10n.refresh,
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.read(holidaysProvider.notifier).refresh(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddHolidayDialog(context, ref, l10n),
        backgroundColor: isDark ? colorScheme.primary : AppTheme.primaryGreen,
        foregroundColor: isDark ? colorScheme.onPrimary : Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.addHoliday),
      ),
      body: holidaysAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => AppErrorView(
          error: err,
          onRetry: () => ref.read(holidaysProvider.notifier).refresh(),
        ),
        data: (holidays) {
          if (holidays.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.beach_access_rounded,
              title: l10n.noHolidaysFound,
              subtitle: l10n.noHolidaysFoundSubtitle,
              actionLabel: l10n.addHoliday,
              actionIcon: Icons.add_rounded,
              onAction: () => _showAddHolidayDialog(context, ref, l10n),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
            itemCount: holidays.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (ctx, idx) {
              final h = holidays[idx];

              final String dateSubtitle;
              if (h.isAnnual) {
                dateSubtitle = l10n.holidayAnnualEveryYear(
                  DatePeriodHelper.formatArabicDayMonth(h.startDate),
                );
              } else if (h.isMultiDay) {
                dateSubtitle =
                    '${DatePeriodHelper.formatDateRange(h.startDate, h.endDate)} • ${l10n.holidayDurationDays(h.durationDays)}';
              } else {
                dateSubtitle = DatePeriodHelper.formatArabic(h.startDate);
              }

              final Color badgeColor = h.isAnnual
                  ? Colors.deepPurple
                  : h.isMultiDay
                  ? Colors.teal
                  : (isDark ? colorScheme.primary : AppTheme.primaryGreen);

              final IconData leadingIcon = h.isAnnual
                  ? Icons.repeat_rounded
                  : h.isMultiDay
                  ? Icons.date_range_rounded
                  : Icons.beach_access_rounded;

              return Card(
                elevation: 0,
                color: isDark ? colorScheme.surfaceContainerHigh : null,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: isDark
                      ? BorderSide(color: colorScheme.outlineVariant)
                      : BorderSide.none,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: badgeColor.withValues(alpha: 0.15),
                        child: Icon(leadingIcon, color: badgeColor, size: 22),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    h.label,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                      color: colorScheme.onSurface,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                if (h.isAnnual)
                                  _BadgeChip(
                                    label: l10n.holidayAnnualBadge,
                                    icon: Icons.repeat_rounded,
                                    color: Colors.deepPurple,
                                  )
                                else if (h.isMultiDay)
                                  _BadgeChip(
                                    label: l10n.holidayExtendedBadge(
                                      h.durationDays,
                                    ),
                                    icon: Icons.date_range_rounded,
                                    color: Colors.teal,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              dateSubtitle,
                              style: TextStyle(
                                color: colorScheme.onSurfaceVariant,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.delete_outline_rounded,
                          color: isDark
                              ? const Color(0xFFEF5350)
                              : Colors.red.shade600,
                        ),
                        tooltip: l10n.actionDelete,
                        onPressed: () => _confirmDelete(context, ref, h, l10n),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _BadgeChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;

  const _BadgeChip({
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _HolidayFormDialog extends StatefulWidget {
  const _HolidayFormDialog();

  @override
  State<_HolidayFormDialog> createState() => _HolidayFormDialogState();
}

class _HolidayFormDialogState extends State<_HolidayFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _labelController;
  bool _isMultiDay = false;
  bool _isAnnual = false;
  DateTime _startDate = DatePeriodHelper.schoolToday();
  DateTime _endDate = DatePeriodHelper.schoolToday();

  @override
  void initState() {
    super.initState();
    _labelController = TextEditingController();
  }

  @override
  void dispose() {
    _labelController.dispose();
    super.dispose();
  }

  int get _calculatedDays {
    if (!_isMultiDay) return 1;
    final s = DateTime(_startDate.year, _startDate.month, _startDate.day);
    final e = DateTime(_endDate.year, _endDate.month, _endDate.day);
    return e.difference(s).inDays + 1;
  }

  void _applyPreset({
    required String label,
    required bool isMultiDay,
    required bool isAnnual,
    int? month,
    int? day,
    int daysCount = 1,
  }) {
    setState(() {
      _labelController.text = label;
      _isMultiDay = isMultiDay;
      _isAnnual = isAnnual;

      final now = DatePeriodHelper.schoolToday();
      if (month != null && day != null) {
        _startDate = DateTime(now.year, month, day);
        _endDate = _startDate;
      } else if (isMultiDay && daysCount > 1) {
        _startDate = now;
        _endDate = now.add(Duration(days: daysCount - 1));
      } else {
        _startDate = now;
        _endDate = now;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;

    return AlertDialog(
      backgroundColor: isDark ? colorScheme.surfaceContainerHigh : null,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          Icon(
            _isAnnual
                ? Icons.repeat_rounded
                : _isMultiDay
                ? Icons.date_range_rounded
                : Icons.beach_access_rounded,
            color: isDark ? colorScheme.primary : AppTheme.primaryGreen,
          ),
          const SizedBox(width: 8),
          Text(l10n.addHoliday, style: TextStyle(color: colorScheme.onSurface)),
        ],
      ),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Quick presets
                Text(
                  l10n.holidayQuickPresets,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 6),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ActionChip(
                        avatar: const Icon(Icons.date_range_rounded, size: 16),
                        label: Text(l10n.holidayPresetEidFitr),
                        onPressed: () => _applyPreset(
                          label: l10n.holidayPresetEidFitr,
                          isMultiDay: true,
                          isAnnual: false,
                          daysCount: 5,
                        ),
                      ),
                      const SizedBox(width: 6),
                      ActionChip(
                        avatar: const Icon(Icons.date_range_rounded, size: 16),
                        label: Text(l10n.holidayPresetEidAdha),
                        onPressed: () => _applyPreset(
                          label: l10n.holidayPresetEidAdha,
                          isMultiDay: true,
                          isAnnual: false,
                          daysCount: 5,
                        ),
                      ),
                      const SizedBox(width: 6),
                      ActionChip(
                        avatar: const Icon(Icons.repeat_rounded, size: 16),
                        label: Text(l10n.holidayPresetIndependence),
                        onPressed: () => _applyPreset(
                          label: l10n.holidayIndependenceTitle,
                          isMultiDay: false,
                          isAnnual: true,
                          month: 7,
                          day: 5,
                        ),
                      ),
                      const SizedBox(width: 6),
                      ActionChip(
                        avatar: const Icon(Icons.repeat_rounded, size: 16),
                        label: Text(l10n.holidayPresetRevolution),
                        onPressed: () => _applyPreset(
                          label: l10n.holidayRevolutionTitle,
                          isMultiDay: false,
                          isAnnual: true,
                          month: 11,
                          day: 1,
                        ),
                      ),
                      const SizedBox(width: 6),
                      ActionChip(
                        avatar: const Icon(Icons.repeat_rounded, size: 16),
                        label: Text(l10n.holidayPresetLabor),
                        onPressed: () => _applyPreset(
                          label: l10n.holidayLaborTitle,
                          isMultiDay: false,
                          isAnnual: true,
                          month: 5,
                          day: 1,
                        ),
                      ),
                      const SizedBox(width: 6),
                      ActionChip(
                        avatar: const Icon(Icons.repeat_rounded, size: 16),
                        label: Text(l10n.holidayPresetNewYear),
                        onPressed: () => _applyPreset(
                          label: l10n.holidayNewYearTitle,
                          isMultiDay: false,
                          isAnnual: true,
                          month: 1,
                          day: 1,
                        ),
                      ),
                      const SizedBox(width: 6),
                      ActionChip(
                        avatar: const Icon(Icons.repeat_rounded, size: 16),
                        label: Text(l10n.holidayPresetYennayer),
                        onPressed: () => _applyPreset(
                          label: l10n.holidayYennayerTitle,
                          isMultiDay: false,
                          isAnnual: true,
                          month: 1,
                          day: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Holiday label
                TextFormField(
                  controller: _labelController,
                  decoration: InputDecoration(
                    labelText: l10n.holidayLabel,
                    hintText: l10n.holidayLabelHint,
                    prefixIcon: const Icon(Icons.edit_note_rounded),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return l10n.holidayNameRequired;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Holiday duration type: single day vs multi-day
                SegmentedButton<bool>(
                  segments: [
                    ButtonSegment(
                      value: false,
                      label: Text(l10n.holidayTypeSingleDay),
                      icon: const Icon(Icons.calendar_today_rounded),
                    ),
                    ButtonSegment(
                      value: true,
                      label: Text(l10n.holidayTypeMultiDay),
                      icon: const Icon(Icons.date_range_rounded),
                    ),
                  ],
                  selected: {_isMultiDay},
                  onSelectionChanged: (selected) {
                    setState(() {
                      _isMultiDay = selected.first;
                      if (!_isMultiDay) {
                        _endDate = _startDate;
                      } else if (_endDate.isBefore(_startDate) ||
                          _endDate == _startDate) {
                        _endDate = _startDate.add(const Duration(days: 2));
                      }
                    });
                  },
                ),
                const SizedBox(height: 12),

                // Annual Recurring switch
                SwitchListTile(
                  tileColor: isDark
                      ? colorScheme.surfaceContainerHighest
                      : colorScheme.surfaceContainerLow,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 2,
                  ),
                  title: Text(
                    l10n.holidayIsAnnual,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  subtitle: Text(
                    l10n.holidayIsAnnualSubtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  value: _isAnnual,
                  onChanged: (val) => setState(() => _isAnnual = val),
                ),
                const SizedBox(height: 14),

                // Date pickers
                if (!_isMultiDay) ...[
                  // Single Day picker
                  ListTile(
                    tileColor: isDark
                        ? colorScheme.surfaceContainerHighest
                        : colorScheme.surfaceContainerLow,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    title: Text(
                      l10n.holidayDateLabel,
                      style: TextStyle(
                        fontSize: 13,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    subtitle: Text(
                      _isAnnual
                          ? DatePeriodHelper.formatArabicDayMonth(_startDate)
                          : DatePeriodHelper.formatArabic(_startDate),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: isDark
                            ? colorScheme.primary
                            : AppTheme.primaryGreenDark,
                      ),
                    ),
                    trailing: const Icon(Icons.calendar_month_rounded),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _startDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2035),
                        locale: const Locale('ar'),
                      );
                      if (!mounted) return;
                      if (picked != null) {
                        setState(() {
                          _startDate = picked;
                          _endDate = picked;
                        });
                      }
                    },
                  ),
                ] else ...[
                  // Multi Day: Start Date & End Date
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: _startDate,
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2035),
                              locale: const Locale('ar'),
                            );
                            if (!mounted) return;
                            if (picked != null) {
                              setState(() {
                                _startDate = picked;
                                if (_endDate.isBefore(_startDate)) {
                                  _endDate = _startDate.add(
                                    const Duration(days: 2),
                                  );
                                }
                              });
                            }
                          },
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? colorScheme.surfaceContainerHighest
                                  : colorScheme.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.holidayStartDate,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  DatePeriodHelper.formatArabic(_startDate),
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                    color: isDark
                                        ? colorScheme.primary
                                        : AppTheme.primaryGreenDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: _endDate.isBefore(_startDate)
                                  ? _startDate
                                  : _endDate,
                              firstDate: _startDate,
                              lastDate: DateTime(2035),
                              locale: const Locale('ar'),
                            );
                            if (!mounted) return;
                            if (picked != null) {
                              setState(() => _endDate = picked);
                            }
                          },
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? colorScheme.surfaceContainerHighest
                                  : colorScheme.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.holidayEndDate,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  DatePeriodHelper.formatArabic(_endDate),
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                    color: isDark
                                        ? colorScheme.primary
                                        : AppTheme.primaryGreenDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.teal.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          size: 16,
                          color: Colors.teal,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          l10n.holidayDurationDays(_calculatedDays),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.teal,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: isDark
                ? colorScheme.primary
                : AppTheme.primaryGreen,
            foregroundColor: isDark ? colorScheme.onPrimary : Colors.white,
          ),
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.of(context).pop(
                HolidayModel(
                  label: _labelController.text.trim(),
                  startDate: _startDate,
                  endDate: _isMultiDay ? _endDate : _startDate,
                  isAnnual: _isAnnual,
                ),
              );
            }
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
