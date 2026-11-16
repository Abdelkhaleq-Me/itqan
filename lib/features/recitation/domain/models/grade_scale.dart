import 'package:flutter/material.dart';

enum GradeScale {
  excellent('excellent', 'ممتاز', 95, true),
  veryGood('very_good', 'جيد جداً', 85, true),
  good('good', 'جيد', 75, true),
  acceptable('acceptable', 'مقبول', 60, true),
  weak('weak', 'ضعيف', 40, false);

  final String code;
  final String labelAr;
  final int score;
  final bool isPassing;

  const GradeScale(this.code, this.labelAr, this.score, this.isPassing);

  static GradeScale fromString(String? value) {
    return GradeScale.values.firstWhere(
      (g) => g.code.toLowerCase() == (value ?? '').toLowerCase(),
      orElse: () => GradeScale.excellent,
    );
  }

  Color get color {
    switch (this) {
      case GradeScale.excellent:
        return const Color(0xFF1B5E20); // Deep Forest Green
      case GradeScale.veryGood:
        return const Color(0xFF00796B); // Teal
      case GradeScale.good:
        return const Color(0xFF1565C0); // Royal Blue
      case GradeScale.acceptable:
        return const Color(0xFFE65100); // Amber
      case GradeScale.weak:
        return const Color(0xFFC62828); // Vibrant Red
    }
  }

  Color get backgroundColor {
    switch (this) {
      case GradeScale.excellent:
        return const Color(0xFFE8F5E9);
      case GradeScale.veryGood:
        return const Color(0xFFE0F2F1);
      case GradeScale.good:
        return const Color(0xFFE3F2FD);
      case GradeScale.acceptable:
        return const Color(0xFFFFF3E0);
      case GradeScale.weak:
        return const Color(0xFFFFEBEE);
    }
  }

  /// Resolves the score dynamically from database configurations if provided,
  /// falling back to the hardcoded default score.
  int resolveScore([Map<String, int>? dynamicScores]) {
    if (dynamicScores != null && dynamicScores.containsKey(code)) {
      return dynamicScores[code]!;
    }
    return score;
  }
}
