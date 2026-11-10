import 'package:itqan/features/students/domain/models/student_status.dart';

class StudentModel {
  final String id;
  final int studentNo;
  final String fullName;
  final DateTime? birthDate;
  final String? guardianName;
  final String? guardianPhone;
  final String? classId;
  final String? className;
  final StudentStatus status;
  final DateTime? enrolledOn;
  final String? notes;
  final DateTime? createdAt;

  const StudentModel({
    required this.id,
    this.studentNo = 0,
    required this.fullName,
    this.birthDate,
    this.guardianName,
    this.guardianPhone,
    this.classId,
    this.className,
    this.status = StudentStatus.active,
    this.enrolledOn,
    this.notes,
    this.createdAt,
  });

  factory StudentModel.fromJson(Map<String, dynamic> json) {
    String? resolvedClassName;
    final classesRaw = json['classes'];
    if (classesRaw is Map<String, dynamic>) {
      resolvedClassName = classesRaw['name']?.toString();
    } else if (json['class_name'] != null) {
      resolvedClassName = json['class_name'].toString();
    }

    return StudentModel(
      id: json['id']?.toString() ?? '',
      studentNo: (json['student_no'] as num?)?.toInt() ?? 0,
      fullName: json['full_name']?.toString() ?? '',
      birthDate: json['birth_date'] != null
          ? DateTime.tryParse(json['birth_date'].toString())
          : null,
      guardianName: json['guardian_name']?.toString(),
      guardianPhone: json['guardian_phone']?.toString(),
      classId: json['class_id']?.toString(),
      className: resolvedClassName,
      status: StudentStatus.fromString(json['status']?.toString()),
      enrolledOn: json['enrolled_on'] != null
          ? DateTime.tryParse(json['enrolled_on'].toString())
          : null,
      notes: json['notes']?.toString(),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'full_name': fullName,
      if (birthDate != null)
        'birth_date':
            '${birthDate!.year.toString().padLeft(4, '0')}-${birthDate!.month.toString().padLeft(2, '0')}-${birthDate!.day.toString().padLeft(2, '0')}',
      if (guardianName != null) 'guardian_name': guardianName,
      if (guardianPhone != null) 'guardian_phone': guardianPhone,
      'class_id': classId,
      'status': status.value,
      if (notes != null) 'notes': notes,
    };
  }

  StudentModel copyWith({
    String? id,
    int? studentNo,
    String? fullName,
    DateTime? birthDate,
    String? guardianName,
    String? guardianPhone,
    String? classId,
    String? className,
    StudentStatus? status,
    DateTime? enrolledOn,
    String? notes,
    DateTime? createdAt,
  }) {
    return StudentModel(
      id: id ?? this.id,
      studentNo: studentNo ?? this.studentNo,
      fullName: fullName ?? this.fullName,
      birthDate: birthDate ?? this.birthDate,
      guardianName: guardianName ?? this.guardianName,
      guardianPhone: guardianPhone ?? this.guardianPhone,
      classId: classId ?? this.classId,
      className: className ?? this.className,
      status: status ?? this.status,
      enrolledOn: enrolledOn ?? this.enrolledOn,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
