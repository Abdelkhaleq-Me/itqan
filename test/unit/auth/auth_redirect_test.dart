import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/app/router/app_routes.dart';
import 'package:itqan/app/router/redirect_guard.dart';
import 'package:itqan/features/auth/domain/models/auth_state.dart';
import 'package:itqan/features/auth/domain/models/user_profile.dart';
import 'package:itqan/features/auth/domain/models/user_role.dart';

void main() {
  group('calculateAuthRedirect', () {
    final now = DateTime.now();

    final testAdminProfile = UserProfile(
      id: 'admin-uuid-1',
      fullName: 'المدير أحمد',
      username: 'ahmed',
      role: UserRole.admin,
      isActive: true,
      mustChangePassword: false,
      createdAt: now,
    );

    final testTeacherProfile = UserProfile(
      id: 'teacher-uuid-2',
      fullName: 'الأستاذ عمر',
      username: 'omar',
      role: UserRole.teacher,
      isActive: true,
      mustChangePassword: false,
      createdAt: now,
    );

    final mustChangePassProfile = testTeacherProfile.copyWith(
      mustChangePassword: true,
    );

    final inactiveProfile = testTeacherProfile.copyWith(isActive: false);

    group('Initial status', () {
      test('does not redirect during initial boot on any route', () {
        expect(
          calculateAuthRedirect(
            currentPath: AppRoutes.login,
            status: AuthStatus.initial,
          ),
          isNull,
        );

        expect(
          calculateAuthRedirect(
            currentPath: AppRoutes.admin,
            status: AuthStatus.initial,
          ),
          isNull,
        );
      });
    });

    group('Unauthenticated status', () {
      test('allows staying on login route', () {
        final redirect = calculateAuthRedirect(
          currentPath: AppRoutes.login,
          status: AuthStatus.unauthenticated,
        );
        expect(redirect, isNull);
      });

      test('allows staying on welcome route', () {
        final redirect = calculateAuthRedirect(
          currentPath: AppRoutes.welcome,
          status: AuthStatus.unauthenticated,
        );
        expect(redirect, isNull);
      });

      test('redirects to /welcome from any protected route', () {
        for (final path in [
          AppRoutes.root,
          AppRoutes.admin,
          AppRoutes.teacher,
          AppRoutes.changePassword,
          '/admin/teachers',
        ]) {
          final redirect = calculateAuthRedirect(
            currentPath: path,
            status: AuthStatus.unauthenticated,
          );
          expect(redirect, AppRoutes.welcome, reason: 'Failed for path: $path');
        }
      });
    });

    group('Authenticated status - Inactive accounts & missing profile', () {
      test('redirects to /login if profile is null', () {
        final redirect = calculateAuthRedirect(
          currentPath: AppRoutes.teacher,
          status: AuthStatus.authenticated,
        );
        expect(redirect, AppRoutes.login);
      });

      test('redirects to /login if account isActive is false', () {
        final redirect = calculateAuthRedirect(
          currentPath: AppRoutes.teacher,
          status: AuthStatus.authenticated,
          profile: inactiveProfile,
        );
        expect(redirect, AppRoutes.login);
      });
    });

    group('Authenticated status - Forced password change', () {
      test('allows staying on /change-password screen', () {
        final redirect = calculateAuthRedirect(
          currentPath: AppRoutes.changePassword,
          status: AuthStatus.authenticated,
          profile: mustChangePassProfile,
        );
        expect(redirect, isNull);
      });

      test(
        'forces redirect to /change-password when accessing any other route',
        () {
          for (final path in [
            AppRoutes.root,
            AppRoutes.login,
            AppRoutes.admin,
            AppRoutes.teacher,
          ]) {
            final redirect = calculateAuthRedirect(
              currentPath: path,
              status: AuthStatus.authenticated,
              profile: mustChangePassProfile,
            );
            expect(
              redirect,
              AppRoutes.changePassword,
              reason: 'Failed for path: $path',
            );
          }
        },
      );
    });

    group('Authenticated status - Admin role', () {
      test(
        'redirects to /admin from /welcome, /login, /change-password, or root',
        () {
          for (final path in [
            AppRoutes.root,
            AppRoutes.welcome,
            AppRoutes.login,
            AppRoutes.changePassword,
          ]) {
            final redirect = calculateAuthRedirect(
              currentPath: path,
              status: AuthStatus.authenticated,
              profile: testAdminProfile,
            );
            expect(redirect, AppRoutes.admin, reason: 'Failed for path: $path');
          }
        },
      );

      test('allows admin to access /admin and subroutes', () {
        expect(
          calculateAuthRedirect(
            currentPath: AppRoutes.admin,
            status: AuthStatus.authenticated,
            profile: testAdminProfile,
          ),
          isNull,
        );

        expect(
          calculateAuthRedirect(
            currentPath: '/admin/settings',
            status: AuthStatus.authenticated,
            profile: testAdminProfile,
          ),
          isNull,
        );

        expect(
          calculateAuthRedirect(
            currentPath: AppRoutes.teacherActivityReport,
            status: AuthStatus.authenticated,
            profile: testAdminProfile,
          ),
          isNull,
        );
      });
    });

    group('Authenticated status - Teacher role', () {
      test('redirects to /teacher from /welcome, /login, /change-password, or root', () {
        for (final path in [
          AppRoutes.root,
          AppRoutes.welcome,
          AppRoutes.login,
          AppRoutes.changePassword,
        ]) {
          final redirect = calculateAuthRedirect(
            currentPath: path,
            status: AuthStatus.authenticated,
            profile: testTeacherProfile,
          );
          expect(redirect, AppRoutes.teacher, reason: 'Failed for path: $path');
        }
      });

      test('allows teacher to access /teacher', () {
        expect(
          calculateAuthRedirect(
            currentPath: AppRoutes.teacher,
            status: AuthStatus.authenticated,
            profile: testTeacherProfile,
          ),
          isNull,
        );
      });

      test(
        'blocks teacher from accessing /admin and redirects to /teacher',
        () {
          for (final adminPath in [
            AppRoutes.admin,
            '/admin/teachers',
            '/admin/settings',
            AppRoutes.teacherActivityReport,
          ]) {
            final redirect = calculateAuthRedirect(
              currentPath: adminPath,
              status: AuthStatus.authenticated,
              profile: testTeacherProfile,
            );
            expect(
              redirect,
              AppRoutes.teacher,
              reason: 'Teacher was not blocked from $adminPath',
            );
          }
        },
      );
    });

    group('Debug Design route access in Release vs Debug', () {
      test('allows /debug/design when isDebugMode is true (default)', () {
        final redirect = calculateAuthRedirect(
          currentPath: AppRoutes.debugDesign,
          status: AuthStatus.unauthenticated,
        );
        expect(redirect, isNull);
      });

      test('blocks and redirects /debug/design to /welcome when unauthenticated and isDebugMode is false', () {
        final redirect = calculateAuthRedirect(
          currentPath: AppRoutes.debugDesign,
          status: AuthStatus.unauthenticated,
          isDebugMode: false,
        );
        expect(redirect, AppRoutes.welcome);
      });

      test('redirects /debug/design based on role when authenticated and isDebugMode is false', () {
        final teacherRedirect = calculateAuthRedirect(
          currentPath: AppRoutes.debugDesign,
          status: AuthStatus.authenticated,
          profile: testTeacherProfile,
          isDebugMode: false,
        );
        expect(teacherRedirect, AppRoutes.teacher);

        final adminRedirect = calculateAuthRedirect(
          currentPath: AppRoutes.debugDesign,
          status: AuthStatus.authenticated,
          profile: testAdminProfile,
          isDebugMode: false,
        );
        expect(adminRedirect, AppRoutes.admin);
      });
    });
  });
}
