import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:itqan/app/router/app_routes.dart';
import 'package:itqan/features/auth/domain/models/user_role.dart';
import 'package:itqan/features/auth/presentation/providers/auth_provider.dart';
import 'package:itqan/l10n/app_localizations.dart';

class _NavItem {
  final String route;
  final IconData icon;
  final IconData selectedIcon;
  final String Function(AppLocalizations) label;

  const _NavItem({
    required this.route,
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });
}

/// Unified Bottom Navigation Bar adhering to «إِتْقَان» design system.
/// Dynamically adapts destinations according to the authenticated user's role (Teacher vs Admin).
class AppBottomNavBar extends ConsumerWidget {
  final String currentRoute;

  const AppBottomNavBar({super.key, required this.currentRoute});

  static final List<_NavItem> _teacherItems = [
    _NavItem(
      route: AppRoutes.teacher,
      icon: Icons.calendar_today_outlined,
      selectedIcon: Icons.calendar_today_rounded,
      label: (l10n) => l10n.navTeacherToday,
    ),
    _NavItem(
      route: AppRoutes.attendance,
      icon: Icons.how_to_reg_outlined,
      selectedIcon: Icons.how_to_reg_rounded,
      label: (l10n) => l10n.navTeacherAttendance,
    ),
    _NavItem(
      route: AppRoutes.reports,
      icon: Icons.analytics_outlined,
      selectedIcon: Icons.analytics_rounded,
      label: (l10n) => l10n.navReports,
    ),
    _NavItem(
      route: AppRoutes.profile,
      icon: Icons.person_outline_rounded,
      selectedIcon: Icons.person_rounded,
      label: (l10n) => l10n.profileTitle,
    ),
  ];

  static final List<_NavItem> _adminItems = [
    _NavItem(
      route: AppRoutes.admin,
      icon: Icons.dashboard_outlined,
      selectedIcon: Icons.dashboard_rounded,
      label: (l10n) => l10n.navAdminHome,
    ),
    _NavItem(
      route: AppRoutes.adminClasses,
      icon: Icons.school_outlined,
      selectedIcon: Icons.school_rounded,
      label: (l10n) => l10n.navAdminClasses,
    ),
    _NavItem(
      route: AppRoutes.adminTeachers,
      icon: Icons.co_present_outlined,
      selectedIcon: Icons.co_present_rounded,
      label: (l10n) => l10n.adminMoreTeachers,
    ),
    _NavItem(
      route: AppRoutes.adminStudents,
      icon: Icons.people_outline_rounded,
      selectedIcon: Icons.people_rounded,
      label: (l10n) => l10n.navAdminStudents,
    ),
    _NavItem(
      route: AppRoutes.profile,
      icon: Icons.person_outline_rounded,
      selectedIcon: Icons.person_rounded,
      label: (l10n) => l10n.profileTitle,
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) return const SizedBox.shrink();

    final authState = ref.watch(authNotifierProvider);
    final role = authState.profile?.role ?? UserRole.teacher;

    final items = role == UserRole.admin ? _adminItems : _teacherItems;

    // Calculate selected index
    int selectedIndex = items.indexWhere((item) => item.route == currentRoute);
    if (selectedIndex < 0) {
      // Check prefix matching (e.g., /admin/classes/edit -> /admin/classes)
      selectedIndex = items.indexWhere(
        (item) =>
            currentRoute.startsWith(item.route) &&
            item.route != AppRoutes.admin,
      );
      if (selectedIndex < 0) {
        selectedIndex = 0;
      }
    }

    return NavigationBar(
      selectedIndex: selectedIndex,
      onDestinationSelected: (index) {
        if (index >= 0 && index < items.length) {
          final target = items[index].route;
          if (target != currentRoute) {
            context.go(target);
          }
        }
      },
      destinations: items.map((item) {
        return NavigationDestination(
          icon: Icon(item.icon),
          selectedIcon: Icon(item.selectedIcon),
          label: item.label(l10n),
        );
      }).toList(),
    );
  }
}
