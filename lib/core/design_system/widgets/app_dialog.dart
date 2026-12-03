import 'package:flutter/material.dart';
import 'package:itqan/core/design_system/tokens.dart';
import 'package:itqan/core/design_system/widgets/app_button.dart';
import 'package:itqan/l10n/app_localizations.dart';

/// Modal dialog styled with rounded corners and consistent Arabic action ergonomics.
class AppDialog extends StatelessWidget {
  final String title;
  final Widget? content;
  final String? message;
  final IconData? icon;
  final Color? iconColor;
  final String? confirmLabel;
  final VoidCallback? onConfirm;
  final String? cancelLabel;
  final VoidCallback? onCancel;
  final List<Widget>? customActions;
  final bool isDestructive;

  const AppDialog({
    super.key,
    required this.title,
    this.content,
    this.message,
    this.icon,
    this.iconColor,
    this.confirmLabel,
    this.onConfirm,
    this.cancelLabel,
    this.onCancel,
    this.customActions,
    this.isDestructive = false,
  });

  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    String? message,
    Widget? content,
    IconData? icon,
    Color? iconColor,
    String? confirmLabel,
    VoidCallback? onConfirm,
    String? cancelLabel,
    VoidCallback? onCancel,
    bool isDestructive = false,
  }) {
    return showDialog<T>(
      context: context,
      builder: (ctx) => AppDialog(
        title: title,
        message: message,
        content: content,
        icon: icon,
        iconColor: iconColor,
        confirmLabel: confirmLabel,
        onConfirm: onConfirm,
        cancelLabel: cancelLabel,
        onCancel: onCancel,
        isDestructive: isDestructive,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveIconColor =
        iconColor ??
        (isDestructive ? theme.colorScheme.error : theme.colorScheme.primary);

    return AlertDialog(
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.xl),
      titlePadding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.xl,
        AppSpacing.xl,
        AppSpacing.sm,
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.sm,
      ),
      actionsPadding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      title: Row(
        children: [
          if (icon != null) ...[
            Container(
              padding: const EdgeInsets.all(AppSpacing.xs + 2),
              decoration: BoxDecoration(
                color: effectiveIconColor.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: effectiveIconColor, size: 22),
            ),
            const SizedBox(width: AppSpacing.md),
          ],
          Expanded(
            child: Text(
              title,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      content:
          content ??
          (message != null
              ? Text(
                  message!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                )
              : null),
      actions:
          customActions ??
          [
            if (cancelLabel != null || onCancel != null)
              AppButton.text(
                label:
                    cancelLabel ??
                    AppLocalizations.of(context)?.cancel ??
                    'إلغاء',
                onPressed: () {
                  if (onCancel != null) {
                    onCancel!();
                  } else {
                    Navigator.of(context).maybePop(false);
                  }
                },
              ),
            if (confirmLabel != null || onConfirm != null)
              AppButton.filled(
                isFullWidth: false,
                customColor: isDestructive ? theme.colorScheme.error : null,
                label:
                    confirmLabel ??
                    AppLocalizations.of(context)?.confirmAction ??
                    'تأكيد',
                onPressed: () {
                  if (onConfirm != null) {
                    onConfirm!();
                  } else {
                    Navigator.of(context).maybePop(true);
                  }
                },
              ),
          ],
    );
  }
}
