abstract final class AppRoutes {
  static const String root = '/';
  static const String welcome = '/welcome';
  static const String login = '/login';
  static const String changePassword = '/change-password';
  static const String admin = '/admin';
  static const String adminClasses = '/admin/classes';
  static const String adminTeachers = '/admin/teachers';
  static const String adminStudents = '/admin/students';
  static const String adminStudentImport = '/admin/students/import';
  static const String studentProfile = '/students/:id';
  static const String profile = '/profile';
  static const String reports = '/reports';
  static const String teacher = '/teacher';
  static const String attendance = '/attendance';
  static const String recitationNew = '/recitations/new';
  static const String recitationEdit = '/recitations/edit/:id';
  static const String adminSettings = '/admin/settings';
  static const String adminSettingsHolidays = '/admin/settings/holidays';
  static const String adminSettingsGrades = '/admin/settings/grades';
  static const String adminAuditLog = '/admin/audit-log';
  static const String teacherActivityReport = '/reports/teachers-activity';
  static const String debugDesign = '/debug/design';
}
