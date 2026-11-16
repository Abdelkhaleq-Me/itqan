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
    final result = await showDialog<({DateTime date, String label})>(
      context: context,
      builder: (ctx) => const _AddHolidayDialog(),
    );

    if (!context.mounted) return;

    if (result != null) {
      try {
        await ref
            .read(holidaysProvider.notifier)
            .addHoliday(result.date, result.label);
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
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(l10n.confirmDeleteHolidayTitle),
        content: Text(
          l10n.confirmDeleteHolidayMessage(
            holiday.label,
            DatePeriodHelper.formatArabic(holiday.holidayDate),
          ),
        ),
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
        await ref
            .read(holidaysProvider.notifier)
            .deleteHoliday(holiday.holidayDate);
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
              final dateStr = DatePeriodHelper.formatArabic(h.holidayDate);

              return Card(
                elevation: 0,
                color: isDark ? colorScheme.surfaceContainerHigh : null,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: isDark
                      ? BorderSide(color: colorScheme.outlineVariant)
                      : BorderSide.none,
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  leading: CircleAvatar(
                    backgroundColor: isDark
                        ? colorScheme.primaryContainer
                        : AppTheme.primaryGreen.withValues(alpha: 0.1),
                    child: Icon(
                      Icons.beach_access_rounded,
                      color: isDark
                          ? colorScheme.primary
                          : AppTheme.primaryGreen,
                      size: 20,
                    ),
                  ),
                  title: Text(
                    h.label,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  subtitle: Text(
                    dateStr,
                    style: TextStyle(color: colorScheme.onSurfaceVariant),
                  ),
                  trailing: IconButton(
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      color: isDark
                          ? const Color(0xFFEF5350)
                          : Colors.red.shade600,
                    ),
                    tooltip: l10n.actionDelete,
                    onPressed: () => _confirmDelete(context, ref, h, l10n),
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

class _AddHolidayDialog extends StatefulWidget {
  const _AddHolidayDialog();

  @override
  State<_AddHolidayDialog> createState() => _AddHolidayDialogState();
}

class _AddHolidayDialogState extends State<_AddHolidayDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _labelController;
  DateTime _selectedDate = DatePeriodHelper.schoolToday();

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
            Icons.beach_access_rounded,
            color: isDark ? colorScheme.primary : AppTheme.primaryGreen,
          ),
          const SizedBox(width: 8),
          Text(l10n.addHoliday, style: TextStyle(color: colorScheme.onSurface)),
        ],
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _labelController,
              decoration: InputDecoration(
                labelText: l10n.holidayLabel,
                hintText: l10n.holidayLabelHint,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'يرجى إدخال اسم العطلة';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                l10n.holidayDateLabel,
                style: TextStyle(color: colorScheme.onSurface),
              ),
              subtitle: Text(
                DatePeriodHelper.formatArabic(_selectedDate),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isDark
                      ? colorScheme.primary
                      : AppTheme.primaryGreenDark,
                ),
              ),
              trailing: IconButton(
                icon: const Icon(Icons.calendar_today_rounded),
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2035),
                    locale: const Locale('ar'),
                  );
                  if (!mounted) return;
                  if (picked != null) {
                    setState(() => _selectedDate = picked);
                  }
                },
              ),
            ),
          ],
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
              Navigator.of(
                context,
              ).pop((date: _selectedDate, label: _labelController.text.trim()));
            }
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
