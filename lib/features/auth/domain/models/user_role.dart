/// The system roles for users of Itqan app as defined in Supabase enum `user_role`.
enum UserRole {
  admin,
  teacher;

  static UserRole fromString(String? value) {
    switch (value?.trim().toLowerCase()) {
      case 'admin':
        return UserRole.admin;
      case 'teacher':
      default:
        return UserRole.teacher;
    }
  }

  String toJson() => name;
}
