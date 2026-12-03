abstract final class DatePeriodHelper {
  static const List<String> arabicMonths = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  static const List<String> arabicDayNames = [
    'الأحد',
    'الإثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
  ];

  /// Returns the current date in Algeria timezone (Africa/Algiers, UTC+1),
  /// matching PostgreSQL's `public.school_today()`.
  static DateTime schoolToday() {
    final algiersNow = DateTime.now().toUtc().add(const Duration(hours: 1));
    return DateTime(algiersNow.year, algiersNow.month, algiersNow.day);
  }

  /// Calculates the start and end [DateTime] for the week containing [date],
  /// adhering to [weekStart] where 0 = Sunday, 1 = Monday, ..., 6 = Saturday.
  static (DateTime, DateTime) getWeekBounds(DateTime date, int weekStart) {
    final normalized = DateTime(date.year, date.month, date.day);
    // Dart DateTime.weekday: Mon=1, Tue=2, ..., Sun=7
    // Map to DOW: Sun=0, Mon=1, ..., Sat=6
    final dow = normalized.weekday % 7;
    final diff = (dow - weekStart + 7) % 7;
    final start = normalized.subtract(Duration(days: diff));
    final end = start.add(const Duration(days: 6));
    return (start, end);
  }

  /// Calculates the start and end of the month containing [date].
  static (DateTime, DateTime) getMonthBounds(DateTime date) {
    final start = DateTime(date.year, date.month);
    final end = DateTime(date.year, date.month + 1, 0);
    return (start, end);
  }

  /// Calculates start and end for a single calendar day.
  static (DateTime, DateTime) getDayBounds(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    return (day, day);
  }

  /// Formats date to 'YYYY-MM-DD' for SQL / API queries.
  static String toIsoDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Formats date into Arabic legible string, e.g. "10 نوفمبر 2026"
  static String formatArabic(DateTime date) {
    final monthName = arabicMonths[date.month - 1];
    return '${date.day} $monthName ${date.year}';
  }

  /// Formats date without year for annual recurring dates, e.g. "1 نوفمبر"
  static String formatArabicDayMonth(DateTime date) {
    final monthName = arabicMonths[date.month - 1];
    return '${date.day} $monthName';
  }

  /// Formats a date range into Arabic, e.g. "08 نوفمبر - 14 نوفمبر 2026"
  static String formatDateRange(DateTime start, DateTime end) {
    if (start.year == end.year &&
        start.month == end.month &&
        start.day == end.day) {
      return formatArabic(start);
    }
    if (start.year == end.year && start.month == end.month) {
      final monthName = arabicMonths[start.month - 1];
      return '${start.day} - ${end.day} $monthName ${start.year}';
    }
    return '${formatArabic(start)} - ${formatArabic(end)}';
  }

  /// Returns Arabic weekday name, e.g. "الأحد"
  static String getDayNameAr(DateTime date) {
    final dow = date.weekday % 7;
    return arabicDayNames[dow];
  }

  /// Returns short weekday abbreviation, e.g. "أحد"
  static String getDayNameShortAr(DateTime date) {
    final name = getDayNameAr(date);
    return name.startsWith('ال') ? name.substring(2) : name;
  }
}
