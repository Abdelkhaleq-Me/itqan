class StudentProgressModel {
  final String studentId;
  final int memorizedAyahs;
  final int memorizedThumns;
  final int memorizedRubs;
  final int memorizedHizbs;
  final int pagesTouched;
  final int? lastNewAyahId;
  final DateTime? lastNewDate;
  final DateTime? updatedAt;

  const StudentProgressModel({
    required this.studentId,
    this.memorizedAyahs = 0,
    this.memorizedThumns = 0,
    this.memorizedRubs = 0,
    this.memorizedHizbs = 0,
    this.pagesTouched = 0,
    this.lastNewAyahId,
    this.lastNewDate,
    this.updatedAt,
  });

  factory StudentProgressModel.fromJson(Map<String, dynamic> json) {
    return StudentProgressModel(
      studentId: json['student_id']?.toString() ?? '',
      memorizedAyahs: (json['memorized_ayahs'] as num?)?.toInt() ?? 0,
      memorizedThumns: (json['memorized_thumns'] as num?)?.toInt() ?? 0,
      memorizedRubs: (json['memorized_rubs'] as num?)?.toInt() ?? 0,
      memorizedHizbs: (json['memorized_hizbs'] as num?)?.toInt() ?? 0,
      pagesTouched: (json['pages_touched'] as num?)?.toInt() ?? 0,
      lastNewAyahId: (json['last_new_ayah_id'] as num?)?.toInt(),
      lastNewDate: json['last_new_date'] != null
          ? DateTime.tryParse(json['last_new_date'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
    );
  }
}
