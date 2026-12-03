import 'package:flutter/material.dart';
import 'package:itqan/core/design_system/tokens.dart';
import 'package:itqan/l10n/app_localizations.dart';

enum AppSnackbarType { success, error, warning, info }

/// Floating snackbar component providing clear Arabic feedback and optional undo actions.
abstract final class AppSnackbar {
  static void show(
    BuildContext context, {
    required String message,
    AppSnackbarType type = AppSnackbarType.info,
    String? undoLabel,
    VoidCallback? onUndo,
    Duration duration = const Duration(seconds: 4),
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();

    final (bgColor, fgColor, icon) = _resolveStyle(type);

    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: duration,
        shape: const RoundedRectangleBorder(borderRadius: AppRadii.md),
        backgroundColor: bgColor,
        content: Row(
          children: [
            Icon(icon, color: fgColor, size: 20),
            const SizedBox(width: AppSpacing.sm + 2),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  fontFamily: AppTypography.fontFamily,
                  color: fgColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
        action: onUndo != null
            ? SnackBarAction(
                label:
                    undoLabel ??
                    AppLocalizations.of(context)?.undoAction ??
                    'تراجع',
                textColor: fgColor,
                onPressed: onUndo,
              )
            : null,
      ),
    );
  }

  static void showSuccess(
    BuildContext context, {
    required String message,
    VoidCallback? onUndo,
  }) {
    show(
      context,
      message: message,
      type: AppSnackbarType.success,
      onUndo: onUndo,
    );
  }

  static void showError(
    BuildContext context, {
    required String message,
    VoidCallback? onRetry,
  }) {
    final l10n = AppLocalizations.of(context);
    show(
      context,
      message: message,
      type: AppSnackbarType.error,
      undoLabel: onRetry != null ? (l10n?.retry ?? 'إعادة المحاولة') : null,
      onUndo: onRetry,
    );
  }

  static void showWarning(BuildContext context, {required String message}) {
    show(context, message: message, type: AppSnackbarType.warning);
  }

  static void showInfo(BuildContext context, {required String message}) {
    show(context, message: message);
  }

  static (Color, Color, IconData) _resolveStyle(AppSnackbarType type) {
    switch (type) {
      case AppSnackbarType.success:
        return (AppColors.present, Colors.white, Icons.check_circle_rounded);
      case AppSnackbarType.error:
        return (AppColors.danger, Colors.white, Icons.error_outline_rounded);
      case AppSnackbarType.warning:
        return (AppColors.warning, Colors.white, Icons.warning_amber_rounded);
      case AppSnackbarType.info:
        return (
          AppColors.headerEmerald,
          Colors.white,
          Icons.info_outline_rounded,
        );
    }
  }
}
