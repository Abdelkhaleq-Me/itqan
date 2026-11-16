import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/features/settings/domain/models/grade_scale_model.dart';
import 'package:itqan/features/settings/domain/models/holiday_model.dart';
import 'package:itqan/features/settings/domain/models/school_settings_model.dart';

void main() {
  group('SchoolSettingsModel', () {
    test('parses from valid Map correctly', () {
      final map = {
        'id': 1,
        'school_name': 'مدرسة الفرقان',
        'school_days': [0, 1, 2, 3, 4],
        'week_start': 0,
        'sessions_per_day': 1,
        'edit_window_days': 5,
        'absence_alert_streak': 4,
        'no_recitation_alert_days': 10,
        'excused_counts_as_absent': true,
      };

      final model = SchoolSettingsModel.fromMap(map);

      expect(model.id, 1);
      expect(model.schoolName, 'مدرسة الفرقان');
      expect(model.schoolDays, [0, 1, 2, 3, 4]);
      expect(model.weekStart, 0);
      expect(model.sessionsPerDay, 1);
      expect(model.editWindowDays, 5);
      expect(model.absenceAlertStreak, 4);
      expect(model.noRecitationAlertDays, 10);
      expect(model.excusedCountsAsAbsent, isTrue);
    });

    test('parses defaults correctly when map is empty', () {
      final model = SchoolSettingsModel.fromMap({});
      expect(model.schoolName, 'مدرسة الشيخ الحاج عبدالحي داحيا');
      expect(model.weekStart, 6);
      expect(model.schoolDays, [6, 0, 1, 2, 3]);
    });

    test('serializes toMap accurately', () {
      const model = SchoolSettingsModel(
        schoolName: 'مدرسة الإتقان',
        schoolDays: [0, 1, 2, 3],
      );

      final map = model.toMap();
      expect(map['school_name'], 'مدرسة الإتقان');
      expect(map['school_days'], [0, 1, 2, 3]);
      expect(map['edit_window_days'], 3);
    });

    test('copyWith updates specified fields only', () {
      const original = SchoolSettingsModel(
        schoolName: 'القديم',
        schoolDays: [0, 1],
        editWindowDays: 2,
      );

      final modified = original.copyWith(
        schoolName: 'الجديد',
        editWindowDays: 7,
      );
      expect(modified.schoolName, 'الجديد');
      expect(modified.editWindowDays, 7);
      expect(modified.schoolDays, [0, 1]);
    });
  });

  group('HolidayModel', () {
    test('parses fromMap and converts toMap with YYYY-MM-DD formatting', () {
      final map = {'holiday_date': '2026-05-15', 'label': 'عيد الفطر'};

      final model = HolidayModel.fromMap(map);
      expect(model.holidayDate, DateTime(2026, 5, 15));
      expect(model.label, 'عيد الفطر');

      final serialized = model.toMap();
      expect(serialized['holiday_date'], '2026-05-15');
      expect(serialized['label'], 'عيد الفطر');
    });
  });

  group('GradeScaleModel', () {
    test('parses fromMap and serializes correctly', () {
      final map = {
        'code': 'excellent',
        'label_ar': 'ممتاز',
        'score': 95,
        'is_passing': true,
        'sort_order': 1,
      };

      final model = GradeScaleModel.fromMap(map);
      expect(model.code, 'excellent');
      expect(model.labelAr, 'ممتاز');
      expect(model.score, 95);
      expect(model.isPassing, isTrue);
      expect(model.sortOrder, 1);

      final copy = model.copyWith(score: 90);
      expect(copy.score, 90);
      expect(copy.labelAr, 'ممتاز');
    });
  });
}
