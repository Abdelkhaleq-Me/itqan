class AyahModel {
  final int ayahId;
  final int surahNo;
  final int ayahNo;
  final int thumn;
  final int page;
  final int rub;
  final int hizb;
  final int juz;

  const AyahModel({
    required this.ayahId,
    required this.surahNo,
    required this.ayahNo,
    required this.thumn,
    required this.page,
    required this.rub,
    required this.hizb,
    required this.juz,
  });

  factory AyahModel.fromMap(Map<String, dynamic> map) {
    return AyahModel(
      ayahId: (map['ayah_id'] as num).toInt(),
      surahNo: (map['surah_no'] as num).toInt(),
      ayahNo: (map['ayah_no'] as num).toInt(),
      thumn: (map['thumn'] as num).toInt(),
      page: (map['page'] as num).toInt(),
      rub: (map['rub'] as num).toInt(),
      hizb: (map['hizb'] as num).toInt(),
      juz: (map['juz'] as num).toInt(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'ayah_id': ayahId,
      'surah_no': surahNo,
      'ayah_no': ayahNo,
      'thumn': thumn,
      'page': page,
      'rub': rub,
      'hizb': hizb,
      'juz': juz,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AyahModel &&
          runtimeType == other.runtimeType &&
          ayahId == other.ayahId &&
          surahNo == other.surahNo &&
          ayahNo == other.ayahNo &&
          thumn == other.thumn &&
          page == other.page &&
          rub == other.rub &&
          hizb == other.hizb &&
          juz == other.juz;

  @override
  int get hashCode =>
      ayahId.hashCode ^
      surahNo.hashCode ^
      ayahNo.hashCode ^
      thumn.hashCode ^
      page.hashCode ^
      rub.hashCode ^
      hizb.hashCode ^
      juz.hashCode;
}
