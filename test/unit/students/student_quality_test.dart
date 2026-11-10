import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/features/students/domain/models/student_quality_model.dart';

void main() {
  group('StudentQualityModel JSON Parsing', () {
    final sampleQualityJson = {
      'student_id': '20000000-0000-0000-0000-000000000001',
      'overall_avg_score': 89.2,
      'quality_tier': 'جيد جداً',
      'total_recitations': 45,
      'total_mistakes': 15,
      'total_hesitations': 22,
      'weeks': [
        {
          'week_number': 1,
          'start_date': '2026-08-23',
          'end_date': '2026-08-29',
          'recitations_count': 3,
          'avg_score': 82.0,
          'mistakes_count': 2,
          'hesitations_count': 3,
          'new_ayahs_count': 20,
          'passed_count': 3,
        },
        {
          'week_number': 12,
          'start_date': '2026-11-08',
          'end_date': '2026-11-14',
          'recitations_count': 4,
          'avg_score': 94.0,
          'mistakes_count': 1,
          'hesitations_count': 1,
          'new_ayahs_count': 35,
          'passed_count': 4,
        },
      ],
    };

    test('parses quality summary and 12-week points correctly', () {
      final model = StudentQualityModel.fromJson(sampleQualityJson);

      expect(model.studentId, '20000000-0000-0000-0000-000000000001');
      expect(model.overallAvgScore, 89.2);
      expect(model.qualityTier, 'جيد جداً');
      expect(model.totalRecitations, 45);
      expect(model.totalMistakes, 15);
      expect(model.totalHesitations, 22);

      expect(model.weeks.length, 2);

      final w1 = model.weeks[0];
      expect(w1.weekNumber, 1);
      expect(w1.avgScore, 82.0);
      expect(w1.recitationsCount, 3);
      expect(w1.mistakesCount, 2);
      expect(w1.hesitationsCount, 3);
      expect(w1.newAyahsCount, 20);

      final w12 = model.weeks[1];
      expect(w12.weekNumber, 12);
      expect(w12.avgScore, 94.0);
      expect(w12.passedCount, 4);
    });

    test('handles empty weeks safely', () {
      final model = StudentQualityModel.fromJson({});
      expect(model.overallAvgScore, 0.0);
      expect(model.totalRecitations, 0);
      expect(model.weeks, isEmpty);
    });
  });
}
