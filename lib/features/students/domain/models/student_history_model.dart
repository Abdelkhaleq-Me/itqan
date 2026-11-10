class StudentHistoryModel {
  final int id;
  final String studentId;
  final String? fromClassId;
  final String? fromClassName;
  final String? toClassId;
  final String? toClassName;
  final String? movedByName;
  final DateTime movedAt;

  const StudentHistoryModel({
    required this.id,
    required this.studentId,
    this.fromClassId,
    this.fromClassName,
    this.toClassId,
    this.toClassName,
    this.movedByName,
    required this.movedAt,
  });

  factory StudentHistoryModel.fromJson(Map<String, dynamic> json) {
    String? fromName;
    final fromRaw = json['from_class'];
    if (fromRaw is Map<String, dynamic>) {
      fromName = fromRaw['name']?.toString();
    } else if (json['from_class_name'] != null) {
      fromName = json['from_class_name'].toString();
    }

    String? toName;
    final toRaw = json['to_class'];
    if (toRaw is Map<String, dynamic>) {
      toName = toRaw['name']?.toString();
    } else if (json['to_class_name'] != null) {
      toName = json['to_class_name'].toString();
    }

    String? movedBy;
    final profileRaw = json['profiles'];
    if (profileRaw is Map<String, dynamic>) {
      movedBy = profileRaw['full_name']?.toString();
    } else if (json['moved_by_name'] != null) {
      movedBy = json['moved_by_name'].toString();
    }

    return StudentHistoryModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      studentId: json['student_id']?.toString() ?? '',
      fromClassId: json['from_class_id']?.toString(),
      fromClassName: fromName,
      toClassId: json['to_class_id']?.toString(),
      toClassName: toName,
      movedByName: movedBy,
      movedAt:
          DateTime.tryParse(json['moved_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}
