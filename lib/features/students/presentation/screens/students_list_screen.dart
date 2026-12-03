import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:itqan/app/router/app_routes.dart';
import 'package:itqan/core/design_system/tokens.dart';
import 'package:itqan/core/design_system/widgets/app_bottom_nav_bar.dart';
import 'package:itqan/core/design_system/widgets/app_card.dart';
import 'package:itqan/core/design_system/widgets/app_search_field.dart';
import 'package:itqan/core/design_system/widgets/empty_state.dart';
import 'package:itqan/core/design_system/widgets/error_state.dart';
import 'package:itqan/core/design_system/widgets/filter_chips_bar.dart';
import 'package:itqan/core/errors/network_exceptions.dart';
import 'package:itqan/core/utils/app_snackbar.dart';
import 'package:itqan/features/classes/presentation/providers/classes_provider.dart';
import 'package:itqan/features/students/domain/models/student_model.dart';
import 'package:itqan/features/students/domain/models/student_status.dart';
import 'package:itqan/features/students/presentation/providers/students_provider.dart';
import 'package:itqan/features/students/presentation/screens/move_student_dialog.dart';
import 'package:itqan/features/students/presentation/screens/promote_students_dialog.dart';
import 'package:itqan/features/students/presentation/screens/student_form_dialog.dart';
import 'package:itqan/l10n/app_localizations.dart';

class StudentsListScreen extends ConsumerStatefulWidget {
  const StudentsListScreen({super.key});

  @override
  ConsumerState<StudentsListScreen> createState() => _StudentsListScreenState();
}

class _StudentsListScreenState extends ConsumerState<StudentsListScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMore();
    }
  }

  Future<void> _loadMore() async {
    final errorMsg = await ref
        .read(studentsNotifierProvider.notifier)
        .loadMore();
    if (errorMsg != null && mounted) {
      AppSnackBar.showTopErrorWithRetry(
        context,
        message: errorMsg,
        onRetry: _loadMore,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final studentsAsync = ref.watch(studentsNotifierProvider);
    final classesAsync = ref.watch(teacherAssignedClassesProvider);
    final selectedIds = ref.watch(selectedStudentIdsProvider);
    final classFilter = ref.watch(studentClassFilterProvider);
    final statusFilter = ref.watch(studentStatusFilterProvider);

    final isSelectionMode = selectedIds.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isSelectionMode
              ? l10n.selectedCount(selectedIds.length)
              : l10n.studentsManagement,
        ),
        actions: isSelectionMode
            ? [
                TextButton(
                  onPressed: () {
                    final currentStudents = studentsAsync.asData?.value ?? [];
                    if (selectedIds.length == currentStudents.length) {
                      ref
                          .read(studentsNotifierProvider.notifier)
                          .clearSelection();
                    } else {
                      ref
                          .read(studentsNotifierProvider.notifier)
                          .selectAllStudents(currentStudents);
                    }
                  },
                  child: Text(
                    selectedIds.length ==
                            (studentsAsync.asData?.value.length ?? 0)
                        ? l10n.clearSelection
                        : l10n.selectAll,
                    style: TextStyle(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l10n.clearSelection,
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () {
                    ref
                        .read(studentsNotifierProvider.notifier)
                        .clearSelection();
                  },
                ),
              ]
            : [
                IconButton(
                  tooltip: l10n.importStudents,
                  icon: const Icon(Icons.upload_file_rounded),
                  onPressed: () {
                    context.push(AppRoutes.adminStudentImport);
                  },
                ),
              ],
      ),
      body: Column(
        children: [
          // Search & Filter Section
          Container(
            color: colorScheme.surfaceContainer,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Search bar
                AppSearchField(
                  hintText: l10n.searchStudentHint,
                  onChanged: (val) {
                    ref.read(studentSearchQueryProvider.notifier).state = val;
                  },
                ),
                const SizedBox(height: 10),

                // Classes Filter Chips
                FilterChipsBar(
                  padding: EdgeInsets.zero,
                  items: [
                    FilterChipItem(id: 'all', label: l10n.allClasses),
                    FilterChipItem(
                      id: 'unassigned',
                      label: l10n.unassignedClass,
                    ),
                    ...(classesAsync.asData?.value ?? []).map(
                      (c) => FilterChipItem(id: c.id, label: c.name),
                    ),
                  ],
                  selectedId: classFilter ?? 'all',
                  onSelected: (id) {
                    ref.read(studentClassFilterProvider.notifier).state =
                        id == 'all' ? null : id;
                  },
                ),
                const SizedBox(height: 8),

                // Status Filter Chips
                FilterChipsBar(
                  padding: EdgeInsets.zero,
                  items: [
                    FilterChipItem(id: 'all', label: l10n.allClasses),
                    ...StudentStatus.values.map(
                      (st) => FilterChipItem(id: st.name, label: st.label),
                    ),
                  ],
                  selectedId: statusFilter?.name ?? 'all',
                  onSelected: (id) {
                    if (id == 'all') {
                      ref.read(studentStatusFilterProvider.notifier).state =
                          null;
                    } else {
                      ref.read(studentStatusFilterProvider.notifier).state =
                          StudentStatus.values.firstWhere((s) => s.name == id);
                    }
                  },
                ),
              ],
            ),
          ),
          Divider(height: 1, color: colorScheme.outlineVariant),

          // Students List
          Expanded(
            child: studentsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => ErrorState(
                message: NetworkErrorMapper.toArabicMessage(err, l10n: l10n),
                onRetry: () =>
                    ref.read(studentsNotifierProvider.notifier).refresh(),
              ),
              data: (students) {
                if (students.isEmpty) {
                  return EmptyState(
                    icon: Icons.person_off_outlined,
                    title: l10n.emptyStudentsTitle,
                    subtitle: l10n.emptyStudentsSubtitle,
                    actionLabel: l10n.addStudent,
                    onAction: () => StudentFormDialog.show(context),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () =>
                      ref.read(studentsNotifierProvider.notifier).refresh(),
                  child: ListView.separated(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: students.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = students[index];
                      final isSelected = selectedIds.contains(item.id);
                      return _StudentCard(
                        student: item,
                        isSelected: isSelected,
                        isSelectionMode: isSelectionMode,
                        isDark: isDark,
                        colorScheme: colorScheme,
                        onToggleSelect: () {
                          ref
                              .read(studentsNotifierProvider.notifier)
                              .toggleSelectStudent(item.id);
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ),

          // Bulk action bottom bar
          if (isSelectionMode)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final changed = await showDialog<bool>(
                            context: context,
                            builder: (_) => PromoteStudentsDialog(
                              studentIds: selectedIds.toList(),
                            ),
                          );
                          if (!context.mounted) return;

                          if (changed == true) {
                            ref
                                .read(studentsNotifierProvider.notifier)
                                .clearSelection();
                            await ref
                                .read(studentsNotifierProvider.notifier)
                                .refresh();
                          }
                        },
                        icon: const Icon(Icons.arrow_upward_rounded),
                        label: Text(
                          '${l10n.promoteAction} (${selectedIds.length})',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(
                            AppTouchTargets.minTarget,
                          ),
                          side: BorderSide(color: colorScheme.primary),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          MoveStudentDialog.showBulk(
                            context,
                            studentIds: selectedIds.toList(),
                          );
                        },
                        icon: const Icon(Icons.drive_file_move_rounded),
                        label: Text(
                          '${l10n.moveStudentsBulk} (${selectedIds.length})',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colorScheme.primary,
                          foregroundColor: colorScheme.onPrimary,
                          minimumSize: const Size.fromHeight(
                            AppTouchTargets.minTarget,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: isSelectionMode
          ? null
          : FloatingActionButton.extended(
              onPressed: () => StudentFormDialog.show(context),
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
              icon: const Icon(Icons.person_add_rounded),
              label: Text(
                l10n.addStudent,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
      bottomNavigationBar: isSelectionMode
          ? null
          : const AppBottomNavBar(currentRoute: AppRoutes.adminStudents),
    );
  }
}

class _StudentCard extends ConsumerWidget {
  final StudentModel student;
  final bool isSelected;
  final bool isSelectionMode;
  final bool isDark;
  final ColorScheme colorScheme;
  final VoidCallback onToggleSelect;

  const _StudentCard({
    required this.student,
    required this.isSelected,
    required this.isSelectionMode,
    required this.isDark,
    required this.colorScheme,
    required this.onToggleSelect,
  });

  Color _getStatusColor(StudentStatus status) {
    switch (status) {
      case StudentStatus.active:
        return isDark ? const Color(0xFF81C784) : AppColors.present;
      case StudentStatus.pendingApproval:
        return isDark ? const Color(0xFFFFB74D) : AppColors.warning;
      case StudentStatus.paused:
        return isDark ? const Color(0xFFFFB74D) : Colors.orange.shade800;
      case StudentStatus.graduated:
        return isDark ? const Color(0xFF64B5F6) : Colors.blue.shade700;
      case StudentStatus.left:
        return colorScheme.onSurfaceVariant;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final statusColor = _getStatusColor(student.status);

    return InkWell(
      onLongPress: onToggleSelect,
      onTap: isSelectionMode
          ? onToggleSelect
          : () => context.push('/students/${student.id}'),
      borderRadius: BorderRadius.circular(12),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Checkbox/Number, Name, Status, Menu
            Row(
              children: [
                if (isSelectionMode) ...[
                  Checkbox(
                    value: isSelected,
                    activeColor: colorScheme.primary,
                    onChanged: (_) => onToggleSelect(),
                  ),
                ] else ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '#${student.studentNo}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Text(
                    student.fullName,
                    style: AppTypography.titleMedium.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: isDark ? 0.2 : 0.1),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: statusColor.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    student.status.label,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (!isSelectionMode)
                  PopupMenuButton<String>(
                    icon: Icon(
                      Icons.more_vert_rounded,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    tooltip: l10n.studentOptionsTooltip,
                    itemBuilder: (ctx) => [
                      PopupMenuItem(
                        value: 'profile',
                        child: Row(
                          children: [
                            const Icon(Icons.account_box_outlined, size: 20),
                            const SizedBox(width: 8),
                            Expanded(child: Text(l10n.studentProfileTitle)),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            const Icon(Icons.edit_outlined, size: 20),
                            const SizedBox(width: 8),
                            Expanded(child: Text(l10n.editStudent)),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'move',
                        child: Row(
                          children: [
                            const Icon(
                              Icons.drive_file_move_outlined,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(child: Text(l10n.moveStudent)),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'status',
                        child: Row(
                          children: [
                            const Icon(Icons.sync_rounded, size: 20),
                            const SizedBox(width: 8),
                            Expanded(child: Text(l10n.studentStatus)),
                          ],
                        ),
                      ),
                    ],
                    onSelected: (val) async {
                      if (val == 'profile') {
                        await context.push('/students/${student.id}');
                      } else if (val == 'edit') {
                        await StudentFormDialog.show(context, student: student);
                      } else if (val == 'move') {
                        await MoveStudentDialog.showSingle(
                          context,
                          studentId: student.id,
                          studentName: student.fullName,
                        );
                      } else if (val == 'status') {
                        final selected = await showDialog<StudentStatus>(
                          context: context,
                          builder: (ctx) => SimpleDialog(
                            title: Text(l10n.studentStatus),
                            children: StudentStatus.values
                                .map(
                                  (st) => SimpleDialogOption(
                                    onPressed: () => Navigator.pop(ctx, st),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 6,
                                      ),
                                      child: Text(
                                        st.label,
                                        style: TextStyle(
                                          fontWeight: st == student.status
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                          color: st == student.status
                                              ? colorScheme.primary
                                              : colorScheme.onSurface,
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        );
                        if (selected != null &&
                            selected != student.status &&
                            context.mounted) {
                          await ref
                              .read(studentsNotifierProvider.notifier)
                              .updateStatus(student.id, selected);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(l10n.statusChangedSuccess),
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

            const SizedBox(height: 8),

            // Class chip & Guardian Info
            Row(
              children: [
                Icon(
                  Icons.school_outlined,
                  size: 16,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: student.className != null
                          ? colorScheme.primary.withValues(
                              alpha: isDark ? 0.2 : 0.1,
                            )
                          : (isDark
                                ? const Color(0xFF332005)
                                : Colors.orange.shade50),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      student.className ?? l10n.unassignedClass,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: student.className != null
                            ? colorScheme.primary
                            : (isDark
                                  ? const Color(0xFFFFB74D)
                                  : Colors.orange.shade900),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                if (student.guardianName != null &&
                    student.guardianName!.isNotEmpty) ...[
                  Icon(
                    Icons.family_restroom_rounded,
                    size: 16,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      student.guardianName!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmall.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
                if (student.guardianPhone != null &&
                    student.guardianPhone!.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Icon(
                    Icons.phone_outlined,
                    size: 14,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      student.guardianPhone!,
                      style: AppTypography.bodySmall.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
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
