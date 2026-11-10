import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/core/utils/error_helpers.dart';
import 'package:itqan/l10n/app_localizations.dart';

void main() {
  group('ErrorHelpers', () {
    late AppLocalizations l10n;

    setUpAll(() async {
      l10n = await AppLocalizations.delegate.load(const Locale('ar'));
    });

    test('maps DB future date error to friendly Arabic explanation', () {
      final rawError =
          'PostgrestException(message: لا يمكن تسجيل تاريخ مستقبلي, code: P0001)';
      final mapped = ErrorHelpers.mapDatabaseError(rawError, l10n);

      expect(mapped, l10n.errorFutureDate);
      expect(
        mapped,
        contains('لا يمكن تسجيل الحضور أو التسميع لتاريخ في المستقبل'),
      );
    });

    test('maps english future date mention to friendly message', () {
      final mapped = ErrorHelpers.mapDatabaseError(
        'Error: future date not allowed',
        l10n,
      );
      expect(mapped, l10n.errorFutureDate);
    });

    test('maps unauthorized errors to Arabic message', () {
      final mapped = ErrorHelpers.mapDatabaseError(
        'غير مصرح: لا تملك صلاحية',
        l10n,
      );
      expect(mapped, 'غير مصرح لك بإتمام هذه العملية.');
    });

    test('strips Exception prefix from regular errors', () {
      final mapped = ErrorHelpers.mapDatabaseError(
        Exception('تعذر الاتصال بالخادم'),
        l10n,
      );
      expect(mapped, 'تعذر الاتصال بالخادم');
    });
  });
}
