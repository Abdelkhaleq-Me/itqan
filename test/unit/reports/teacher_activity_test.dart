import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/features/reports/domain/models/teacher_activity_model.dart';
import 'package:itqan/features/reports/presentation/providers/teacher_activity_provider.dart';
import 'package:itqan/features/settings/domain/models/holiday_model.dart';

void main() {
  group('calculateExpectedSchoolDays', () {
    test('calculates correct days for standard week (Sun-Thu, 0..4)', () {
      // 2026-11-08 is Sunday (weekday=7, pgDay=0)
      // 2026-11-14 is Saturday (weekday=6, pgDay=6)
      // Days in range: Sun(0), Mon(1), Tue(2), Wed(3), Thu(4), Fri(5), Sat(6) => 5 school days
      final from = DateTime(2026, 11, 8);
      final to = DateTime(2026, 11, 14);

      final days = calculateExpectedSchoolDays(
        fromDate: from,
        toDate: to,
        schoolDays: [0, 1, 2, 3, 4],
      );

      expect(days, 5);
    });

    test('calculates single day when school day matches', () {
      final sun = DateTime(2026, 11, 8); // Sunday = 0
      final days = calculateExpectedSchoolDays(
        fromDate: sun,
        toDate: sun,
        schoolDays: [0, 1, 2, 3, 4],
      );
      expect(days, 1);

      final fri = DateTime(2026, 11, 13); // Friday = 5
      final friDays = calculateExpectedSchoolDays(
        fromDate: fri,
        toDate: fri,
        schoolDays: [0, 1, 2, 3, 4],
      );
      expect(friDays, 0);
    });

    test(
      'decrements expected school days when holidays fall on a school day',
      () {
        final from = DateTime(2026, 11, 8); // Sunday = 0
        final to = DateTime(2026, 11, 14); // Saturday = 6
        // Standard days = 5 (Sun, Mon, Tue, Wed, Thu)
        // Holiday on Tuesday Nov 10
        final holidays = {DateTime(2026, 11, 10)};

        final days = calculateExpectedSchoolDays(
          fromDate: from,
          toDate: to,
          schoolDays: [0, 1, 2, 3, 4],
          holidays: holidays,
        );

        expect(days, 4);
      },
    );

    test('does not decrement when holiday falls on weekend/non-school day', () {
      final from = DateTime(2026, 11, 8);
      final to = DateTime(2026, 11, 14);
      // Holiday on Friday Nov 13 (non-school day)
      final holidays = {DateTime(2026, 11, 13)};

      final days = calculateExpectedSchoolDays(
        fromDate: from,
        toDate: to,
        schoolDays: [0, 1, 2, 3, 4],
        holidays: holidays,
      );

      expect(days, 5);
    });

    test('decrements expected school days for multi-day holiday spanning school days', () {
      final from = DateTime(2026, 11, 8); // Sunday
      final to = DateTime(2026, 11, 14); // Saturday
      // School days = 5 (Sun, Mon, Tue, Wed, Thu)
      // Multi-day holiday from Sunday Nov 8 to Tuesday Nov 10 (3 days)
      final holiday = HolidayModel(
        label: 'عطلة خاصة',
        startDate: DateTime(2026, 11, 8),
        endDate: DateTime(2026, 11, 10),
      );

      final days = calculateExpectedSchoolDays(
        fromDate: from,
        toDate: to,
        schoolDays: [0, 1, 2, 3, 4],
        holidayModels: [holiday],
      );

      expect(days, 2); // Wed and Thu remain
    });

    test('decrements expected school days for recurring annual holiday across different years', () {
      // Revolution Day (1 November) - Sunday in 2026, Monday in 2027
      final holiday = HolidayModel(
        label: 'ذكرى اندلاع الثورة',
        startDate: DateTime(2020, 11),
        endDate: DateTime(2020, 11),
        isAnnual: true,
      );

      // In 2026: Nov 1 to Nov 7 (Sunday to Saturday)
      final days2026 = calculateExpectedSchoolDays(
        fromDate: DateTime(2026, 11),
        toDate: DateTime(2026, 11, 7),
        schoolDays: [0, 1, 2, 3, 4],
        holidayModels: [holiday],
      );
      expect(days2026, 4); // Sunday excluded, 4 days remain

      // In 2027: Nov 1 to Nov 7 (Monday to Sunday)
      final days2027 = calculateExpectedSchoolDays(
        fromDate: DateTime(2027, 11),
        toDate: DateTime(2027, 11, 7),
        schoolDays: [0, 1, 2, 3, 4],
        holidayModels: [holiday],
      );
      expect(days2027, 4); // Monday excluded, 4 days remain
    });
  });

  group('TeacherActivityModel & Status', () {
    test('parses from valid Map', () {
      final map = {
        'teacher_id': '00000000-0000-0000-0000-000000000002',
        'full_name': 'الأستاذ عبد الرحمن',
        'assigned_classes': ['حلقة النور', 'حلقة الفرقان'],
        'days_attendance_recorded': 5,
        'recitations_recorded': 25,
        'last_active_date': '2026-11-10',
      };

      final model = TeacherActivityModel.fromMap(map);
      expect(model.teacherId, '00000000-0000-0000-0000-000000000002');
      expect(model.fullName, 'الأستاذ عبد الرحمن');
      expect(model.assignedClasses, ['حلقة النور', 'حلقة الفرقان']);
      expect(model.daysAttendanceRecorded, 5);
      expect(model.recitationsRecorded, 25);
      expect(model.lastActiveDate, DateTime(2026, 11, 10));
    });

    test('calculates regular status when ratio >= 0.8', () {
      const model = TeacherActivityModel(
        teacherId: 't1',
        fullName: 'أحمد',
        assignedClasses: ['حلقة 1'],
        daysAttendanceRecorded: 4,
        recitationsRecorded: 15,
      );

      // 4 out of 5 = 80% => regular
      expect(model.calculateStatus(5), TeacherActivityStatus.regular);
    });

    test('calculates delayed status when 0 < days < 80%', () {
      const model = TeacherActivityModel(
        teacherId: 't1',
        fullName: 'أحمد',
        assignedClasses: ['حلقة 1'],
        daysAttendanceRecorded: 2,
        recitationsRecorded: 5,
      );

      // 2 out of 5 = 40% => delayed
      expect(model.calculateStatus(5), TeacherActivityStatus.delayed);
    });

    test('calculates inactive status when days == 0', () {
      const model = TeacherActivityModel(
        teacherId: 't1',
        fullName: 'أحمد',
        assignedClasses: [],
        daysAttendanceRecorded: 0,
        recitationsRecorded: 0,
      );

      expect(model.calculateStatus(5), TeacherActivityStatus.inactive);
    });
  });
}
