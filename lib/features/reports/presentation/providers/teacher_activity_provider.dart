import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/features/reports/data/reports_repository.dart';
import 'package:itqan/features/reports/domain/models/teacher_activity_model.dart';
import 'package:itqan/features/reports/presentation/providers/reports_provider.dart';
import 'package:itqan/features/settings/domain/models/holiday_model.dart';
import 'package:itqan/features/settings/presentation/providers/settings_provider.dart';

class TeacherActivityReportData {
  final List<TeacherActivityModel> teachers;
  final int expectedSchoolDays;
  final DateTime fromDate;
  final DateTime toDate;

  const TeacherActivityReportData({
    required this.teachers,
    required this.expectedSchoolDays,
    required this.fromDate,
    required this.toDate,
  });
}

int calculateExpectedSchoolDays({
  required DateTime fromDate,
  required DateTime toDate,
  required List<int> schoolDays,
  Set<DateTime> holidays = const {},
  List<HolidayModel> holidayModels = const [],
}) {
  if (toDate.isBefore(fromDate) || schoolDays.isEmpty) return 0;

  final normalizedHolidays = holidays
      .map((d) => DateTime(d.year, d.month, d.day))
      .toSet();

  int count = 0;
  DateTime curr = DateTime(fromDate.year, fromDate.month, fromDate.day);
  final end = DateTime(toDate.year, toDate.month, toDate.day);
  while (!curr.isAfter(end)) {
    // Dart: Monday=1..Sunday=7. Postgres convention: Sunday=0..Saturday=6
    final pgDay = curr.weekday % 7;
    final isHoliday =
        normalizedHolidays.contains(curr) ||
        holidayModels.any((h) => h.matchesDate(curr));
    if (schoolDays.contains(pgDay) && !isHoliday) {
      count++;
    }
    curr = curr.add(const Duration(days: 1));
  }
  return count;
}

final teacherActivityReportProvider = FutureProvider<TeacherActivityReportData>(
  (ref) async {
    final repo = ref.watch(reportsRepositoryProvider);
    final filterState = ref.watch(reportsFilterProvider);
    final (fromDate, toDate) = filterState.dateBounds;

    final schoolDays = await repo.fetchSchoolDays();
    List<HolidayModel> holidaysList = const [];
    try {
      holidaysList = await ref.watch(holidaysProvider.future);
    } catch (e, st) {
      assert(() {
        debugPrint(
          'teacherActivityReportProvider: failed to load holidays: $e\n$st',
        );
        return true;
      }());
      // Gracefully calculate without holidays if offline or in unit tests
    }

    final expectedDays = calculateExpectedSchoolDays(
      fromDate: fromDate,
      toDate: toDate,
      schoolDays: schoolDays,
      holidayModels: holidaysList,
    );

    final teachers = await repo.fetchTeachersActivity(
      fromDate: fromDate,
      toDate: toDate,
    );

    return TeacherActivityReportData(
      teachers: teachers,
      expectedSchoolDays: expectedDays,
      fromDate: fromDate,
      toDate: toDate,
    );
  },
);
