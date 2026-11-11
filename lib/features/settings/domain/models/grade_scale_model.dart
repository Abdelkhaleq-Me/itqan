class GradeScaleModel {
  final String code;
  final String labelAr;
  final int score;
  final bool isPassing;
  final int sortOrder;

  const GradeScaleModel({
    required this.code,
    required this.labelAr,
    required this.score,
    required this.isPassing,
    required this.sortOrder,
  });

  factory GradeScaleModel.fromMap(Map<String, dynamic> map) {
    return GradeScaleModel(
      code: map['code'] as String,
      labelAr: map['label_ar'] as String,
      score: (map['score'] as num).toInt(),
      isPassing: map['is_passing'] as bool? ?? true,
      sortOrder: (map['sort_order'] as num).toInt(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'code': code,
      'label_ar': labelAr,
      'score': score,
      'is_passing': isPassing,
      'sort_order': sortOrder,
    };
  }

  GradeScaleModel copyWith({
    String? code,
    String? labelAr,
    int? score,
    bool? isPassing,
    int? sortOrder,
  }) {
    return GradeScaleModel(
      code: code ?? this.code,
      labelAr: labelAr ?? this.labelAr,
      score: score ?? this.score,
      isPassing: isPassing ?? this.isPassing,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}
