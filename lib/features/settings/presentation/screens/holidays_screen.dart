import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
    final formKey = GlobalKey<FormState>();
    final labelController = TextEditingController();
    DateTime selectedDate = DateTime.now();

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (dialogCtx, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Row(
                children: [
                  const Icon(
                    Icons.beach_access_rounded,
                    color: AppTheme.primaryGreen,
                  ),
                  const SizedBox(width: 8),
                  Text(l10n.addHoliday),
                ],
              ),
              content: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: labelController,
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
                      title: Text(l10n.holidayDateLabel),
                      subtitle: Text(
                        DatePeriodHelper.formatArabic(selectedDate),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryGreenDark,
                        ),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.calendar_today_rounded),
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: dialogCtx,
                            initialDate: selectedDate,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2035),
                            locale: const Locale('ar'),
                          );
                          if (picked != null) {
                            setDialogState(() => selectedDate = picked);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(false),
                  child: Text(l10n.cancel),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.primaryGreen,
                  ),
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      Navigator.of(ctx).pop(true);
                    }
                  },
                  child: Text(l10n.save),
                ),
              ],
            );
          },
        );
      },
    );

    if (result == true) {
      try {
        await ref
            .read(holidaysProvider.notifier)
            .addHoliday(selectedDate, labelController.text.trim());
        if (context.mounted) {
          AppSnackBar.showSuccess(context, message: l10n.holidayAddedSuccess);
        }
      } catch (e) {
        if (context.mounted) {
          AppSnackBar.showTopError(context, message: e.toString());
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

    if (confirmed == true) {
      try {
        await ref
            .read(holidaysProvider.notifier)
            .deleteHoliday(holiday.holidayDate);
        if (context.mounted) {
          AppSnackBar.showSuccess(context, message: l10n.holidayDeletedSuccess);
        }
      } catch (e) {
        if (context.mounted) {
          AppSnackBar.showTopError(context, message: e.toString());
        }
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final holidaysAsync = ref.watch(holidaysProvider);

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
        backgroundColor: AppTheme.primaryGreen,
        foregroundColor: Colors.white,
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
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  leading: CircleAvatar(
                    backgroundColor: AppTheme.primaryGreen.withValues(
                      alpha: 0.1,
                    ),
                    child: const Icon(
                      Icons.beach_access_rounded,
                      color: AppTheme.primaryGreen,
                      size: 20,
                    ),
                  ),
                  title: Text(
                    h.label,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(dateStr),
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: Colors.red,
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
