import 'package:flutter/material.dart';
import 'package:itqan/core/constants/app_constants.dart';
import 'package:itqan/core/errors/network_exceptions.dart';
import 'package:itqan/l10n/app_localizations.dart';

/// Reusable, RTL-compliant error and retry widget.
/// Displays an informative Arabic error message, visual indicator, and
/// a prominent retry button with a touch target >= 48dp.
class AppErrorView extends StatelessWidget {
  final dynamic error;
  final String? message;
  final String? title;
  final VoidCallback? onRetry;
  final bool isCompact;
  final IconData? icon;

  const AppErrorView({
    super.key,
    this.error,
    this.message,
    this.title,
    this.onRetry,
    this.isCompact = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final resolvedMessage =
        message ??
        (error != null
            ? NetworkErrorMapper.toArabicMessage(error, l10n: l10n)
            : l10n?.errorUnknown ?? 'حدث خطأ غير متوقع. يرجى المحاولة لاحقاً.');

    final isNetwork = error != null
        ? NetworkErrorMapper.isNetworkOrTimeout(error)
        : false;

    final resolvedIcon =
        icon ??
        (isNetwork ? Icons.wifi_off_rounded : Icons.error_outline_rounded);

    final resolvedTitle =
        title ??
        (isNetwork ? 'تعذر الاتصال بالخادم' : 'حدث خطأ أثناء تحميل البيانات');

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final content = Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: EdgeInsets.all(isCompact ? 16.0 : 24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(isCompact ? 12 : 16),
              decoration: BoxDecoration(
                color: isDark
                    ? colorScheme.errorContainer.withValues(alpha: 0.3)
                    : colorScheme.errorContainer.withValues(alpha: 0.6),
                shape: BoxShape.circle,
              ),
              child: Icon(
                resolvedIcon,
                size: isCompact ? 32 : 48,
                color: colorScheme.error,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              resolvedTitle,
              style: TextStyle(
                fontSize: isCompact ? 16 : 18,
                fontWeight: FontWeight.bold,
                color: isDark
                    ? colorScheme.error
                    : colorScheme.onErrorContainer,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              resolvedMessage,
              style: TextStyle(
                fontSize: isCompact ? 13 : 14,
                color: colorScheme.onSurfaceVariant,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 20),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorScheme.primary,
                  foregroundColor: colorScheme.onPrimary,
                  minimumSize: const Size(160, AppConstants.minTouchTargetSize),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 1,
                ),
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 20),
                label: Text(
                  l10n?.retry ?? 'إعادة المحاولة',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );

    if (isCompact) {
      return Card(
        color: Colors.red.shade50.withValues(alpha: 0.4),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Colors.red.shade100),
        ),
        child: content,
      );
    }

    return Center(child: SingleChildScrollView(child: content));
  }
}
