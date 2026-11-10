import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:itqan/app/router/app_routes.dart';
import 'package:itqan/core/theme/app_theme.dart';
import 'package:itqan/features/auth/presentation/providers/auth_provider.dart';
import 'package:itqan/features/dashboard/domain/models/student_alert_model.dart';
import 'package:itqan/features/dashboard/presentation/providers/admin_dashboard_provider.dart';
import 'package:itqan/features/students/presentation/screens/promote_students_dialog.dart';
import 'package:itqan/l10n/app_localizations.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final authState = ref.watch(authNotifierProvider);
    final profile = authState.profile;
    final dashboardAsync = ref.watch(adminDashboardProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.adminDashboardTitle),
        actions: [
          IconButton(
            tooltip: l10n.refresh,
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              ref.read(adminDashboardProvider.notifier).refresh();
            },
          ),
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
        child: RefreshIndicator(
          onRefresh: () async {
            await ref.read(adminDashboardProvider.notifier).refresh();
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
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

                const SizedBox(height: 20),

                // Dashboard Live Metrics & Alerts
                dashboardAsync.when(
                  loading: () => const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator(),
                    ),
                  ),
                  error: (err, _) => Card(
                    color: Colors.red.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Text(
                            'فشل تحميل المؤشرات: $err',
                            style: TextStyle(color: Colors.red.shade800),
                          ),
                          const SizedBox(height: 8),
                          FilledButton.tonal(
                            onPressed: () => ref
                                .read(adminDashboardProvider.notifier)
                                .refresh(),
                            child: Text(l10n.retry),
                          ),
                        ],
                      ),
                    ),
                  ),
                  data: (dashState) {
                    final m = dashState.metrics;
                    final alerts = dashState.alerts;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Live KPI Cards
                        Text(
                          l10n.todaySummary,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryGreenDark,
                          ),
                        ),
                        const SizedBox(height: 12),

                        Row(
                          children: [
                            Expanded(
                              child: _buildMetricCard(
                                value: m.totalActiveStudents.toString(),
                                label: l10n.activeStudentsCount,
                                icon: Icons.groups_rounded,
                                color: AppTheme.primaryGreen,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildMetricCard(
                                value: '${m.attendanceRate}%',
                                label: l10n.todayAttendanceRate,
                                icon: Icons.how_to_reg_rounded,
                                color: Colors.teal.shade700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _buildMetricCard(
                                value: m.recitedToday.toString(),
                                label: l10n.todayRecitedCount,
                                icon: Icons.record_voice_over_rounded,
                                color: Colors.indigo.shade700,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildMetricCard(
                                value: m.weekAvgGrade.toString(),
                                label: l10n.weekAvgQuality,
                                icon: Icons.stars_rounded,
                                color: Colors.amber.shade900,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // Alerts Section
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              l10n.alertsSectionTitle,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryGreenDark,
                              ),
                            ),
                            if (alerts.isNotEmpty ||
                                m.classesWithoutAttendance.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.red.shade100,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '${alerts.length + m.classesWithoutAttendance.length}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                    color: Colors.red.shade900,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        // Classes without attendance alert banner
                        if (m.classesWithoutAttendance.isNotEmpty) ...[
                          Card(
                            elevation: 0,
                            color: Colors.amber.shade50,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(
                                color: Colors.amber.shade300,
                                width: 1.2,
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.warning_amber_rounded,
                                        color: Colors.amber.shade900,
                                        size: 22,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          l10n.classesWithoutAttendanceAlertTitle,
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                            color: Colors.amber.shade900,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.amber.shade200,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Text(
                                          '${m.classesWithoutAttendance.length}',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                            color: Colors.amber.shade900,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    l10n.classesWithoutAttendanceAlertSubtitle,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.amber.shade900.withValues(
                                        alpha: 0.85,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    children: m.classesWithoutAttendance.map((
                                      missingCls,
                                    ) {
                                      return ActionChip(
                                        avatar: const Icon(
                                          Icons.how_to_reg_rounded,
                                          size: 16,
                                          color: AppTheme.primaryGreenDark,
                                        ),
                                        label: Text(
                                          missingCls.className,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: AppTheme.primaryGreenDark,
                                          ),
                                        ),
                                        backgroundColor: Colors.white,
                                        side: BorderSide(
                                          color: Colors.amber.shade400,
                                        ),
                                        onPressed: () {
                                          context.push(
                                            '${AppRoutes.attendance}?classId=${missingCls.classId}',
                                          );
                                        },
                                      );
                                    }).toList(),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],

                        if (alerts.isEmpty &&
                            m.classesWithoutAttendance.isEmpty)
                          Card(
                            elevation: 0,
                            color: Colors.grey.shade50,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(color: Colors.grey.shade200),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.check_circle_outline_rounded,
                                    color: AppTheme.primaryGreen,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      l10n.noAlerts,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.grey.shade700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          ...alerts.map(
                            (alert) =>
                                _buildAlertCard(context, ref, alert, l10n),
                          ),

                        const SizedBox(height: 24),

                        // Active Classes Today Status
                        if (m.classes.isNotEmpty) ...[
                          Text(
                            l10n.classesStatusTitle,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryGreenDark,
                            ),
                          ),
                          const SizedBox(height: 10),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: m.classes.map((cls) {
                                return Container(
                                  width: 180,
                                  margin: const EdgeInsets.only(left: 10),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).cardColor,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: Colors.grey.shade200,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        cls.className,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 6),
                                      // Attendance status badge
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: cls.attendanceTaken
                                              ? AppTheme.primaryGreen
                                                    .withValues(alpha: 0.1)
                                              : Colors.amber.shade50,
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                          border: Border.all(
                                            color: cls.attendanceTaken
                                                ? AppTheme.primaryGreen
                                                      .withValues(alpha: 0.3)
                                                : Colors.amber.shade300,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              cls.attendanceTaken
                                                  ? Icons.check_circle_rounded
                                                  : Icons.schedule_rounded,
                                              size: 13,
                                              color: cls.attendanceTaken
                                                  ? AppTheme.primaryGreenDark
                                                  : Colors.amber.shade900,
                                            ),
                                            const SizedBox(width: 4),
                                            Flexible(
                                              child: Text(
                                                cls.attendanceTaken
                                                    ? l10n.attendanceTakenBadge(
                                                        cls.recordedToday,
                                                      )
                                                    : l10n.attendanceNotTakenBadge,
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.bold,
                                                  color: cls.attendanceTaken
                                                      ? AppTheme
                                                            .primaryGreenDark
                                                      : Colors.amber.shade900,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        l10n.presentVsTotal(
                                          cls.presentToday,
                                          cls.totalStudents,
                                        ),
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade700,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'سمّعوا: ${cls.recitedToday}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppTheme.primaryGreenDark,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                      ],
                    );
                  },
                ),

                // Management Hub Section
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
                  icon: Icons.assessment_rounded,
                  title: l10n.reportsTitle,
                  subtitle: 'تقارير يومية، أسبوعية وشهرية، مصفوفة الحضور وتصدير PDF/Excel',
                  color: Colors.deepPurple.shade700,
                  onTap: () => context.push(AppRoutes.reports),
                ),
                const SizedBox(height: 12),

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
      ),
    );
  }

  Widget _buildMetricCard({
    required String value,
    required String label,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 0.5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: color.withValues(alpha: 0.2)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: color.withValues(alpha: 0.12),
              foregroundColor: color,
              child: Icon(icon, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  Text(
                    label,
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlertCard(
    BuildContext context,
    WidgetRef ref,
    StudentAlertModel alert,
    AppLocalizations l10n,
  ) {
    Color cardColor;
    Color accentColor;
    IconData icon;

    switch (alert.severity) {
      case 'danger':
        cardColor = Colors.red.shade50;
        accentColor = Colors.red.shade800;
        icon = Icons.warning_amber_rounded;
        break;
      case 'warning':
        cardColor = Colors.amber.shade50;
        accentColor = Colors.amber.shade900;
        icon = Icons.access_time_rounded;
        break;
      case 'info':
      default:
        cardColor = Colors.blue.shade50;
        accentColor = Colors.blue.shade800;
        icon = Icons.arrow_upward_rounded;
        break;
    }

    return Card(
      elevation: 0,
      color: cardColor,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: accentColor.withValues(alpha: 0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: accentColor, size: 18),
                const SizedBox(width: 8),
                Text(
                  alert.title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: accentColor,
                  ),
                ),
                const Spacer(),
                Text(
                  alert.className,
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${alert.studentName}: ${alert.message}',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () {
                    context.push('/students/${alert.studentId}');
                  },
                  child: Text(
                    l10n.viewProfile,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
                if (alert.alertType == 'promotion_ready') ...[
                  const SizedBox(width: 8),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.primaryGreen,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: () async {
                      final changed = await showDialog<bool>(
                        context: context,
                        builder: (_) => PromoteStudentsDialog(
                          studentIds: [alert.studentId],
                          studentName: alert.studentName,
                          currentClassId: alert.classId,
                        ),
                      );
                      if (changed == true) {
                        ref.read(adminDashboardProvider.notifier).refresh();
                      }
                    },
                    child: Text(
                      l10n.promoteAction,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ],
            ),
          ],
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
