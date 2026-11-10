import 'package:itqan/core/errors/network_exceptions.dart';
import 'package:itqan/l10n/app_localizations.dart';

/// Helper to map database and network exceptions to friendly Arabic messages.
class ErrorHelpers {
  /// Maps an exception or error message to a user-facing Arabic string.
  static String mapDatabaseError(dynamic error, AppLocalizations l10n) {
    return NetworkErrorMapper.toArabicMessage(error, l10n: l10n);
  }
}
