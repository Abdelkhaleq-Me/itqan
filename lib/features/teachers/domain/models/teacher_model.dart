class TeacherAssignedClass {
  final String classId;
  final String className;

  const TeacherAssignedClass({required this.classId, required this.className});

  factory TeacherAssignedClass.fromJson(Map<String, dynamic> json) {
    String name = '';
    final classesRaw = json['classes'];
    if (classesRaw is Map<String, dynamic>) {
      name = classesRaw['name']?.toString() ?? '';
    } else if (json['name'] != null) {
      name = json['name'].toString();
    }

    return TeacherAssignedClass(
      classId: json['class_id']?.toString() ?? json['id']?.toString() ?? '',
      className: name,
    );
  }

  Map<String, dynamic> toJson() => {'class_id': classId, 'name': className};
}

class TeacherModel {
  final String id;
  final String fullName;
  final String username;
  final String? phone;
  final String? avatarUrl;
  final String? bio;
  final String? whatsapp;
  final bool isActive;
  final bool mustChangePassword;
  final DateTime? createdAt;
  final List<TeacherAssignedClass> assignedClasses;

  const TeacherModel({
    required this.id,
    required this.fullName,
    required this.username,
    this.phone,
    this.avatarUrl,
    this.bio,
    this.whatsapp,
    this.isActive = true,
    this.mustChangePassword = true,
    this.createdAt,
    this.assignedClasses = const [],
  });

  List<String> get assignedClassIds =>
      assignedClasses.map((c) => c.classId).toList();

  List<String> get assignedClassNames =>
      assignedClasses.map((c) => c.className).toList();

  factory TeacherModel.fromJson(Map<String, dynamic> json) {
    final classes = <TeacherAssignedClass>[];
    final rawClassTeachers = json['class_teachers'];
    if (rawClassTeachers is List) {
      for (final item in rawClassTeachers) {
        if (item is Map<String, dynamic>) {
          classes.add(TeacherAssignedClass.fromJson(item));
        }
      }
    }

    return TeacherModel(
      id: json['id']?.toString() ?? '',
      fullName: json['full_name']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      phone: json['phone']?.toString(),
      avatarUrl: json['avatar_url']?.toString(),
      bio: json['bio']?.toString(),
      whatsapp: json['whatsapp']?.toString(),
      isActive: json['is_active'] as bool? ?? true,
      mustChangePassword: json['must_change_password'] as bool? ?? true,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      assignedClasses: classes,
    );
  }

  TeacherModel copyWith({
    String? id,
    String? fullName,
    String? username,
    String? phone,
    String? avatarUrl,
    String? bio,
    String? whatsapp,
    bool? isActive,
    bool? mustChangePassword,
    DateTime? createdAt,
    List<TeacherAssignedClass>? assignedClasses,
  }) {
    return TeacherModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      username: username ?? this.username,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      bio: bio ?? this.bio,
      whatsapp: whatsapp ?? this.whatsapp,
      isActive: isActive ?? this.isActive,
      mustChangePassword: mustChangePassword ?? this.mustChangePassword,
      createdAt: createdAt ?? this.createdAt,
      assignedClasses: assignedClasses ?? this.assignedClasses,
    );
  }
}
