import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:itqan/app/router/app_routes.dart';
import 'package:itqan/core/design_system/tokens.dart';
import 'package:itqan/core/design_system/widgets/app_bottom_nav_bar.dart';
import 'package:itqan/core/design_system/widgets/app_card.dart';
import 'package:itqan/core/design_system/widgets/avatar.dart';
import 'package:itqan/core/design_system/widgets/section_header.dart';
import 'package:itqan/core/widgets/app_error_view.dart';
import 'package:itqan/features/auth/presentation/providers/auth_provider.dart';
import 'package:itqan/features/dashboard/domain/models/student_alert_model.dart';
import 'package:itqan/features/dashboard/presentation/providers/admin_dashboard_provider.dart';
import 'package:itqan/features/dashboard/presentation/widgets/pending_approvals_sheet.dart';
import 'package:itqan/features/students/presentation/providers/students_provider.dart';
import 'package:itqan/features/students/presentation/screens/promote_students_dialog.dart';
import 'package:itqan/l10n/app_localizations.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final authState = ref.watch(authNotifierProvider);
    final profile = authState.profile;
    final dashboardAsync = ref.watch(adminDashboardProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.adminDashboardTitle),
        actions: [
          IconButton(
            tooltip: l10n.schoolSettingsTitle,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(AppRoutes.adminSettings),
          ),
          IconButton(
            tooltip: l10n.profileTitle,
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => context.push(AppRoutes.profile),
          ),
          IconButton(
            tooltip: l10n.refresh,
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              ref.read(adminDashboardProvider.notifier).refresh();
              ref.invalidate(pendingStudentsProvider);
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
            await Future.wait([
              ref.read(adminDashboardProvider.notifier).refresh(),
              ref.refresh(pendingStudentsProvider.future),
            ]);
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // User Profile Banner
                AppCard(
                  onTap: () => context.push(AppRoutes.profile),
                  child: Row(
                    children: [
                      Avatar(
                        name: profile?.fullName ?? l10n.roleAdmin,
                        imageUrl: profile?.avatarUrl,
                        radius: 28,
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
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: colorScheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: colorScheme.primary,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                l10n.roleAdmin,
                                style: TextStyle(
                                  color: colorScheme.onPrimary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 16,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Pending Student Registrations Alert Card
                Builder(
                  builder: (context) {
                    final pendingAsync = ref.watch(pendingStudentsProvider);
                    final pendingList = pendingAsync.asData?.value ?? [];
                    if (pendingList.isEmpty) return const SizedBox.shrink();

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _buildPendingApprovalsCard(
                        context,
                        l10n,
                        pendingList.length,
                        isDark,
                        colorScheme,
                      ),
                    );
                  },
                ),

                // Dashboard Metrics & Alerts
                dashboardAsync.when(
                  loading: () => const Center(
                    child: Padding(
                      padding: EdgeInsets.all(40),
                      child: CircularProgressIndicator(),
                    ),
                  ),
                  error: (err, _) => AppErrorView(
                    error: err,
                    onRetry: () =>
                        ref.read(adminDashboardProvider.notifier).refresh(),
                  ),
                  data: (dashboardState) {
                    final m = dashboardState.metrics;
                    final alerts = dashboardState.alerts;
                    final totalAlerts =
                        alerts.length + m.classesWithoutAttendance.length;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Metrics Section
                        SectionHeader(
                          title: l10n.todaySummary,
                          padding: const EdgeInsets.only(bottom: 12),
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: _buildMetricCard(
                                context: context,
                                value: m.totalActiveStudents.toString(),
                                label: l10n.activeStudentsCount,
                                icon: Icons.groups_rounded,
                                color: isDark
                                    ? const Color(0xFF81C784)
                                    : AppColors.present,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildMetricCard(
                                context: context,
                                value: '${m.attendanceRate}%',
                                label: l10n.todayAttendanceRate,
                                icon: Icons.how_to_reg_rounded,
                                color: isDark
                                    ? const Color(0xFF4DD0E1)
                                    : const Color(0xFF00838F),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _buildMetricCard(
                                context: context,
                                value: m.recitedToday.toString(),
                                label: l10n.todayRecitedCount,
                                icon: Icons.record_voice_over_rounded,
                                color: isDark
                                    ? const Color(0xFF90CAF9)
                                    : const Color(0xFF1565C0),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildMetricCard(
                                context: context,
                                value: m.weekAvgGrade.toString(),
                                label: l10n.weekAvgQuality,
                                icon: Icons.stars_rounded,
                                color: isDark
                                    ? const Color(0xFFFFD54F)
                                    : AppColors.gold,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // Alerts Section
                        SectionHeader(
                          title: l10n.alertsSectionTitle,
                          trailing: totalAlerts > 0
                              ? Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? AppColors.absentDarkContainer
                                        : AppColors.absentLight,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    '$totalAlerts',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                      color: isDark
                                          ? const Color(0xFFFF8A80)
                                          : AppColors.absent,
                                    ),
                                  ),
                                )
                              : null,
                          padding: const EdgeInsets.only(bottom: 12),
                        ),

                        // Classes without attendance alert banner
                        if (m.classesWithoutAttendance.isNotEmpty) ...[
                          _buildMissingAttendanceBanner(
                            context: context,
                            classes: m.classesWithoutAttendance,
                            l10n: l10n,
                            isDark: isDark,
                            colorScheme: colorScheme,
                          ),
                          const SizedBox(height: 12),
                        ],

                        if (alerts.isEmpty &&
                            m.classesWithoutAttendance.isEmpty)
                          AppCard(
                            child: Row(
                              children: [
                                Icon(
                                  Icons.check_circle_outline_rounded,
                                  color: isDark
                                      ? const Color(0xFF81C784)
                                      : AppColors.present,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    l10n.noAlerts,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          ...alerts.map(
                            (alert) => _buildAlertCard(
                              context,
                              ref,
                              alert,
                              l10n,
                              isDark,
                              colorScheme,
                            ),
                          ),

                        const SizedBox(height: 24),

                        // Active Classes Today Status
                        if (m.classes.isNotEmpty) ...[
                          SectionHeader(
                            title: l10n.classesStatusTitle,
                            padding: const EdgeInsets.only(bottom: 12),
                          ),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: m.classes.map((cls) {
                                return Container(
                                  width: 180,
                                  margin: const EdgeInsets.only(left: 10),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? colorScheme.surfaceContainerHigh
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: colorScheme.outlineVariant,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        cls.className,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                          color: colorScheme.onSurface,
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
                                              ? (isDark
                                                    ? AppColors
                                                          .presentDarkContainer
                                                    : AppColors.presentLight)
                                              : (isDark
                                                    ? AppColors
                                                          .lateDarkContainer
                                                    : AppColors.lateLight),
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                          border: Border.all(
                                            color: cls.attendanceTaken
                                                ? (isDark
                                                      ? AppColors.present
                                                            .withValues(
                                                              alpha: 0.4,
                                                            )
                                                      : AppColors.presentLight)
                                                : (isDark
                                                      ? AppColors.late
                                                            .withValues(
                                                              alpha: 0.4,
                                                            )
                                                      : const Color(
                                                          0xFFFDE68A,
                                                        )),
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
                                                  ? (isDark
                                                        ? const Color(
                                                            0xFF81C784,
                                                          )
                                                        : AppColors.present)
                                                  : (isDark
                                                        ? const Color(
                                                            0xFFFFB74D,
                                                          )
                                                        : AppColors.late),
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
                                                      ? (isDark
                                                            ? const Color(
                                                                0xFF81C784,
                                                              )
                                                            : AppColors.present)
                                                      : (isDark
                                                            ? const Color(
                                                                0xFFFFB74D,
                                                              )
                                                            : AppColors.late),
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
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'سمّعوا: ${cls.recitedToday}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: isDark
                                              ? const Color(0xFF81C784)
                                              : colorScheme.primary,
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
                SectionHeader(
                  title: l10n.schoolManagementTitle,
                  padding: const EdgeInsets.only(bottom: 12),
                ),

                // Management Hub Cards
                _AdminNavCard(
                  icon: Icons.assessment_rounded,
                  title: l10n.reportsTitle,
                  subtitle: l10n.schoolManagementSubtitleReports,
                  color: isDark
                      ? const Color(0xFFB39DDB)
                      : Colors.deepPurple.shade700,
                  onTap: () => context.push(AppRoutes.reports),
                ),
                const SizedBox(height: 12),

                _AdminNavCard(
                  icon: Icons.school_rounded,
                  title: l10n.classesManagement,
                  subtitle: l10n.schoolManagementSubtitleClasses,
                  color: isDark ? const Color(0xFF81C784) : AppColors.primary,
                  onTap: () => context.push(AppRoutes.adminClasses),
                ),
                const SizedBox(height: 12),

                _AdminNavCard(
                  icon: Icons.person_pin_rounded,
                  title: l10n.teachersManagement,
                  subtitle: l10n.schoolManagementSubtitleTeachers,
                  color: isDark
                      ? const Color(0xFF4DB6AC)
                      : Colors.teal.shade700,
                  onTap: () => context.push(AppRoutes.adminTeachers),
                ),
                const SizedBox(height: 12),

                _AdminNavCard(
                  icon: Icons.groups_rounded,
                  title: l10n.studentsManagement,
                  subtitle: 'قائمة الطلبة، البحث، الفلترة، ونقل الحلقات',
                  color: isDark
                      ? const Color(0xFF90CAF9)
                      : Colors.indigo.shade700,
                  onTap: () => context.push(AppRoutes.adminStudents),
                ),
                const SizedBox(height: 12),

                _AdminNavCard(
                  icon: Icons.upload_file_rounded,
                  title: l10n.importStudents,
                  subtitle:
                      'استيراد جماعي عبر جداول Excel أو ملفات CSV مع المعاينة',
                  color: isDark
                      ? const Color(0xFFFFB74D)
                      : Colors.amber.shade900,
                  onTap: () => context.push(AppRoutes.adminStudentImport),
                ),
                const SizedBox(height: 12),

                _AdminNavCard(
                  icon: Icons.how_to_reg_rounded,
                  title: l10n.attendanceTitle,
                  subtitle: 'تسجيل وتعديل حضور وغياب طلبة أي طبقة',
                  color: isDark
                      ? const Color(0xFFB0BEC5)
                      : Colors.blueGrey.shade800,
                  onTap: () => context.push(AppRoutes.attendance),
                ),
                const SizedBox(height: 12),

                _AdminNavCard(
                  icon: Icons.settings_rounded,
                  title: l10n.schoolSettingsTitle,
                  subtitle:
                      'إعدادات المدرسة، أيام العطل، سلّم التقييم، وسجل التدقيق',
                  color: isDark
                      ? const Color(0xFFCE93D8)
                      : Colors.purple.shade700,
                  onTap: () => context.push(AppRoutes.adminSettings),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNavBar(currentRoute: AppRoutes.admin),
    );
  }

  Widget _buildMetricCard({
    required BuildContext context,
    required String value,
    required String label,
    required IconData icon,
    required Color color,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: color.withValues(alpha: 0.15),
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
                  style: TextStyle(
                    fontSize: 11,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMissingAttendanceBanner({
    required BuildContext context,
    required List<dynamic> classes,
    required AppLocalizations l10n,
    required bool isDark,
    required ColorScheme colorScheme,
  }) {
    final bgColor = isDark
        ? AppColors.lateDarkContainer
        : const Color(0xFFFFFBEB);
    final borderColor = isDark
        ? AppColors.late.withValues(alpha: 0.4)
        : const Color(0xFFFDE68A);
    final textColor = isDark
        ? const Color(0xFFFDE68A)
        : const Color(0xFF92400E);
    final subtitleColor = isDark
        ? const Color(0xFFFCD34D)
        : const Color(0xFFB45309);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: textColor, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.classesWithoutAttendanceAlertTitle,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: textColor,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF5D390E)
                      : const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${classes.length}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: textColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            l10n.classesWithoutAttendanceAlertSubtitle,
            style: TextStyle(fontSize: 12, color: subtitleColor),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: classes.map((missingCls) {
              return ActionChip(
                avatar: Icon(
                  Icons.how_to_reg_rounded,
                  size: 16,
                  color: textColor,
                ),
                label: Text(
                  missingCls.className,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                ),
                backgroundColor: isDark
                    ? colorScheme.surfaceContainerHigh
                    : Colors.white,
                side: BorderSide(color: borderColor),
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
    );
  }

  Widget _buildAlertCard(
    BuildContext context,
    WidgetRef ref,
    StudentAlertModel alert,
    AppLocalizations l10n,
    bool isDark,
    ColorScheme colorScheme,
  ) {
    Color cardColor;
    Color accentColor;
    IconData icon;

    switch (alert.severity) {
      case 'danger':
        cardColor = isDark
            ? AppColors.absentDarkContainer
            : AppColors.absentLight;
        accentColor = isDark ? const Color(0xFFFF8A80) : AppColors.danger;
        icon = Icons.warning_amber_rounded;
        break;
      case 'warning':
        cardColor = isDark ? AppColors.lateDarkContainer : AppColors.lateLight;
        accentColor = isDark ? const Color(0xFFFFD54F) : AppColors.warning;
        icon = Icons.access_time_rounded;
        break;
      case 'info':
      default:
        cardColor = isDark
            ? AppColors.excusedDarkContainer
            : AppColors.excusedLight;
        accentColor = isDark ? const Color(0xFF90CAF9) : AppColors.info;
        icon = Icons.arrow_upward_rounded;
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accentColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: accentColor, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  alert.title,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: accentColor,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                alert.className,
                style: TextStyle(
                  fontSize: 11,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${alert.studentName}: ${alert.message}',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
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
                  minimumSize: const Size(
                    AppTouchTargets.minTarget,
                    AppTouchTargets.minTarget,
                  ),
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
                    backgroundColor: colorScheme.primary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    minimumSize: const Size(
                      AppTouchTargets.minTarget,
                      AppTouchTargets.minTarget,
                    ),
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
                    if (!context.mounted) return;
                    if (changed == true) {
                      await ref.read(adminDashboardProvider.notifier).refresh();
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
    );
  }

  Widget _buildPendingApprovalsCard(
    BuildContext context,
    AppLocalizations l10n,
    int count,
    bool isDark,
    ColorScheme colorScheme,
  ) {
    final bgColor = isDark
        ? AppColors.lateDarkContainer
        : const Color(0xFFFFF7ED);
    final borderColor = isDark
        ? const Color(0xFFD97706).withValues(alpha: 0.4)
        : const Color(0xFFFED7AA);
    final textColor = isDark
        ? const Color(0xFFFDE68A)
        : const Color(0xFF9A3412);
    final subtitleColor = isDark
        ? const Color(0xFFFCD34D)
        : const Color(0xFFC2410C);

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1.2),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => PendingApprovalsSheet.show(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF5D390E)
                      : const Color(0xFFFFEDD5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Badge(
                  label: Text(
                    count.toString(),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  child: Icon(
                    Icons.person_add_alt_1_rounded,
                    color: textColor,
                    size: 26,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.pendingRegistrationsAlertTitle(count),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.pendingRegistrationsAlertSubtitle,
                      style: TextStyle(fontSize: 12, color: subtitleColor),
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () => PendingApprovalsSheet.show(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDark
                      ? const Color(0xFFD97706)
                      : const Color(0xFFEA580C),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  minimumSize: const Size(64, AppTouchTargets.minTarget),
                ),
                child: Text(
                  l10n.reviewRequestsButton,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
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
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: color.withValues(alpha: 0.15),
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
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            Icons.chevron_left_rounded,
            color: colorScheme.onSurfaceVariant,
            size: 24,
          ),
        ],
      ),
    );
  }
}
