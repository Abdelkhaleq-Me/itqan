class ClassModel {
  final String id;
  final String name;
  final int levelOrder;
  final String? description;
  final int? targetFromAyahId;
  final int? targetToAyahId;
  final bool isActive;
  final DateTime? createdAt;
  final List<String> assignedTeacherNames;
  final List<String> assignedTeacherIds;
  final int studentsCount;

  const ClassModel({
    required this.id,
    required this.name,
    required this.levelOrder,
    this.description,
    this.targetFromAyahId,
    this.targetToAyahId,
    this.isActive = true,
    this.createdAt,
    this.assignedTeacherNames = const [],
    this.assignedTeacherIds = const [],
    this.studentsCount = 0,
  });

  factory ClassModel.fromJson(Map<String, dynamic> json) {
    // Parse teachers from join if present: class_teachers(teacher_id, profiles(full_name))
    final teacherNames = <String>[];
    final teacherIds = <String>[];
    final classTeachersRaw = json['class_teachers'];
    if (classTeachersRaw is List) {
      for (final ct in classTeachersRaw) {
        if (ct is Map<String, dynamic>) {
          final teacherId = ct['teacher_id']?.toString();
          if (teacherId != null && teacherId.isNotEmpty) {
            teacherIds.add(teacherId);
          }
          final profile = ct['profiles'];
          if (profile is Map<String, dynamic>) {
            final fullName = profile['full_name']?.toString();
            if (fullName != null && fullName.isNotEmpty) {
              teacherNames.add(fullName);
            }
          }
        }
      }
    }

    // Parse students count from join if present: students(count)
    int count = 0;
    final studentsRaw = json['students'];
    if (studentsRaw is List && studentsRaw.isNotEmpty) {
      final first = studentsRaw.first;
      if (first is Map<String, dynamic> && first['count'] != null) {
        count = (first['count'] as num).toInt();
      }
    } else if (json['students_count'] != null) {
      count = (json['students_count'] as num).toInt();
    }

    return ClassModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      levelOrder: (json['level_order'] as num?)?.toInt() ?? 0,
      description: json['description']?.toString(),
      targetFromAyahId: (json['target_from_ayah_id'] as num?)?.toInt(),
      targetToAyahId: (json['target_to_ayah_id'] as num?)?.toInt(),
      isActive: json['is_active'] as bool? ?? true,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      assignedTeacherNames: teacherNames,
      assignedTeacherIds: teacherIds,
      studentsCount: count,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'level_order': levelOrder,
      if (description != null) 'description': description,
      if (targetFromAyahId != null) 'target_from_ayah_id': targetFromAyahId,
      if (targetToAyahId != null) 'target_to_ayah_id': targetToAyahId,
      'is_active': isActive,
    };
  }

  ClassModel copyWith({
    String? id,
    String? name,
    int? levelOrder,
    String? description,
    int? targetFromAyahId,
    int? targetToAyahId,
    bool? isActive,
    DateTime? createdAt,
    List<String>? assignedTeacherNames,
    List<String>? assignedTeacherIds,
    int? studentsCount,
  }) {
    return ClassModel(
      id: id ?? this.id,
      name: name ?? this.name,
      levelOrder: levelOrder ?? this.levelOrder,
      description: description ?? this.description,
      targetFromAyahId: targetFromAyahId ?? this.targetFromAyahId,
      targetToAyahId: targetToAyahId ?? this.targetToAyahId,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      assignedTeacherNames: assignedTeacherNames ?? this.assignedTeacherNames,
      assignedTeacherIds: assignedTeacherIds ?? this.assignedTeacherIds,
      studentsCount: studentsCount ?? this.studentsCount,
    );
  }
}
