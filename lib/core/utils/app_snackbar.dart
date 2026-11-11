import 'package:flutter/material.dart';
import 'package:itqan/core/theme/app_theme.dart';
import 'package:itqan/l10n/app_localizations.dart';

/// Centralized SnackBar utility for top-aligned network error alerts and success notices.
class AppSnackBar {
  /// Displays an RTL floating SnackBar positioned at the top of the screen
  /// with the Arabic error message and an immediate retry action button.
  static void showTopErrorWithRetry(
    BuildContext context, {
    required String message,
    VoidCallback? onRetry,
    String? retryLabel,
    Duration duration = const Duration(seconds: 7),
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();

    final l10n = AppLocalizations.of(context);
    final topPadding = MediaQuery.paddingOf(context).top;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final calculatedBottom = screenHeight - topPadding - 110;
    final safeBottom = calculatedBottom > 50 ? calculatedBottom : 50.0;

    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(bottom: safeBottom, left: 16, right: 16),
        backgroundColor: const Color(0xFFC0392B), // Clear red
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: duration,
        content: Directionality(
          textDirection: TextDirection.rtl,
          child: Row(
            children: [
              const Icon(Icons.wifi_off_rounded, color: Colors.white, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        action: onRetry != null
            ? SnackBarAction(
                label: retryLabel ?? (l10n?.resendAction ?? 'إعادة الإرسال'),
                textColor: const Color(
                  0xFFFFE082,
                ), // Soft amber for high contrast
                onPressed: onRetry,
              )
            : null,
      ),
    );
  }

  /// Displays an RTL floating SnackBar positioned at the top of the screen without retry action.
  static void showTopError(
    BuildContext context, {
    required String message,
    Duration duration = const Duration(seconds: 5),
  }) {
    showTopErrorWithRetry(context, message: message, duration: duration);
  }

  /// Displays standard success SnackBar.
  static void showSuccess(
    BuildContext context, {
    required String message,
    Duration duration = const Duration(seconds: 3),
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();

    messenger.showSnackBar(
      SnackBar(
        backgroundColor: AppTheme.primaryGreen,
        duration: duration,
        content: Directionality(
          textDirection: TextDirection.rtl,
          child: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: Colors.white),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
