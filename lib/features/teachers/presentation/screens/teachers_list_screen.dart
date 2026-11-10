import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/core/theme/app_theme.dart';
import 'package:itqan/features/teachers/domain/models/teacher_model.dart';
import 'package:itqan/features/teachers/presentation/providers/teachers_provider.dart';
import 'package:itqan/features/teachers/presentation/screens/assign_classes_dialog.dart';
import 'package:itqan/features/teachers/presentation/screens/teacher_form_dialog.dart';
import 'package:itqan/l10n/app_localizations.dart';

class TeachersListScreen extends ConsumerWidget {
  const TeachersListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final teachersAsync = ref.watch(teachersNotifierProvider);
    final activeFilter = ref.watch(teacherActiveFilterProvider);
    final searchQuery = ref.watch(teacherSearchQueryProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.teachersManagement)),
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
                    ref.read(teacherSearchQueryProvider.notifier).state = val;
                  },
                  decoration: InputDecoration(
                    hintText: l10n.searchTeacherHint,
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () {
                              ref
                                      .read(teacherSearchQueryProvider.notifier)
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
                        label: l10n.activeTeachers,
                        isSelected: activeFilter == true,
                        onSelected: () {
                          ref.read(teacherActiveFilterProvider.notifier).state =
                              true;
                        },
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: l10n.allTeachers,
                        isSelected: activeFilter == null,
                        onSelected: () {
                          ref.read(teacherActiveFilterProvider.notifier).state =
                              null;
                        },
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: l10n.disabledTeachers,
                        isSelected: activeFilter == false,
                        onSelected: () {
                          ref.read(teacherActiveFilterProvider.notifier).state =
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
            child: teachersAsync.when(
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
                        onPressed: () => ref
                            .read(teachersNotifierProvider.notifier)
                            .refresh(),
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
              data: (teachers) {
                if (teachers.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.person_off_outlined,
                            size: 64,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            l10n.emptyTeachersTitle,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryGreenDark,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l10n.emptyTeachersSubtitle,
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
                      ref.read(teachersNotifierProvider.notifier).refresh(),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: teachers.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = teachers[index];
                      return _TeacherCard(teacher: item);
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
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: Text(
          l10n.addTeacher,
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

class _TeacherCard extends ConsumerWidget {
  final TeacherModel teacher;

  const _TeacherCard({required this.teacher});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: teacher.isActive ? Colors.grey.shade200 : Colors.red.shade100,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Avatar, Name, Username, Status, Menu
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: teacher.isActive
                      ? AppTheme.primaryGreen
                      : Colors.grey.shade400,
                  foregroundColor: Colors.white,
                  child: const Icon(Icons.person_rounded),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        teacher.fullName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryGreenDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '@${teacher.username}',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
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
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Text(
                      l10n.disabledTeachers,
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
                  tooltip: 'خيارات المعلم',
                  itemBuilder: (ctx) => [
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
                                ? Colors.red.shade700
                                : AppTheme.primaryGreen,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            teacher.isActive
                                ? l10n.disableAccount
                                : l10n.enableAccount,
                            style: TextStyle(
                              color: teacher.isActive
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
                                        color: Colors.grey.shade100,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: SelectableText(
                                        tempPass,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.redAccent,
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
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(l10n.credentialsCopied),
                                          backgroundColor:
                                              AppTheme.primaryGreen,
                                        ),
                                      );
                                    },
                                    icon: const Icon(
                                      Icons.copy_rounded,
                                      size: 18,
                                    ),
                                    label: Text(l10n.copyCredentials),
                                    style: OutlinedButton.styleFrom(
                                      minimumSize: const Size(120, 48),
                                    ),
                                  ),
                                  ElevatedButton(
                                    onPressed: () => Navigator.pop(ctx),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppTheme.primaryGreen,
                                      foregroundColor: Colors.white,
                                      minimumSize: const Size(80, 48),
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
                                backgroundColor: Colors.red.shade700,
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
                              backgroundColor: AppTheme.primaryGreen,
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
                              backgroundColor: Colors.red.shade700,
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
                    color: Colors.grey.shade600,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    teacher.phone!,
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 12),

            // Assigned classes section
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(
                  Icons.school_outlined,
                  size: 18,
                  color: Colors.grey.shade600,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: teacher.assignedClasses.isEmpty
                      ? Text(
                          l10n.noClassesAssigned,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.orange.shade800,
                            fontWeight: FontWeight.w500,
                          ),
                        )
                      : Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: teacher.assignedClasses
                              .map(
                                (c) => Chip(
                                  label: Text(
                                    c.className,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.primaryGreenDark,
                                    ),
                                  ),
                                  backgroundColor: AppTheme.primaryGreen
                                      .withValues(alpha: 0.1),
                                  padding: EdgeInsets.zero,
                                  visualDensity: VisualDensity.compact,
                                ),
                              )
                              .toList(),
                        ),
                ),
                TextButton.icon(
                  onPressed: () => AssignClassesDialog.show(context, teacher),
                  icon: const Icon(Icons.add_link_rounded, size: 16),
                  label: Text(
                    l10n.assignClasses,
                    style: const TextStyle(fontSize: 12),
                  ),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    minimumSize: const Size(64, 48),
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
