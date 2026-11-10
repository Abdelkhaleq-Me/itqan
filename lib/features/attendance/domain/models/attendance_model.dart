import 'package:itqan/features/attendance/domain/models/attendance_status.dart';

class AttendanceModel {
  final String id;
  final String studentId;
  final String classId;
  final DateTime sessionDate;
  final int session;
  final AttendanceStatus status;
  final String? note;
  final String? recordedBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? studentName;
  final int? studentNo;

  const AttendanceModel({
    this.id = '',
    required this.studentId,
    required this.classId,
    required this.sessionDate,
    this.session = 1,
    this.status = AttendanceStatus.present,
    this.note,
    this.recordedBy,
    this.createdAt,
    this.updatedAt,
    this.studentName,
    this.studentNo,
  });

  AttendanceModel copyWith({
    String? id,
    String? studentId,
    String? classId,
    DateTime? sessionDate,
    int? session,
    AttendanceStatus? status,
    String? note,
    String? recordedBy,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? studentName,
    int? studentNo,
  }) {
    return AttendanceModel(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      classId: classId ?? this.classId,
      sessionDate: sessionDate ?? this.sessionDate,
      session: session ?? this.session,
      status: status ?? this.status,
      note: note ?? this.note,
      recordedBy: recordedBy ?? this.recordedBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      studentName: studentName ?? this.studentName,
      studentNo: studentNo ?? this.studentNo,
    );
  }

  factory AttendanceModel.fromMap(Map<String, dynamic> map) {
    // Extract student data if joined
    String? sName;
    int? sNo;
    if (map['students'] is Map<String, dynamic>) {
      final sMap = map['students'] as Map<String, dynamic>;
      sName = sMap['full_name'] as String?;
      sNo = sMap['student_no'] as int?;
    }

    return AttendanceModel(
      id: map['id']?.toString() ?? '',
      studentId: map['student_id']?.toString() ?? '',
      classId: map['class_id']?.toString() ?? '',
      sessionDate: map['session_date'] != null
          ? DateTime.parse(map['session_date'].toString())
          : DateTime.now(),
      session: (map['session'] as num?)?.toInt() ?? 1,
      status: AttendanceStatus.fromString(map['status']?.toString()),
      note: map['note'] as String?,
      recordedBy: map['recorded_by']?.toString(),
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'].toString())
          : null,
      updatedAt: map['updated_at'] != null
          ? DateTime.tryParse(map['updated_at'].toString())
          : null,
      studentName: sName,
      studentNo: sNo,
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
      'status': status.code,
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
      other is AttendanceModel &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          studentId == other.studentId &&
          classId == other.classId &&
          sessionDate.year == other.sessionDate.year &&
          sessionDate.month == other.sessionDate.month &&
          sessionDate.day == other.sessionDate.day &&
          session == other.session &&
          status == other.status &&
          note == other.note;

  @override
  int get hashCode =>
      id.hashCode ^
      studentId.hashCode ^
      classId.hashCode ^
      sessionDate.hashCode ^
      session.hashCode ^
      status.hashCode ^
      note.hashCode;
}
