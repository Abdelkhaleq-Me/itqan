import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/core/utils/date_period_helper.dart';

void main() {
  group('DatePeriodHelper.getWeekBounds', () {
    // 2026-11-10 is a Tuesday (DOW=2)
    final testTuesday = DateTime(2026, 11, 10);

    test('weekStart = 0 (Sunday) calculates Sun-Sat bounds', () {
      final (start, end) = DatePeriodHelper.getWeekBounds(testTuesday, 0);
      expect(start, DateTime(2026, 11, 8)); // Sunday
      expect(end, DateTime(2026, 11, 14)); // Saturday
      expect(start.weekday, 7); // Dart Sun = 7
      expect(end.weekday, 6); // Dart Sat = 6
    });

    test('weekStart = 6 (Saturday) calculates Sat-Fri bounds', () {
      final (start, end) = DatePeriodHelper.getWeekBounds(testTuesday, 6);
      expect(start, DateTime(2026, 11, 7)); // Saturday
      expect(end, DateTime(2026, 11, 13)); // Friday
      expect(start.weekday, 6); // Dart Sat = 6
      expect(end.weekday, 5); // Dart Fri = 5
    });

    test('weekStart = 1 (Monday) calculates Mon-Sun bounds', () {
      final (start, end) = DatePeriodHelper.getWeekBounds(testTuesday, 1);
      expect(start, DateTime(2026, 11, 9)); // Monday
      expect(end, DateTime(2026, 11, 15)); // Sunday
      expect(start.weekday, 1); // Dart Mon = 1
      expect(end.weekday, 7); // Dart Sun = 7
    });

    test('exact boundary day: Sunday with weekStart = 0', () {
      final sunday = DateTime(2026, 11, 8);
      final (start, end) = DatePeriodHelper.getWeekBounds(sunday, 0);
      expect(start, DateTime(2026, 11, 8));
      expect(end, DateTime(2026, 11, 14));
    });

    test('exact boundary day: Saturday with weekStart = 0', () {
      final saturday = DateTime(2026, 11, 14);
      final (start, end) = DatePeriodHelper.getWeekBounds(saturday, 0);
      expect(start, DateTime(2026, 11, 8));
      expect(end, DateTime(2026, 11, 14));
    });
  });

  group('DatePeriodHelper.getMonthBounds', () {
    test('calculates correct start and end for November (30 days)', () {
      final date = DateTime(2026, 11, 15);
      final (start, end) = DatePeriodHelper.getMonthBounds(date);
      expect(start, DateTime(2026, 11));
      expect(end, DateTime(2026, 11, 30));
    });

    test('calculates correct start and end for February in non-leap year (28 days)', () {
      final date = DateTime(2025, 2, 10);
      final (start, end) = DatePeriodHelper.getMonthBounds(date);
      expect(start, DateTime(2025, 2));
      expect(end, DateTime(2025, 2, 28));
    });

    test(
      'calculates correct start and end for February in leap year (29 days)',
      () {
        final date = DateTime(2028, 2, 10);
        final (start, end) = DatePeriodHelper.getMonthBounds(date);
        expect(start, DateTime(2028, 2));
        expect(end, DateTime(2028, 2, 29));
      },
    );
  });

  group('DatePeriodHelper Formatting & Day Names', () {
    test('toIsoDate formats YYYY-MM-DD properly', () {
      expect(DatePeriodHelper.toIsoDate(DateTime(2026, 5, 4)), '2026-05-04');
      expect(DatePeriodHelper.toIsoDate(DateTime(2026, 11, 10)), '2026-11-10');
    });

    test('formatArabic formats correctly', () {
      expect(
        DatePeriodHelper.formatArabic(DateTime(2026, 11, 10)),
        '10 نوفمبر 2026',
      );
      expect(DatePeriodHelper.formatArabic(DateTime(2026)), '1 يناير 2026');
    });

    test('formatDateRange formats single month and across months', () {
      expect(
        DatePeriodHelper.formatDateRange(
          DateTime(2026, 11, 8),
          DateTime(2026, 11, 14),
        ),
        '8 - 14 نوفمبر 2026',
      );
      expect(
        DatePeriodHelper.formatDateRange(
          DateTime(2026, 10, 28),
          DateTime(2026, 11, 3),
        ),
        '28 أكتوبر 2026 - 3 نوفمبر 2026',
      );
    });

    test('getDayNameAr returns proper Arabic weekday names', () {
      expect(DatePeriodHelper.getDayNameAr(DateTime(2026, 11, 8)), 'الأحد');
      expect(DatePeriodHelper.getDayNameAr(DateTime(2026, 11, 9)), 'الإثنين');
      expect(DatePeriodHelper.getDayNameAr(DateTime(2026, 11, 10)), 'الثلاثاء');
      expect(DatePeriodHelper.getDayNameAr(DateTime(2026, 11, 11)), 'الأربعاء');
      expect(DatePeriodHelper.getDayNameAr(DateTime(2026, 11, 12)), 'الخميس');
      expect(DatePeriodHelper.getDayNameAr(DateTime(2026, 11, 13)), 'الجمعة');
      expect(DatePeriodHelper.getDayNameAr(DateTime(2026, 11, 14)), 'السبت');
    });

    test('schoolToday returns date-only normalized to Algiers timezone', () {
      final today = DatePeriodHelper.schoolToday();
      expect(today.hour, 0);
      expect(today.minute, 0);
      expect(today.second, 0);
      expect(today.millisecond, 0);

      // Must match UTC+1 calculation
      final algiersNow = DateTime.now().toUtc().add(const Duration(hours: 1));
      expect(today.year, algiersNow.year);
      expect(today.month, algiersNow.month);
      expect(today.day, algiersNow.day);
    });
  });
}
