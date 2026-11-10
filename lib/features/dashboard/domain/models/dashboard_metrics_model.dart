class ClassTodaySummary {
  final String classId;
  final String className;
  final int levelOrder;
  final int totalStudents;
  final int presentToday;
  final int recitedToday;

  const ClassTodaySummary({
    required this.classId,
    required this.className,
    required this.levelOrder,
    required this.totalStudents,
    required this.presentToday,
    required this.recitedToday,
  });

  factory ClassTodaySummary.fromJson(Map<String, dynamic> json) {
    return ClassTodaySummary(
      classId: json['class_id']?.toString() ?? '',
      className: json['class_name']?.toString() ?? '',
      levelOrder: (json['level_order'] as num?)?.toInt() ?? 0,
      totalStudents: (json['total_students'] as num?)?.toInt() ?? 0,
      presentToday: (json['present_today'] as num?)?.toInt() ?? 0,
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
  final double attendanceRate;
  final int recitedToday;
  final int totalRecitationsToday;
  final double weekAvgGrade;
  final List<ClassTodaySummary> classes;

  const DashboardMetricsModel({
    required this.date,
    required this.weekStart,
    required this.weekEnd,
    required this.totalActiveStudents,
    required this.presentToday,
    required this.absentToday,
    required this.lateToday,
    required this.excusedToday,
    required this.attendanceRate,
    required this.recitedToday,
    required this.totalRecitationsToday,
    required this.weekAvgGrade,
    required this.classes,
  });

  factory DashboardMetricsModel.fromJson(Map<String, dynamic> json) {
    final rawClasses = json['classes'] as List<dynamic>? ?? [];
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
      presentToday: (json['present_today'] as num?)?.toInt() ?? 0,
      absentToday: (json['absent_today'] as num?)?.toInt() ?? 0,
      lateToday: (json['late_today'] as num?)?.toInt() ?? 0,
      excusedToday: (json['excused_today'] as num?)?.toInt() ?? 0,
      attendanceRate: (json['attendance_rate'] as num?)?.toDouble() ?? 0.0,
      recitedToday: (json['recited_today'] as num?)?.toInt() ?? 0,
      totalRecitationsToday:
          (json['total_recitations_today'] as num?)?.toInt() ?? 0,
      weekAvgGrade: (json['week_avg_grade'] as num?)?.toDouble() ?? 0.0,
      classes: rawClasses
          .map((c) => ClassTodaySummary.fromJson(c as Map<String, dynamic>))
          .toList(),
    );
  }
}
