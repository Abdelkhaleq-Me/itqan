import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/core/theme/app_theme.dart';
import 'package:itqan/features/classes/domain/models/class_model.dart';
import 'package:itqan/features/classes/presentation/providers/classes_provider.dart';
import 'package:itqan/features/classes/presentation/screens/class_form_dialog.dart';
import 'package:itqan/l10n/app_localizations.dart';

class ClassesListScreen extends ConsumerWidget {
  const ClassesListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final classesAsync = ref.watch(classesNotifierProvider);
    final activeFilter = ref.watch(classActiveFilterProvider);
    final searchQuery = ref.watch(classSearchQueryProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.classesManagement)),
      body: Column(
        children: [
          // Search & Filter header
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              children: [
                // Search bar
                TextField(
                  onChanged: (val) {
                    ref.read(classSearchQueryProvider.notifier).state = val;
                  },
                  decoration: InputDecoration(
                    hintText: l10n.searchClassHint,
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () {
                              ref
                                      .read(classSearchQueryProvider.notifier)
                                      .state =
                                  '';
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.grey.shade100,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                // Status Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterChip(
                        label: l10n.activeClasses,
                        isSelected: activeFilter == true,
                        onSelected: () {
                          ref.read(classActiveFilterProvider.notifier).state =
                              true;
                        },
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: l10n.allClasses,
                        isSelected: activeFilter == null,
                        onSelected: () {
                          ref.read(classActiveFilterProvider.notifier).state =
                              null;
                        },
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: l10n.archivedClasses,
                        isSelected: activeFilter == false,
                        onSelected: () {
                          ref.read(classActiveFilterProvider.notifier).state =
                              false;
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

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
                        color: Colors.red.shade400,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        err.toString().replaceAll('Exception: ', ''),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 16),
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
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.school_outlined,
                            size: 64,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            l10n.emptyClassesTitle,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryGreenDark,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l10n.emptyClassesSubtitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () =>
                      ref.read(classesNotifierProvider.notifier).refresh(),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: classes.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = classes[index];
                      return _ClassCard(classModel: item);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => ClassFormDialog.show(context),
        icon: const Icon(Icons.add_rounded),
        label: Text(
          l10n.addClass,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onSelected;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onSelected(),
      selectedColor: AppTheme.primaryGreen,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : Colors.black87,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }
}

class _ClassCard extends ConsumerWidget {
  final ClassModel classModel;

  const _ClassCard({required this.classModel});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: classModel.isActive
              ? Colors.grey.shade200
              : Colors.red.shade100,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Class name, level badge, status badge, menu
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryGreen.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'المستوى ${classModel.levelOrder}',
                    style: const TextStyle(
                      color: AppTheme.primaryGreenDark,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    classModel.name,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryGreenDark,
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
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Text(
                      l10n.archivedClasses,
                      style: TextStyle(
                        color: Colors.red.shade700,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert_rounded),
                  tooltip: 'خيارات',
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
                                ? Colors.red.shade700
                                : AppTheme.primaryGreen,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            classModel.isActive
                                ? l10n.archiveClass
                                : l10n.restoreClass,
                            style: TextStyle(
                              color: classModel.isActive
                                  ? Colors.red.shade700
                                  : AppTheme.primaryGreen,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  onSelected: (val) async {
                    if (val == 'edit') {
                      ClassFormDialog.show(context, classModel: classModel);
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
                                backgroundColor: Colors.red.shade700,
                                foregroundColor: Colors.white,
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
                                backgroundColor: AppTheme.primaryGreen,
                                foregroundColor: Colors.white,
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
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(l10n.classRestoredSuccess),
                              backgroundColor: AppTheme.primaryGreen,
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
                style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
              ),
            ],

            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 12),

            // Bottom meta: teachers + students count
            Row(
              children: [
                Icon(
                  Icons.person_pin_circle_outlined,
                  size: 18,
                  color: Colors.grey.shade600,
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
                          ? Colors.black87
                          : Colors.grey.shade500,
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
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.groups_rounded,
                        size: 16,
                        color: AppTheme.primaryGreen,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        l10n.studentsCountLabel(classModel.studentsCount),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryGreenDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
