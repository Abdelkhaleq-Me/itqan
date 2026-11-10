class WeekQualityPoint {
  final int weekNumber;
  final DateTime startDate;
  final DateTime endDate;
  final int recitationsCount;
  final double avgScore;
  final int mistakesCount;
  final int hesitationsCount;
  final int newAyahsCount;
  final int passedCount;

  const WeekQualityPoint({
    required this.weekNumber,
    required this.startDate,
    required this.endDate,
    required this.recitationsCount,
    required this.avgScore,
    required this.mistakesCount,
    required this.hesitationsCount,
    required this.newAyahsCount,
    required this.passedCount,
  });

  factory WeekQualityPoint.fromJson(Map<String, dynamic> json) {
    return WeekQualityPoint(
      weekNumber: (json['week_number'] as num?)?.toInt() ?? 0,
      startDate:
          DateTime.tryParse(json['start_date']?.toString() ?? '') ??
          DateTime.now(),
      endDate:
          DateTime.tryParse(json['end_date']?.toString() ?? '') ??
          DateTime.now(),
      recitationsCount: (json['recitations_count'] as num?)?.toInt() ?? 0,
      avgScore: (json['avg_score'] as num?)?.toDouble() ?? 0.0,
      mistakesCount: (json['mistakes_count'] as num?)?.toInt() ?? 0,
      hesitationsCount: (json['hesitations_count'] as num?)?.toInt() ?? 0,
      newAyahsCount: (json['new_ayahs_count'] as num?)?.toInt() ?? 0,
      passedCount: (json['passed_count'] as num?)?.toInt() ?? 0,
    );
  }
}

class StudentQualityModel {
  final String studentId;
  final double overallAvgScore;
  final String qualityTier;
  final int totalRecitations;
  final int totalMistakes;
  final int totalHesitations;
  final List<WeekQualityPoint> weeks;

  const StudentQualityModel({
    required this.studentId,
    required this.overallAvgScore,
    required this.qualityTier,
    required this.totalRecitations,
    required this.totalMistakes,
    required this.totalHesitations,
    required this.weeks,
  });

  factory StudentQualityModel.fromJson(Map<String, dynamic> json) {
    final rawWeeks = json['weeks'] as List<dynamic>? ?? [];
    return StudentQualityModel(
      studentId: json['student_id']?.toString() ?? '',
      overallAvgScore: (json['overall_avg_score'] as num?)?.toDouble() ?? 0.0,
      qualityTier: json['quality_tier']?.toString() ?? 'جيد',
      totalRecitations: (json['total_recitations'] as num?)?.toInt() ?? 0,
      totalMistakes: (json['total_mistakes'] as num?)?.toInt() ?? 0,
      totalHesitations: (json['total_hesitations'] as num?)?.toInt() ?? 0,
      weeks: rawWeeks
          .map((w) => WeekQualityPoint.fromJson(w as Map<String, dynamic>))
          .toList(),
    );
  }
}
