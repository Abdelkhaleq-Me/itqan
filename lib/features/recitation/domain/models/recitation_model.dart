import 'package:itqan/features/recitation/domain/models/grade_scale.dart';
import 'package:itqan/features/recitation/domain/models/recitation_kind.dart';

class RecitationModel {
  final String id;
  final String studentId;
  final String classId;
  final DateTime sessionDate;
  final int session;
  final RecitationKind kind;
  final int fromAyahId;
  final int toAyahId;
  final GradeScale grade;
  final int mistakes;
  final int hesitations;
  final String? note;
  final String? recordedBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? studentName;

  const RecitationModel({
    this.id = '',
    required this.studentId,
    required this.classId,
    required this.sessionDate,
    this.session = 1,
    this.kind = RecitationKind.newRecitation,
    required this.fromAyahId,
    required this.toAyahId,
    this.grade = GradeScale.excellent,
    this.mistakes = 0,
    this.hesitations = 0,
    this.note,
    this.recordedBy,
    this.createdAt,
    this.updatedAt,
    this.studentName,
  }) : assert(toAyahId >= fromAyahId, 'toAyahId must be >= fromAyahId');

  RecitationModel copyWith({
    String? id,
    String? studentId,
    String? classId,
    DateTime? sessionDate,
    int? session,
    RecitationKind? kind,
    int? fromAyahId,
    int? toAyahId,
    GradeScale? grade,
    int? mistakes,
    int? hesitations,
    String? note,
    String? recordedBy,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? studentName,
  }) {
    return RecitationModel(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      classId: classId ?? this.classId,
      sessionDate: sessionDate ?? this.sessionDate,
      session: session ?? this.session,
      kind: kind ?? this.kind,
      fromAyahId: fromAyahId ?? this.fromAyahId,
      toAyahId: toAyahId ?? this.toAyahId,
      grade: grade ?? this.grade,
      mistakes: mistakes ?? this.mistakes,
      hesitations: hesitations ?? this.hesitations,
      note: note ?? this.note,
      recordedBy: recordedBy ?? this.recordedBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      studentName: studentName ?? this.studentName,
    );
  }

  factory RecitationModel.fromMap(Map<String, dynamic> map) {
    String? sName;
    if (map['students'] is Map<String, dynamic>) {
      sName = (map['students'] as Map<String, dynamic>)['full_name'] as String?;
    }

    return RecitationModel(
      id: map['id']?.toString() ?? '',
      studentId: map['student_id']?.toString() ?? '',
      classId: map['class_id']?.toString() ?? '',
      sessionDate: map['session_date'] != null
          ? DateTime.parse(map['session_date'].toString())
          : DateTime.now(),
      session: (map['session'] as num?)?.toInt() ?? 1,
      kind: RecitationKind.fromString(map['kind']?.toString()),
      fromAyahId: (map['from_ayah_id'] as num?)?.toInt() ?? 1,
      toAyahId: (map['to_ayah_id'] as num?)?.toInt() ?? 1,
      grade: GradeScale.fromString(map['grade_code']?.toString()),
      mistakes: (map['mistakes'] as num?)?.toInt() ?? 0,
      hesitations: (map['hesitations'] as num?)?.toInt() ?? 0,
      note: map['note'] as String?,
      recordedBy: map['recorded_by']?.toString(),
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'].toString())
          : null,
      updatedAt: map['updated_at'] != null
          ? DateTime.tryParse(map['updated_at'].toString())
          : null,
      studentName: sName,
    );
  }

  Map<String, dynamic> toMap({String? actorId}) {
    final dateStr =
        '${sessionDate.year.toString().padLeft(4, '0')}-${sessionDate.month.toString().padLeft(2, '0')}-${sessionDate.day.toString().padLeft(2, '0')}';

    final data = <String, dynamic>{
      'student_id': studentId,
      'class_id': classId,
      'session_date': dateStr,
      'session': session,
      'kind': kind.code,
      'from_ayah_id': fromAyahId,
      'to_ayah_id': toAyahId,
      'grade_code': grade.code,
      'mistakes': mistakes,
      'hesitations': hesitations,
      'note': (note != null && note!.trim().isNotEmpty) ? note!.trim() : null,
    };

    if (id.isNotEmpty) {
      data['id'] = id;
    }
    if (actorId != null && actorId.isNotEmpty) {
      data['recorded_by'] = actorId;
    }

    return data;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RecitationModel &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          studentId == other.studentId &&
          classId == other.classId &&
          sessionDate.year == other.sessionDate.year &&
          sessionDate.month == other.sessionDate.month &&
          sessionDate.day == other.sessionDate.day &&
          session == other.session &&
          kind == other.kind &&
          fromAyahId == other.fromAyahId &&
          toAyahId == other.toAyahId &&
          grade == other.grade &&
          mistakes == other.mistakes &&
          hesitations == other.hesitations &&
          note == other.note;

  @override
  int get hashCode =>
      id.hashCode ^
      studentId.hashCode ^
      classId.hashCode ^
      sessionDate.hashCode ^
      session.hashCode ^
      kind.hashCode ^
      fromAyahId.hashCode ^
      toAyahId.hashCode ^
      grade.hashCode ^
      mistakes.hashCode ^
      hesitations.hashCode ^
      note.hashCode;
}
