class StudentAlertModel {
  final String studentId;
  final int studentNo;
  final String studentName;
  final String classId;
  final String className;
  final String alertType; // consecutive_absence, no_recitation, promotion_ready
  final String title;
  final String message;
  final String severity; // danger, warning, info
  final dynamic metricValue;

  const StudentAlertModel({
    required this.studentId,
    required this.studentNo,
    required this.studentName,
    required this.classId,
    required this.className,
    required this.alertType,
    required this.title,
    required this.message,
    required this.severity,
    this.metricValue,
  });

  factory StudentAlertModel.fromJson(Map<String, dynamic> json) {
    return StudentAlertModel(
      studentId: json['student_id']?.toString() ?? '',
      studentNo: (json['student_no'] as num?)?.toInt() ?? 0,
      studentName: json['student_name']?.toString() ?? '',
      classId: json['class_id']?.toString() ?? '',
      className: json['class_name']?.toString() ?? '',
      alertType: json['alert_type']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      severity: json['severity']?.toString() ?? 'warning',
      metricValue: json['metric_value'],
    );
  }
}
