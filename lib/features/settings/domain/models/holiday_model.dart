class HolidayModel {
  final String id;
  final String label;
  final DateTime startDate;
  final DateTime endDate;
  final bool isAnnual;

  HolidayModel({
    this.id = '',
    required this.label,
    DateTime? startDate,
    DateTime? endDate,
    DateTime? holidayDate,
    this.isAnnual = false,
  }) : startDate = startDate ?? holidayDate ?? DateTime.now(),
       endDate = endDate ?? holidayDate ?? startDate ?? DateTime.now();

  /// Backward-compatible getter: returns the start date of the holiday.
  DateTime get holidayDate => startDate;

  /// Duration in days (inclusive: start date to end date).
  int get durationDays =>
      DateTime(endDate.year, endDate.month, endDate.day)
          .difference(DateTime(startDate.year, startDate.month, startDate.day))
          .inDays +
      1;

  /// Whether the holiday spans multiple calendar days.
  bool get isMultiDay => durationDays > 1;

  /// Checks whether a given [date] falls within this holiday.
  bool matchesDate(DateTime date) {
    final target = DateTime(date.year, date.month, date.day);
    if (!isAnnual) {
      final s = DateTime(startDate.year, startDate.month, startDate.day);
      final e = DateTime(endDate.year, endDate.month, endDate.day);
      return !target.isBefore(s) && !target.isAfter(e);
    } else {
      // Annual holiday: matches on month and day
      final sMonth = startDate.month;
      final sDay = startDate.day;
      final eMonth = endDate.month;
      final eDay = endDate.day;

      final tMonth = target.month;
      final tDay = target.day;

      final startCode = sMonth * 100 + sDay;
      final endCode = eMonth * 100 + eDay;
      final targetCode = tMonth * 100 + tDay;

      if (startCode <= endCode) {
        return targetCode >= startCode && targetCode <= endCode;
      } else {
        // Crosses year boundary (e.g., Dec 31 to Jan 2)
        return targetCode >= startCode || targetCode <= endCode;
      }
    }
  }

  factory HolidayModel.fromMap(Map<String, dynamic> map) {
    final startStr =
        map['start_date'] as String? ?? map['holiday_date'] as String;
    final endStr = map['end_date'] as String? ?? startStr;
    final start = DateTime.parse(startStr);
    final end = DateTime.parse(endStr);
    return HolidayModel(
      id: map['id']?.toString() ?? '',
      label: map['label'] as String? ?? '',
      startDate: start,
      endDate: end,
      isAnnual: map['is_annual'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    final sY = startDate.year.toString().padLeft(4, '0');
    final sM = startDate.month.toString().padLeft(2, '0');
    final sD = startDate.day.toString().padLeft(2, '0');

    final eY = endDate.year.toString().padLeft(4, '0');
    final eM = endDate.month.toString().padLeft(2, '0');
    final eD = endDate.day.toString().padLeft(2, '0');

    final map = <String, dynamic>{
      'label': label,
      'start_date': '$sY-$sM-$sD',
      'end_date': '$eY-$eM-$eD',
      'is_annual': isAnnual,
      'holiday_date': '$sY-$sM-$sD',
    };
    if (id.isNotEmpty) {
      map['id'] = id;
    }
    return map;
  }

  HolidayModel copyWith({
    String? id,
    String? label,
    DateTime? startDate,
    DateTime? endDate,
    bool? isAnnual,
  }) {
    return HolidayModel(
      id: id ?? this.id,
      label: label ?? this.label,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isAnnual: isAnnual ?? this.isAnnual,
    );
  }
}
