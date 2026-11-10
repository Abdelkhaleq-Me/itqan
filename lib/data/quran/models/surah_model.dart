class SurahModel {
  final int surahNo;
  final String nameAr;
  final int ayahCount;
  final int firstAyahId;

  const SurahModel({
    required this.surahNo,
    required this.nameAr,
    required this.ayahCount,
    required this.firstAyahId,
  });

  int get lastAyahId => firstAyahId + ayahCount - 1;

  factory SurahModel.fromMap(Map<String, dynamic> map) {
    return SurahModel(
      surahNo: (map['surah_no'] as num).toInt(),
      nameAr: map['name_ar'] as String,
      ayahCount: (map['ayah_count'] as num).toInt(),
      firstAyahId: (map['first_ayah_id'] as num).toInt(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'surah_no': surahNo,
      'name_ar': nameAr,
      'ayah_count': ayahCount,
      'first_ayah_id': firstAyahId,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SurahModel &&
          runtimeType == other.runtimeType &&
          surahNo == other.surahNo &&
          nameAr == other.nameAr &&
          ayahCount == other.ayahCount &&
          firstAyahId == other.firstAyahId;

  @override
  int get hashCode =>
      surahNo.hashCode ^
      nameAr.hashCode ^
      ayahCount.hashCode ^
      firstAyahId.hashCode;
}
