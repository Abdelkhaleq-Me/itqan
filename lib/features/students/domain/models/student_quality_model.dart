class WeekQualityPoint {
  final int weekNumber;
  final DateTime startDate;
  final DateTime endDate;
  final int recitationsCount;
  final bool hasData;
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
    this.hasData = true,
    required this.avgScore,
    required this.mistakesCount,
    required this.hesitationsCount,
    required this.newAyahsCount,
    required this.passedCount,
  });

  factory WeekQualityPoint.fromJson(Map<String, dynamic> json) {
    final recCount = (json['recitations_count'] as num?)?.toInt() ?? 0;
    return WeekQualityPoint(
      weekNumber: (json['week_number'] as num?)?.toInt() ?? 0,
      startDate:
          DateTime.tryParse(json['start_date']?.toString() ?? '') ??
          DateTime.now(),
      endDate:
          DateTime.tryParse(json['end_date']?.toString() ?? '') ??
          DateTime.now(),
      recitationsCount: recCount,
      hasData: (json['has_data'] as bool?) ?? (recCount > 0),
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
  final double recentAvgScore;
  final int recentDays;
  final int recentRecitations;
  final int totalRecitations;
  final int totalMistakes;
  final int totalHesitations;
  final List<WeekQualityPoint> weeks;

  const StudentQualityModel({
    required this.studentId,
    required this.overallAvgScore,
    required this.qualityTier,
    this.recentAvgScore = 0.0,
    this.recentDays = 30,
    this.recentRecitations = 0,
    required this.totalRecitations,
    required this.totalMistakes,
    required this.totalHesitations,
    required this.weeks,
  });

  factory StudentQualityModel.fromJson(Map<String, dynamic> json) {
    final rawWeeks = json['weeks'] as List<dynamic>? ?? [];
    final overallAvg = (json['overall_avg_score'] as num?)?.toDouble() ?? 0.0;
    final totalRec = (json['total_recitations'] as num?)?.toInt() ?? 0;

    return StudentQualityModel(
      studentId: json['student_id']?.toString() ?? '',
      overallAvgScore: overallAvg,
      qualityTier: json['quality_tier']?.toString() ?? 'جيد',
      recentAvgScore:
          (json['recent_avg_score'] as num?)?.toDouble() ?? overallAvg,
      recentDays: (json['recent_days'] as num?)?.toInt() ?? 30,
      recentRecitations:
          (json['recent_recitations'] as num?)?.toInt() ?? totalRec,
      totalRecitations: totalRec,
      totalMistakes: (json['total_mistakes'] as num?)?.toInt() ?? 0,
      totalHesitations: (json['total_hesitations'] as num?)?.toInt() ?? 0,
      weeks: rawWeeks
          .map((w) => WeekQualityPoint.fromJson(w as Map<String, dynamic>))
          .toList(),
    );
  }
}
