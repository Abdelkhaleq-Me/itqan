enum TeacherActivityStatus { regular, delayed, inactive }

class TeacherActivityModel {
  final String teacherId;
  final String fullName;
  final List<String> assignedClasses;
  final int daysAttendanceRecorded;
  final int recitationsRecorded;
  final DateTime? lastActiveDate;

  const TeacherActivityModel({
    required this.teacherId,
    required this.fullName,
    required this.assignedClasses,
    required this.daysAttendanceRecorded,
    required this.recitationsRecorded,
    this.lastActiveDate,
  });

  factory TeacherActivityModel.fromMap(Map<String, dynamic> map) {
    List<String> parseClasses(dynamic raw) {
      if (raw is List) {
        return raw.map((e) => e.toString()).toList();
      }
      return [];
    }

    DateTime? parseDate(dynamic raw) {
      if (raw == null) return null;
      return DateTime.tryParse(raw.toString());
    }

    return TeacherActivityModel(
      teacherId: map['teacher_id'] as String,
      fullName: map['full_name'] as String? ?? '',
      assignedClasses: parseClasses(map['assigned_classes']),
      daysAttendanceRecorded:
          (map['days_attendance_recorded'] as num?)?.toInt() ?? 0,
      recitationsRecorded: (map['recitations_recorded'] as num?)?.toInt() ?? 0,
      lastActiveDate: parseDate(map['last_active_date']),
    );
  }

  TeacherActivityStatus calculateStatus(int expectedSchoolDays) {
    if (expectedSchoolDays <= 0) {
      return daysAttendanceRecorded > 0
          ? TeacherActivityStatus.regular
          : TeacherActivityStatus.inactive;
    }

    final ratio = daysAttendanceRecorded / expectedSchoolDays;
    if (ratio >= 0.8) {
      return TeacherActivityStatus.regular;
    } else if (daysAttendanceRecorded > 0) {
      return TeacherActivityStatus.delayed;
    } else {
      return TeacherActivityStatus.inactive;
    }
  }
}
