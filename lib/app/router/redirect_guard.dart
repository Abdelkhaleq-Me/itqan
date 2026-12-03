import 'package:flutter/foundation.dart';
import 'package:itqan/app/router/app_routes.dart';
import 'package:itqan/features/auth/domain/models/auth_state.dart';
import 'package:itqan/features/auth/domain/models/user_profile.dart';
import 'package:itqan/features/auth/domain/models/user_role.dart';

/// Pure function to calculate navigation redirect paths based on auth state and role.
///
/// Returns:
/// - A [String] path to redirect the user to.
/// - `null` if the user is allowed to proceed to [currentPath].
String? calculateAuthRedirect({
  required String currentPath,
  required AuthStatus status,
  UserProfile? profile,
  bool isDebugMode = kDebugMode,
}) {
  // Allow debug design gallery access in debug mode only
  if (isDebugMode && currentPath == AppRoutes.debugDesign) {
    return null;
  }

  // 1. Initial boot / loading state: do not redirect prematurely
  if (status == AuthStatus.initial) {
    return null;
  }

  // 2. Unauthenticated: allow welcome and login screens
  if (status == AuthStatus.unauthenticated) {
    if (currentPath == AppRoutes.welcome || currentPath == AppRoutes.login) {
      return null;
    }
    return AppRoutes.welcome;
  }

  // 3. Authenticated: validate account activity and password requirements
  if (status == AuthStatus.authenticated) {
    // If profile is missing or marked inactive: redirect to login
    if (profile == null || !profile.isActive) {
      return AppRoutes.login;
    }

    // If forced password change is required
    if (profile.mustChangePassword) {
      if (currentPath == AppRoutes.changePassword) {
        return null;
      }
      return AppRoutes.changePassword;
    }

    // If password change is NOT required:
    // When accessing welcome, login, change password, or root, redirect to role home
    if (currentPath == AppRoutes.welcome ||
        currentPath == AppRoutes.login ||
        currentPath == AppRoutes.changePassword ||
        currentPath == AppRoutes.root) {
      return profile.role == UserRole.admin
          ? AppRoutes.admin
          : AppRoutes.teacher;
    }

    // Role-based restrictions:
    // Teachers are strictly prohibited from admin screens and teacher activity report
    if (profile.role == UserRole.teacher &&
        (currentPath.startsWith(AppRoutes.admin) ||
            currentPath == AppRoutes.teacherActivityReport)) {
      return AppRoutes.teacher;
    }

    // Disallow debug routes in production and redirect to role home
    if (!isDebugMode && currentPath == AppRoutes.debugDesign) {
      return profile.role == UserRole.admin
          ? AppRoutes.admin
          : AppRoutes.teacher;
    }

    // Default: allow navigation to requested route
    return null;
  }

  return null;
}
