class StudentMatrixRow {
  final String studentId;
  final int studentNo;
  final String fullName;
  final String? classId;
  final String? className;
  final Map<String, String> records;
  final int presentCount;
  final int absentCount;
  final int lateCount;
  final int excusedCount;
  final int totalRecorded;
  final double attendanceRate;

  const StudentMatrixRow({
    required this.studentId,
    required this.studentNo,
    required this.fullName,
    this.classId,
    this.className,
    required this.records,
    this.presentCount = 0,
    this.absentCount = 0,
    this.lateCount = 0,
    this.excusedCount = 0,
    this.totalRecorded = 0,
    this.attendanceRate = 0.0,
  });

  factory StudentMatrixRow.fromJson(Map<String, dynamic> json) {
    final rawRecords = json['records'] as Map<String, dynamic>? ?? {};
    final mappedRecords = rawRecords.map((k, v) => MapEntry(k, v.toString()));

    return StudentMatrixRow(
      studentId: json['student_id']?.toString() ?? '',
      studentNo: (json['student_no'] as num?)?.toInt() ?? 0,
      fullName: json['full_name']?.toString() ?? '',
      classId: json['class_id']?.toString(),
      className: json['class_name']?.toString(),
      records: mappedRecords,
      presentCount: (json['present_count'] as num?)?.toInt() ?? 0,
      absentCount: (json['absent_count'] as num?)?.toInt() ?? 0,
      lateCount: (json['late_count'] as num?)?.toInt() ?? 0,
      excusedCount: (json['excused_count'] as num?)?.toInt() ?? 0,
      totalRecorded: (json['total_recorded'] as num?)?.toInt() ?? 0,
      attendanceRate: (json['attendance_rate'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class AttendanceMatrixModel {
  final String classId;
  final String className;
  final DateTime fromDate;
  final DateTime toDate;
  final List<DateTime> dates;
  final List<StudentMatrixRow> students;

  const AttendanceMatrixModel({
    required this.classId,
    required this.className,
    required this.fromDate,
    required this.toDate,
    required this.dates,
    required this.students,
  });

  factory AttendanceMatrixModel.fromJson(Map<String, dynamic> json) {
    final rawDates = json['dates'] as List<dynamic>? ?? [];
    final dateList = rawDates
        .map((d) => DateTime.tryParse(d.toString()) ?? DateTime.now())
        .toList();

    final rawStudents = json['students'] as List<dynamic>? ?? [];
    final studentList = rawStudents
        .map((s) => StudentMatrixRow.fromJson(s as Map<String, dynamic>))
        .toList();

    return AttendanceMatrixModel(
      classId: json['class_id']?.toString() ?? '',
      className: json['class_name']?.toString() ?? '',
      fromDate:
          DateTime.tryParse(json['from_date']?.toString() ?? '') ??
          DateTime.now(),
      toDate:
          DateTime.tryParse(json['to_date']?.toString() ?? '') ??
          DateTime.now(),
      dates: dateList,
      students: studentList,
    );
  }
}
