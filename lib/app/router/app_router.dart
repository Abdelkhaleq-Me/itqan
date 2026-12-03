import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:itqan/app/router/app_routes.dart';
import 'package:itqan/app/router/redirect_guard.dart';
import 'package:itqan/core/design_system/gallery/design_gallery_screen.dart';
import 'package:itqan/features/attendance/presentation/screens/attendance_screen.dart';
import 'package:itqan/features/auth/presentation/providers/auth_provider.dart';
import 'package:itqan/features/auth/presentation/screens/change_password_screen.dart';
import 'package:itqan/features/auth/presentation/screens/login_screen.dart';
import 'package:itqan/features/auth/presentation/screens/welcome_screen.dart';
import 'package:itqan/features/classes/presentation/screens/classes_list_screen.dart';
import 'package:itqan/features/dashboard/presentation/screens/admin_dashboard_screen.dart';
import 'package:itqan/features/dashboard/presentation/screens/teacher_today_screen.dart';
import 'package:itqan/features/profile/presentation/screens/profile_screen.dart';
import 'package:itqan/features/recitation/presentation/screens/recitation_form_screen.dart';
import 'package:itqan/features/reports/presentation/screens/reports_screen.dart';
import 'package:itqan/features/reports/presentation/screens/teacher_activity_report_screen.dart';
import 'package:itqan/features/settings/presentation/screens/audit_log_screen.dart';
import 'package:itqan/features/settings/presentation/screens/grade_scale_screen.dart';
import 'package:itqan/features/settings/presentation/screens/holidays_screen.dart';
import 'package:itqan/features/settings/presentation/screens/school_settings_screen.dart';
import 'package:itqan/features/students/presentation/screens/student_import_screen.dart';
import 'package:itqan/features/students/presentation/screens/student_profile_screen.dart';
import 'package:itqan/features/students/presentation/screens/students_list_screen.dart';
import 'package:itqan/features/teachers/presentation/screens/teachers_list_screen.dart';

/// Listenable that notifies [GoRouter] whenever [authNotifierProvider] emits a new state.
class RouterRefreshNotifier extends ChangeNotifier {
  final Ref _ref;

  RouterRefreshNotifier(this._ref) {
    _ref.listen(authNotifierProvider, (_, _) {
      notifyListeners();
    });
  }
}

final routerRefreshNotifierProvider = Provider<RouterRefreshNotifier>((ref) {
  final notifier = RouterRefreshNotifier(ref);
  ref.onDispose(notifier.dispose);
  return notifier;
});

/// Global root navigator key used for top-level navigation and overlay dialogs
/// (such as mandatory update alerts) mounted above or across route trees.
final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'rootNavigator');

final goRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = ref.watch(routerRefreshNotifierProvider);

  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.welcome,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final authState = ref.read(authNotifierProvider);
      return calculateAuthRedirect(
        currentPath: state.matchedLocation,
        status: authState.status,
        profile: authState.profile,
      );
    },
    routes: [
      GoRoute(
        path: AppRoutes.welcome,
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) {
          final role = state.uri.queryParameters['role'];
          return LoginScreen(initialRole: role);
        },
      ),
      GoRoute(
        path: AppRoutes.changePassword,
        builder: (context, state) => const ChangePasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.admin,
        builder: (context, state) => const AdminDashboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.adminClasses,
        builder: (context, state) => const ClassesListScreen(),
      ),
      GoRoute(
        path: AppRoutes.adminTeachers,
        builder: (context, state) => const TeachersListScreen(),
      ),
      GoRoute(
        path: AppRoutes.adminStudents,
        builder: (context, state) => const StudentsListScreen(),
      ),
      GoRoute(
        path: AppRoutes.adminStudentImport,
        builder: (context, state) => const StudentImportScreen(),
      ),
      GoRoute(
        path: AppRoutes.studentProfile,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return StudentProfileScreen(studentId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.profile,
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.reports,
        builder: (context, state) => const ReportsScreen(),
      ),
      GoRoute(
        path: AppRoutes.teacher,
        builder: (context, state) => const TeacherTodayScreen(),
      ),
      GoRoute(
        path: AppRoutes.attendance,
        builder: (context, state) {
          final classId = state.uri.queryParameters['classId'];
          final dateStr = state.uri.queryParameters['date'];
          final date = dateStr != null ? DateTime.tryParse(dateStr) : null;
          return AttendanceScreen(initialClassId: classId, initialDate: date);
        },
      ),
      GoRoute(
        path: AppRoutes.recitationNew,
        builder: (context, state) {
          final studentId = state.uri.queryParameters['studentId'] ?? '';
          final classId = state.uri.queryParameters['classId'] ?? '';
          final studentName = state.uri.queryParameters['studentName'];
          return RecitationFormScreen(
            studentId: studentId,
            classId: classId,
            studentName: studentName,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.recitationEdit,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          final studentId = state.uri.queryParameters['studentId'] ?? '';
          final classId = state.uri.queryParameters['classId'] ?? '';
          final studentName = state.uri.queryParameters['studentName'];
          return RecitationFormScreen(
            studentId: studentId,
            classId: classId,
            studentName: studentName,
            existingRecitationId: id,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.adminSettings,
        builder: (context, state) => const SchoolSettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.adminSettingsHolidays,
        builder: (context, state) => const HolidaysScreen(),
      ),
      GoRoute(
        path: AppRoutes.adminSettingsGrades,
        builder: (context, state) => const GradeScaleScreen(),
      ),
      GoRoute(
        path: AppRoutes.adminAuditLog,
        builder: (context, state) => const AuditLogScreen(),
      ),
      GoRoute(
        path: AppRoutes.teacherActivityReport,
        builder: (context, state) => const TeacherActivityReportScreen(),
      ),
      if (kDebugMode)
        GoRoute(
          path: AppRoutes.debugDesign,
          builder: (context, state) => const DesignGalleryScreen(),
        ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
