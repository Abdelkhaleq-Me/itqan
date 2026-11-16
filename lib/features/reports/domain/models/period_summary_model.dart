class PeriodAttendanceSummary {
  final int totalSessions;
  final int recordedSessions;
  final int presentCount;
  final int absentCount;
  final int lateCount;
  final int excusedCount;
  final double attendanceRate;

  const PeriodAttendanceSummary({
    this.totalSessions = 0,
    this.recordedSessions = 0,
    this.presentCount = 0,
    this.absentCount = 0,
    this.lateCount = 0,
    this.excusedCount = 0,
    this.attendanceRate = 0.0,
  });

  factory PeriodAttendanceSummary.fromJson(Map<String, dynamic> json) {
    final total = (json['total_sessions'] as num?)?.toInt() ?? 0;
    return PeriodAttendanceSummary(
      totalSessions: total,
      recordedSessions: (json['recorded_sessions'] as num?)?.toInt() ?? total,
      presentCount: (json['present_count'] as num?)?.toInt() ?? 0,
      absentCount: (json['absent_count'] as num?)?.toInt() ?? 0,
      lateCount: (json['late_count'] as num?)?.toInt() ?? 0,
      excusedCount: (json['excused_count'] as num?)?.toInt() ?? 0,
      attendanceRate: (json['attendance_rate'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class PeriodRecitationSummary {
  final int totalCount;
  final int newCount;
  final int nearReviewCount;
  final int farReviewCount;
  final int newAyahsCount;
  final double avgGradeScore;
  final int totalMistakes;
  final int totalHesitations;

  const PeriodRecitationSummary({
    this.totalCount = 0,
    this.newCount = 0,
    this.nearReviewCount = 0,
    this.farReviewCount = 0,
    this.newAyahsCount = 0,
    this.avgGradeScore = 0.0,
    this.totalMistakes = 0,
    this.totalHesitations = 0,
  });

  factory PeriodRecitationSummary.fromJson(Map<String, dynamic> json) {
    return PeriodRecitationSummary(
      totalCount: (json['total_count'] as num?)?.toInt() ?? 0,
      newCount: (json['new_count'] as num?)?.toInt() ?? 0,
      nearReviewCount: (json['near_review_count'] as num?)?.toInt() ?? 0,
      farReviewCount: (json['far_review_count'] as num?)?.toInt() ?? 0,
      newAyahsCount:
          ((json['new_ayahs_count'] ?? json['new_ayahs']) as num?)?.toInt() ??
          0,
      avgGradeScore:
          ((json['avg_grade_score'] ?? json['avg_score']) as num?)
              ?.toDouble() ??
          0.0,
      totalMistakes: (json['total_mistakes'] as num?)?.toInt() ?? 0,
      totalHesitations: (json['total_hesitations'] as num?)?.toInt() ?? 0,
    );
  }
}

class StudentPeriodPerformance {
  final String studentId;
  final int studentNo;
  final String fullName;
  final String className;
  final int totalAttendance;
  final int presentAttendance;
  final int absentAttendance;
  final int lateAttendance;
  final int excusedAttendance;
  final double attendanceRate;
  final int recitationsCount;
  final int newAyahs;
  final double avgScore;
  final int mistakes;
  final int hesitations;

  const StudentPeriodPerformance({
    required this.studentId,
    required this.studentNo,
    required this.fullName,
    required this.className,
    this.totalAttendance = 0,
    this.presentAttendance = 0,
    this.absentAttendance = 0,
    this.lateAttendance = 0,
    this.excusedAttendance = 0,
    this.attendanceRate = 0.0,
    this.recitationsCount = 0,
    this.newAyahs = 0,
    this.avgScore = 0.0,
    this.mistakes = 0,
    this.hesitations = 0,
  });

  factory StudentPeriodPerformance.fromJson(Map<String, dynamic> json) {
    return StudentPeriodPerformance(
      studentId: json['student_id']?.toString() ?? '',
      studentNo: (json['student_no'] as num?)?.toInt() ?? 0,
      fullName: json['full_name']?.toString() ?? '',
      className: json['class_name']?.toString() ?? '',
      totalAttendance: (json['total_attendance'] as num?)?.toInt() ?? 0,
      presentAttendance: (json['present_attendance'] as num?)?.toInt() ?? 0,
      absentAttendance: (json['absent_attendance'] as num?)?.toInt() ?? 0,
      lateAttendance: (json['late_attendance'] as num?)?.toInt() ?? 0,
      excusedAttendance: (json['excused_attendance'] as num?)?.toInt() ?? 0,
      attendanceRate: (json['attendance_rate'] as num?)?.toDouble() ?? 0.0,
      recitationsCount: (json['recitations_count'] as num?)?.toInt() ?? 0,
      newAyahs: (json['new_ayahs'] as num?)?.toInt() ?? 0,
      avgScore: (json['avg_score'] as num?)?.toDouble() ?? 0.0,
      mistakes: (json['mistakes'] as num?)?.toInt() ?? 0,
      hesitations: (json['hesitations'] as num?)?.toInt() ?? 0,
    );
  }
}

class PeriodSummaryModel {
  final DateTime fromDate;
  final DateTime toDate;
  final String? classId;
  final String? studentId;
  final PeriodAttendanceSummary attendance;
  final PeriodRecitationSummary recitations;
  final List<StudentPeriodPerformance> students;

  const PeriodSummaryModel({
    required this.fromDate,
    required this.toDate,
    this.classId,
    this.studentId,
    required this.attendance,
    required this.recitations,
    required this.students,
  });

  factory PeriodSummaryModel.fromJson(Map<String, dynamic> json) {
    final rawStudents = json['students'] as List<dynamic>? ?? [];
    return PeriodSummaryModel(
      fromDate:
          DateTime.tryParse(json['from_date']?.toString() ?? '') ??
          DateTime.now(),
      toDate:
          DateTime.tryParse(json['to_date']?.toString() ?? '') ??
          DateTime.now(),
      classId: json['class_id']?.toString(),
      studentId: json['student_id']?.toString(),
      attendance: PeriodAttendanceSummary.fromJson(
        json['attendance'] as Map<String, dynamic>? ?? {},
      ),
      recitations: PeriodRecitationSummary.fromJson(
        json['recitations'] as Map<String, dynamic>? ?? {},
      ),
      students: rawStudents
          .map(
            (s) => StudentPeriodPerformance.fromJson(s as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}
