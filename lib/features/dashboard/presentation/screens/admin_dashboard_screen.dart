import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:itqan/app/router/app_routes.dart';
import 'package:itqan/core/theme/app_theme.dart';
import 'package:itqan/features/auth/presentation/providers/auth_provider.dart';
import 'package:itqan/l10n/app_localizations.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final authState = ref.watch(authNotifierProvider);
    final profile = authState.profile;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.adminDashboardTitle),
        actions: [
          IconButton(
            tooltip: l10n.logout,
            icon: const Icon(Icons.logout_rounded),
            onPressed: () {
              ref.read(authNotifierProvider.notifier).signOut();
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // User Profile Banner
              Card(
                color: AppTheme.primaryGreen.withValues(alpha: 0.08),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 28,
                        backgroundColor: AppTheme.primaryGreen,
                        child: Icon(
                          Icons.admin_panel_settings_rounded,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.welcomeUser(
                                profile?.fullName ?? l10n.roleAdmin,
                              ),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryGreenDark,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryGreen,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                l10n.roleAdmin,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Section Title
              const Text(
                'الإدارة المدرسية',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryGreenDark,
                ),
              ),
              const SizedBox(height: 12),

              // Management Hub Cards
              _AdminNavCard(
                icon: Icons.school_rounded,
                title: l10n.classesManagement,
                subtitle: 'إدارة الحلقات والطبقات، الترتيب ونطاقات الحفظ',
                color: AppTheme.primaryGreen,
                onTap: () => context.push(AppRoutes.adminClasses),
              ),
              const SizedBox(height: 12),

              _AdminNavCard(
                icon: Icons.person_pin_rounded,
                title: l10n.teachersManagement,
                subtitle: 'إدارة حسابات المعلمين، كلمات السر، وتعيين الطبقات',
                color: Colors.teal.shade700,
                onTap: () => context.push(AppRoutes.adminTeachers),
              ),
              const SizedBox(height: 12),

              _AdminNavCard(
                icon: Icons.groups_rounded,
                title: l10n.studentsManagement,
                subtitle: 'قائمة الطلبة، البحث، الفلترة، ونقل الحلقات',
                color: Colors.indigo.shade700,
                onTap: () => context.push(AppRoutes.adminStudents),
              ),
              const SizedBox(height: 12),

              _AdminNavCard(
                icon: Icons.upload_file_rounded,
                title: l10n.importStudents,
                subtitle:
                    'استيراد جماعي عبر جداول Excel أو ملفات CSV مع المعاينة',
                color: Colors.amber.shade900,
                onTap: () => context.push(AppRoutes.adminStudentImport),
              ),
              const SizedBox(height: 12),

              _AdminNavCard(
                icon: Icons.how_to_reg_rounded,
                title: l10n.attendanceTitle,
                subtitle: 'تسجيل وتعديل حضور وغياب طلبة أي طبقة',
                color: Colors.blueGrey.shade800,
                onTap: () => context.push(AppRoutes.attendance),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdminNavCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _AdminNavCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: color.withValues(alpha: 0.12),
                foregroundColor: color,
                child: Icon(icon, size: 26),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_left_rounded,
                color: Colors.grey.shade400,
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
