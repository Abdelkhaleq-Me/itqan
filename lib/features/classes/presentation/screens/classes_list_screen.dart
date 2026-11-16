import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/app/router/app_routes.dart';
import 'package:itqan/core/design_system/tokens.dart';
import 'package:itqan/core/design_system/widgets/app_bottom_nav_bar.dart';
import 'package:itqan/core/design_system/widgets/app_card.dart';
import 'package:itqan/core/design_system/widgets/app_search_field.dart';
import 'package:itqan/core/design_system/widgets/filter_chips_bar.dart';
import 'package:itqan/core/errors/network_exceptions.dart';
import 'package:itqan/core/widgets/empty_state_widget.dart';
import 'package:itqan/features/classes/domain/models/class_model.dart';
import 'package:itqan/features/classes/presentation/providers/classes_provider.dart';
import 'package:itqan/features/classes/presentation/screens/class_form_dialog.dart';
import 'package:itqan/features/teachers/presentation/providers/teachers_provider.dart';
import 'package:itqan/l10n/app_localizations.dart';

class ClassesListScreen extends ConsumerWidget {
  const ClassesListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final classesAsync = ref.watch(classesNotifierProvider);
    final activeFilter = ref.watch(classActiveFilterProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.classesManagement)),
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
                  hintText: l10n.searchClassHint,
                  onChanged: (val) {
                    ref.read(classSearchQueryProvider.notifier).state = val;
                  },
                ),
                const SizedBox(height: 10),
                // Status Filter Chips Bar
                FilterChipsBar(
                  padding: EdgeInsets.zero,
                  items: [
                    FilterChipItem(id: 'active', label: l10n.activeClasses),
                    FilterChipItem(id: 'all', label: l10n.allClasses),
                    FilterChipItem(id: 'archived', label: l10n.archivedClasses),
                  ],
                  selectedId: activeFilter == true
                      ? 'active'
                      : activeFilter == null
                      ? 'all'
                      : 'archived',
                  onSelected: (id) {
                    if (id == 'active') {
                      ref.read(classActiveFilterProvider.notifier).state = true;
                    } else if (id == 'all') {
                      ref.read(classActiveFilterProvider.notifier).state = null;
                    } else {
                      ref.read(classActiveFilterProvider.notifier).state =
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
            child: classesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline_rounded,
                        size: 48,
                        color: colorScheme.error,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        NetworkErrorMapper.toArabicMessage(err, l10n: l10n),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () {
                          ref.read(classesNotifierProvider.notifier).refresh();
                        },
                        icon: const Icon(Icons.refresh_rounded),
                        label: Text(l10n.retry),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(120, 48),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              data: (classes) {
                if (classes.isEmpty) {
                  return EmptyStateWidget(
                    icon: Icons.school_outlined,
                    title: l10n.emptyClassesTitle,
                    subtitle: l10n.emptyClassesSubtitle,
                    actionLabel: l10n.addClass,
                    actionIcon: Icons.add_rounded,
                    onAction: () => ClassFormDialog.show(context),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () =>
                      ref.read(classesNotifierProvider.notifier).refresh(),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: classes.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (ctx, idx) => _ClassCard(
                      classModel: classes[idx],
                      isDark: isDark,
                      colorScheme: colorScheme,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => ClassFormDialog.show(context),
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        icon: const Icon(Icons.add_rounded),
        label: Text(
          l10n.addClass,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      bottomNavigationBar: const AppBottomNavBar(
        currentRoute: AppRoutes.adminClasses,
      ),
    );
  }
}

class _ClassCard extends ConsumerWidget {
  final ClassModel classModel;
  final bool isDark;
  final ColorScheme colorScheme;

  const _ClassCard({
    required this.classModel,
    required this.isDark,
    required this.colorScheme,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    final levelBgColor = isDark
        ? AppColors.presentDarkContainer
        : AppColors.presentLight;
    final levelTextColor = isDark ? const Color(0xFF81C784) : AppColors.present;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Level badge, Class name, status badge, menu
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: levelBgColor,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: levelTextColor.withValues(alpha: 0.3),
                  ),
                ),
                child: Text(
                  l10n.levelOrderText(classModel.levelOrder),
                  style: TextStyle(
                    color: levelTextColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  classModel.name,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
              if (!classModel.isActive) ...[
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
                    l10n.archivedClasses,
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
                tooltip: l10n.classOptionsTooltip,
                itemBuilder: (ctx) => [
                  PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        const Icon(Icons.edit_outlined, size: 20),
                        const SizedBox(width: 8),
                        Text(l10n.editClass),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: classModel.isActive ? 'archive' : 'restore',
                    child: Row(
                      children: [
                        Icon(
                          classModel.isActive
                              ? Icons.archive_outlined
                              : Icons.unarchive_outlined,
                          size: 20,
                          color: classModel.isActive
                              ? colorScheme.error
                              : colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          classModel.isActive
                              ? l10n.archiveClass
                              : l10n.restoreClass,
                          style: TextStyle(
                            color: classModel.isActive
                                ? colorScheme.error
                                : colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                onSelected: (val) async {
                  if (val == 'edit') {
                    await ClassFormDialog.show(context, classModel: classModel);
                  } else if (val == 'archive') {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: Text(l10n.confirmArchiveClassTitle),
                        content: Text(
                          l10n.confirmArchiveClassMessage(classModel.name),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            style: TextButton.styleFrom(
                              minimumSize: const Size(80, 48),
                            ),
                            child: Text(l10n.cancel),
                          ),
                          ElevatedButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: colorScheme.error,
                              foregroundColor: colorScheme.onError,
                              minimumSize: const Size(80, 48),
                            ),
                            child: Text(l10n.archiveClass),
                          ),
                        ],
                      ),
                    );
                    if (confirmed == true) {
                      await ref
                          .read(classesNotifierProvider.notifier)
                          .toggleClassActive(classModel.id, false);
                      ref.invalidate(teachersNotifierProvider);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(l10n.classArchivedSuccess),
                            backgroundColor: Colors.orange.shade800,
                          ),
                        );
                      }
                    }
                  } else if (val == 'restore') {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: Text(l10n.confirmRestoreClassTitle),
                        content: Text(
                          l10n.confirmRestoreClassMessage(classModel.name),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            style: TextButton.styleFrom(
                              minimumSize: const Size(80, 48),
                            ),
                            child: Text(l10n.cancel),
                          ),
                          ElevatedButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: colorScheme.primary,
                              foregroundColor: colorScheme.onPrimary,
                              minimumSize: const Size(80, 48),
                            ),
                            child: Text(l10n.restoreClass),
                          ),
                        ],
                      ),
                    );
                    if (confirmed == true) {
                      await ref
                          .read(classesNotifierProvider.notifier)
                          .toggleClassActive(classModel.id, true);
                      ref.invalidate(teachersNotifierProvider);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(l10n.classRestoredSuccess),
                            backgroundColor: colorScheme.primary,
                          ),
                        );
                      }
                    }
                  }
                },
              ),
            ],
          ),

          if (classModel.description != null &&
              classModel.description!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              classModel.description!,
              style: TextStyle(
                fontSize: 13,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],

          const SizedBox(height: 12),
          Divider(height: 1, color: colorScheme.outlineVariant),
          const SizedBox(height: 12),

          // Bottom meta: teachers + students count
          Row(
            children: [
              Icon(
                Icons.person_pin_circle_outlined,
                size: 18,
                color: colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  classModel.assignedTeacherNames.isNotEmpty
                      ? classModel.assignedTeacherNames.join('، ')
                      : l10n.noAssignedTeachers,
                  style: TextStyle(
                    fontSize: 13,
                    color: classModel.assignedTeacherNames.isNotEmpty
                        ? colorScheme.onSurface
                        : colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? colorScheme.surfaceContainerHighest
                      : colorScheme.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.groups_rounded,
                      size: 16,
                      color: isDark
                          ? const Color(0xFF81C784)
                          : colorScheme.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      l10n.studentsCountLabel(classModel.studentsCount),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
