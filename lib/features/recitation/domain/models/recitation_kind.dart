enum RecitationKind {
  newRecitation('new'),
  nearReview('near_review'),
  farReview('far_review');

  final String code;
  const RecitationKind(this.code);

  static RecitationKind fromString(String? value) {
    return RecitationKind.values.firstWhere(
      (kind) => kind.code.toLowerCase() == (value ?? '').toLowerCase(),
      orElse: () => RecitationKind.newRecitation,
    );
  }

  String get labelAr {
    switch (this) {
      case RecitationKind.newRecitation:
        return 'حفظ جديد';
      case RecitationKind.nearReview:
        return 'مراجعة قريبة';
      case RecitationKind.farReview:
        return 'مراجعة بعيدة';
    }
  }
}
