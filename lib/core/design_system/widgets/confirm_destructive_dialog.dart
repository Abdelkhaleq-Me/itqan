import 'package:flutter/material.dart';
import 'package:itqan/core/design_system/widgets/app_dialog.dart';
import 'package:itqan/l10n/app_localizations.dart';

/// Specialized dialog protecting dangerous/destructive actions
/// (e.g. archiving a student, deleting records) behind a prominent confirmation.
abstract final class ConfirmDestructiveDialog {
  static Future<bool> show({
    required BuildContext context,
    required String title,
    required String message,
    String? confirmLabel,
    String? cancelLabel,
  }) async {
    final l10n = AppLocalizations.of(context);
    final result = await AppDialog.show<bool>(
      context: context,
      title: title,
      message: message,
      icon: Icons.warning_amber_rounded,
      confirmLabel:
          confirmLabel ?? l10n?.destructiveConfirmAction ?? 'تأكيد الإجراء',
      cancelLabel: cancelLabel ?? l10n?.cancel ?? 'إلغاء',
      isDestructive: true,
      onConfirm: () => Navigator.of(context).pop(true),
      onCancel: () => Navigator.of(context).pop(false),
    );
    return result ?? false;
  }
}
