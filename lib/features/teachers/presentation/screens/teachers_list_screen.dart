import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/app/router/app_routes.dart';
import 'package:itqan/core/design_system/tokens.dart';
import 'package:itqan/core/design_system/widgets/app_bottom_nav_bar.dart';
import 'package:itqan/core/design_system/widgets/app_card.dart';
import 'package:itqan/core/design_system/widgets/app_search_field.dart';
import 'package:itqan/core/design_system/widgets/avatar.dart';
import 'package:itqan/core/design_system/widgets/empty_state.dart';
import 'package:itqan/core/design_system/widgets/error_state.dart';
import 'package:itqan/core/design_system/widgets/filter_chips_bar.dart';
import 'package:itqan/features/teachers/domain/models/teacher_model.dart';
import 'package:itqan/features/teachers/presentation/providers/teachers_provider.dart';
import 'package:itqan/features/teachers/presentation/screens/assign_classes_dialog.dart';
import 'package:itqan/features/teachers/presentation/screens/teacher_detail_dialog.dart';
import 'package:itqan/features/teachers/presentation/screens/teacher_form_dialog.dart';
import 'package:itqan/l10n/app_localizations.dart';

class TeachersListScreen extends ConsumerWidget {
  const TeachersListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final teachersAsync = ref.watch(teachersNotifierProvider);
    final activeFilter = ref.watch(teacherActiveFilterProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.teachersManagement)),
      body: Column(
        children: [
          // Search & Filter header
          Container(
            color: colorScheme.surfaceContainer,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              children: [
                // Search bar
                AppSearchField(
                  hintText: l10n.searchTeacherHint,
                  onChanged: (val) {
                    ref.read(teacherSearchQueryProvider.notifier).state = val;
                  },
                ),
                const SizedBox(height: 10),
                // Status Filter Chips Bar
                FilterChipsBar(
                  padding: EdgeInsets.zero,
                  items: [
                    FilterChipItem(id: 'active', label: l10n.activeTeachers),
                    FilterChipItem(id: 'all', label: l10n.allTeachers),
                    FilterChipItem(
                      id: 'disabled',
                      label: l10n.disabledTeachers,
                    ),
                  ],
                  selectedId: activeFilter == true
                      ? 'active'
                      : activeFilter == null
                      ? 'all'
                      : 'disabled',
                  onSelected: (id) {
                    if (id == 'active') {
                      ref.read(teacherActiveFilterProvider.notifier).state =
                          true;
                    } else if (id == 'all') {
                      ref.read(teacherActiveFilterProvider.notifier).state =
                          null;
                    } else {
                      ref.read(teacherActiveFilterProvider.notifier).state =
                          false;
                    }
                  },
                ),
              ],
            ),
          ),
          Divider(height: 1, color: colorScheme.outlineVariant),

          // Content body
          Expanded(
            child: teachersAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => ErrorState(
                message: err.toString().replaceAll('Exception: ', ''),
                onRetry: () =>
                    ref.read(teachersNotifierProvider.notifier).refresh(),
              ),
              data: (teachers) {
                if (teachers.isEmpty) {
                  return EmptyState(
                    icon: Icons.person_off_outlined,
                    title: l10n.emptyTeachersTitle,
                    subtitle: l10n.emptyTeachersSubtitle,
                    actionLabel: l10n.addTeacher,
                    onAction: () => TeacherFormDialog.show(context),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () =>
                      ref.read(teachersNotifierProvider.notifier).refresh(),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: teachers.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = teachers[index];
                      return _TeacherCard(
                        teacher: item,
                        isDark: isDark,
                        colorScheme: colorScheme,
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => TeacherFormDialog.show(context),
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: Text(
          l10n.addTeacher,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      bottomNavigationBar: const AppBottomNavBar(
        currentRoute: AppRoutes.adminTeachers,
      ),
    );
  }
}

class _TeacherCard extends ConsumerWidget {
  final TeacherModel teacher;
  final bool isDark;
  final ColorScheme colorScheme;

  const _TeacherCard({
    required this.teacher,
    required this.isDark,
    required this.colorScheme,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    return AppCard(
      padding: const EdgeInsets.all(16),
      onTap: () => TeacherDetailDialog.show(context, teacher),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Avatar, Name, Username, Status, Menu
          Row(
            children: [
              Avatar(
                name: teacher.fullName,
                imageUrl: teacher.avatarUrl,
                radius: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      teacher.fullName,
                      style: AppTypography.titleMedium.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '@${teacher.username}',
                      style: AppTypography.bodySmall.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (!teacher.isActive) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.absentDarkContainer
                        : AppColors.absentLight,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFFEF5350).withValues(alpha: 0.4)
                          : const Color(0xFFFFCDD2),
                    ),
                  ),
                  child: Text(
                    l10n.disabledTeachers,
                    style: TextStyle(
                      color: isDark
                          ? const Color(0xFFFF8A80)
                          : AppColors.absent,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              PopupMenuButton<String>(
                icon: Icon(
                  Icons.more_vert_rounded,
                  color: colorScheme.onSurfaceVariant,
                ),
                tooltip: 'خيارات المعلم',
                itemBuilder: (ctx) => [
                  PopupMenuItem(
                    value: 'view_details',
                    child: Row(
                      children: [
                        const Icon(Icons.contact_phone_outlined, size: 20),
                        const SizedBox(width: 8),
                        Text(l10n.viewTeacherContact),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        const Icon(Icons.edit_outlined, size: 20),
                        const SizedBox(width: 8),
                        Text(l10n.editTeacher),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'assign_classes',
                    child: Row(
                      children: [
                        const Icon(Icons.class_outlined, size: 20),
                        const SizedBox(width: 8),
                        Text(l10n.assignClasses),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'reset_password',
                    child: Row(
                      children: [
                        const Icon(Icons.lock_reset_rounded, size: 20),
                        const SizedBox(width: 8),
                        Text(l10n.resetPassword),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'toggle_active',
                    child: Row(
                      children: [
                        Icon(
                          teacher.isActive
                              ? Icons.block_rounded
                              : Icons.check_circle_outline_rounded,
                          size: 20,
                          color: teacher.isActive
                              ? AppColors.danger
                              : colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          teacher.isActive
                              ? l10n.disableAccount
                              : l10n.enableAccount,
                          style: TextStyle(
                            color: teacher.isActive
                                ? AppColors.danger
                                : colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                onSelected: (val) async {
                  if (val == 'view_details') {
                    TeacherDetailDialog.show(context, teacher);
                  } else if (val == 'edit') {
                    TeacherFormDialog.show(context, teacher: teacher);
                  } else if (val == 'assign_classes') {
                    AssignClassesDialog.show(context, teacher);
                  } else if (val == 'reset_password') {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: Text(l10n.resetPassword),
                        content: Text(
                          'هل تريد إنشاء كلمة سر مؤقتة جديدة للمعلم "${teacher.fullName}"؟ سيُلزم بتغييرها عند أول دخول.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            style: TextButton.styleFrom(
                              minimumSize: const Size(
                                80,
                                AppTouchTargets.minTarget,
                              ),
                            ),
                            child: Text(l10n.cancel),
                          ),
                          ElevatedButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: colorScheme.primary,
                              foregroundColor: colorScheme.onPrimary,
                              minimumSize: const Size(
                                80,
                                AppTouchTargets.minTarget,
                              ),
                            ),
                            child: Text(l10n.confirm),
                          ),
                        ],
                      ),
                    );

                    if (confirmed == true && context.mounted) {
                      try {
                        final tempPass = await ref
                            .read(teachersNotifierProvider.notifier)
                            .resetTeacherPassword(id: teacher.id);
                        if (context.mounted) {
                          showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              title: Text(l10n.passwordResetSuccess),
                              content: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'كلمة السر المؤقتة الجديدة للمعلم:',
                                  ),
                                  const SizedBox(height: 12),
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color:
                                          colorScheme.surfaceContainerHighest,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: SelectableText(
                                      tempPass,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: colorScheme.error,
                                        fontSize: 16,
                                        letterSpacing: 1.2,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              actions: [
                                OutlinedButton.icon(
                                  onPressed: () {
                                    Clipboard.setData(
                                      ClipboardData(text: tempPass),
                                    );
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(l10n.credentialsCopied),
                                        backgroundColor: colorScheme.primary,
                                      ),
                                    );
                                  },
                                  icon: const Icon(
                                    Icons.copy_rounded,
                                    size: 18,
                                  ),
                                  label: Text(l10n.copyCredentials),
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size(
                                      120,
                                      AppTouchTargets.minTarget,
                                    ),
                                  ),
                                ),
                                ElevatedButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: colorScheme.primary,
                                    foregroundColor: colorScheme.onPrimary,
                                    minimumSize: const Size(
                                      80,
                                      AppTouchTargets.minTarget,
                                    ),
                                  ),
                                  child: Text(l10n.close),
                                ),
                              ],
                            ),
                          );
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                e.toString().replaceAll('Exception: ', ''),
                              ),
                              backgroundColor: AppColors.danger,
                            ),
                          );
                        }
                      }
                    }
                  } else if (val == 'toggle_active') {
                    final newStatus = !teacher.isActive;
                    try {
                      await ref
                          .read(teachersNotifierProvider.notifier)
                          .toggleTeacherActive(
                            id: teacher.id,
                            isActive: newStatus,
                          );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(l10n.statusUpdatedSuccess),
                            backgroundColor: colorScheme.primary,
                          ),
                        );
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              e.toString().replaceAll('Exception: ', ''),
                            ),
                            backgroundColor: AppColors.danger,
                          ),
                        );
                      }
                    }
                  }
                },
              ),
            ],
          ),

          if (teacher.phone != null && teacher.phone!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.phone_outlined,
                  size: 16,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Text(
                  teacher.phone!,
                  style: AppTypography.bodySmall.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: 12),
          Divider(height: 1, color: colorScheme.outlineVariant),
          const SizedBox(height: 12),

          // Assigned classes section
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                Icons.school_outlined,
                size: 18,
                color: colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: teacher.assignedClasses.isEmpty
                    ? Text(
                        l10n.noClassesAssigned,
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark
                              ? const Color(0xFFFFB74D)
                              : Colors.orange.shade800,
                          fontWeight: FontWeight.w500,
                        ),
                      )
                    : Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: teacher.assignedClasses.map((c) {
                          return Chip(
                            label: Text(
                              c.className,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: colorScheme.primary,
                              ),
                            ),
                            backgroundColor: colorScheme.primary.withValues(
                              alpha: isDark ? 0.2 : 0.1,
                            ),
                            side: BorderSide(
                              color: colorScheme.primary.withValues(alpha: 0.2),
                            ),
                            padding: EdgeInsets.zero,
                            visualDensity: VisualDensity.compact,
                          );
                        }).toList(),
                      ),
              ),
              TextButton.icon(
                onPressed: () => AssignClassesDialog.show(context, teacher),
                icon: const Icon(Icons.add_link_rounded, size: 16),
                label: Text(
                  l10n.assignClasses,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
                ),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  minimumSize: const Size(64, AppTouchTargets.minTarget),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
