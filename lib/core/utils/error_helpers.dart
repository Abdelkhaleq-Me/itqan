import 'package:itqan/l10n/app_localizations.dart';

/// Helper to map database and network exceptions to friendly Arabic messages.
class ErrorHelpers {
  /// Maps an exception or error message to a user-facing Arabic string.
  static String mapDatabaseError(dynamic error, AppLocalizations l10n) {
    final raw = error?.toString() ?? '';

    if (raw.contains('لا يمكن تسجيل تاريخ مستقبلي') ||
        raw.contains('future date') ||
        raw.contains('future_date')) {
      return l10n.errorFutureDate;
    }

    if (raw.contains('غير مصرح') ||
        raw.contains('JWT') ||
        raw.contains('permission denied')) {
      return 'غير مصرح لك بإتمام هذه العملية.';
    }

    // Clean up Exception: prefixes if present
    final clean = raw.replaceAll('Exception: ', '').trim();
    if (clean.isNotEmpty) {
      return clean;
    }

    return l10n.errorUnknown;
  }
}
