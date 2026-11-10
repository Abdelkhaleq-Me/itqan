class ClassWithoutAttendance {
  final String classId;
  final String className;

  const ClassWithoutAttendance({
    required this.classId,
    required this.className,
  });

  factory ClassWithoutAttendance.fromJson(Map<String, dynamic> json) {
    return ClassWithoutAttendance(
      classId: json['class_id']?.toString() ?? '',
      className: json['class_name']?.toString() ?? '',
    );
  }
}

class ClassTodaySummary {
  final String classId;
  final String className;
  final int levelOrder;
  final int totalStudents;
  final int presentToday;
  final int recordedToday;
  final bool attendanceTaken;
  final int recitedToday;

  const ClassTodaySummary({
    required this.classId,
    required this.className,
    required this.levelOrder,
    required this.totalStudents,
    required this.presentToday,
    this.recordedToday = 0,
    this.attendanceTaken = false,
    required this.recitedToday,
  });

  factory ClassTodaySummary.fromJson(Map<String, dynamic> json) {
    final recorded = (json['recorded_today'] as num?)?.toInt() ?? 0;
    return ClassTodaySummary(
      classId: json['class_id']?.toString() ?? '',
      className: json['class_name']?.toString() ?? '',
      levelOrder: (json['level_order'] as num?)?.toInt() ?? 0,
      totalStudents: (json['total_students'] as num?)?.toInt() ?? 0,
      presentToday: (json['present_today'] as num?)?.toInt() ?? 0,
      recordedToday: recorded,
      attendanceTaken: (json['attendance_taken'] as bool?) ?? (recorded > 0),
      recitedToday: (json['recited_today'] as num?)?.toInt() ?? 0,
    );
  }
}

class DashboardMetricsModel {
  final DateTime date;
  final DateTime weekStart;
  final DateTime weekEnd;
  final int totalActiveStudents;
  final int presentToday;
  final int absentToday;
  final int lateToday;
  final int excusedToday;
  final int recordedToday;
  final double attendanceRate;
  final int recitedToday;
  final int totalRecitationsToday;
  final double weekAvgGrade;
  final List<ClassTodaySummary> classes;
  final List<ClassWithoutAttendance> classesWithoutAttendance;

  const DashboardMetricsModel({
    required this.date,
    required this.weekStart,
    required this.weekEnd,
    required this.totalActiveStudents,
    required this.presentToday,
    required this.absentToday,
    required this.lateToday,
    required this.excusedToday,
    this.recordedToday = 0,
    required this.attendanceRate,
    required this.recitedToday,
    required this.totalRecitationsToday,
    required this.weekAvgGrade,
    required this.classes,
    this.classesWithoutAttendance = const [],
  });

  factory DashboardMetricsModel.fromJson(Map<String, dynamic> json) {
    final rawClasses = json['classes'] as List<dynamic>? ?? [];
    final rawMissing =
        json['classes_without_attendance'] as List<dynamic>? ?? [];

    final pres = (json['present_today'] as num?)?.toInt() ?? 0;
    final abs = (json['absent_today'] as num?)?.toInt() ?? 0;
    final late = (json['late_today'] as num?)?.toInt() ?? 0;
    final exc = (json['excused_today'] as num?)?.toInt() ?? 0;
    final rec =
        (json['recorded_today'] as num?)?.toInt() ?? (pres + abs + late + exc);

    return DashboardMetricsModel(
      date: DateTime.tryParse(json['date']?.toString() ?? '') ?? DateTime.now(),
      weekStart:
          DateTime.tryParse(json['week_start']?.toString() ?? '') ??
          DateTime.now(),
      weekEnd:
          DateTime.tryParse(json['week_end']?.toString() ?? '') ??
          DateTime.now(),
      totalActiveStudents:
          (json['total_active_students'] as num?)?.toInt() ?? 0,
      presentToday: pres,
      absentToday: abs,
      lateToday: late,
      excusedToday: exc,
      recordedToday: rec,
      attendanceRate: (json['attendance_rate'] as num?)?.toDouble() ?? 0.0,
      recitedToday: (json['recited_today'] as num?)?.toInt() ?? 0,
      totalRecitationsToday:
          (json['total_recitations_today'] as num?)?.toInt() ?? 0,
      weekAvgGrade: (json['week_avg_grade'] as num?)?.toDouble() ?? 0.0,
      classes: rawClasses
          .map((c) => ClassTodaySummary.fromJson(c as Map<String, dynamic>))
          .toList(),
      classesWithoutAttendance: rawMissing
          .map(
            (c) => ClassWithoutAttendance.fromJson(c as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}
