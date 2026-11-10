class StudentImportRow {
  final int rowNumber;
  final String fullName;
  final String? rawBirthDate;
  final DateTime? parsedBirthDate;
  final String? guardianName;
  final String? guardianPhone;
  final String? className;
  final String? resolvedClassId;
  final List<String> errors;

  const StudentImportRow({
    required this.rowNumber,
    required this.fullName,
    this.rawBirthDate,
    this.parsedBirthDate,
    this.guardianName,
    this.guardianPhone,
    this.className,
    this.resolvedClassId,
    this.errors = const [],
  });

  bool get isValid => errors.isEmpty;

  Map<String, dynamic> toDatabaseMap() {
    return {
      'full_name': fullName.trim(),
      if (parsedBirthDate != null)
        'birth_date':
            '${parsedBirthDate!.year.toString().padLeft(4, '0')}-${parsedBirthDate!.month.toString().padLeft(2, '0')}-${parsedBirthDate!.day.toString().padLeft(2, '0')}',
      if (guardianName != null && guardianName!.trim().isNotEmpty)
        'guardian_name': guardianName!.trim(),
      if (guardianPhone != null && guardianPhone!.trim().isNotEmpty)
        'guardian_phone': guardianPhone!.trim(),
      'class_id': resolvedClassId,
      'status': 'active',
    };
  }
}
