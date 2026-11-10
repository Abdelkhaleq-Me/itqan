import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:itqan/app/router/app_routes.dart';
import 'package:itqan/core/theme/app_theme.dart';
import 'package:itqan/features/classes/data/classes_repository.dart';
import 'package:itqan/features/classes/domain/models/class_model.dart';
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
  List<ClassModel> _classes = [];

  @override
  void initState() {
    super.initState();
    _loadClasses();
  }

  Future<void> _loadClasses() async {
    try {
      final res = await ref.read(classesRepositoryProvider).fetchClasses();
      if (mounted) setState(() => _classes = res);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final studentsAsync = ref.watch(studentsNotifierProvider);
    final selectedIds = ref.watch(selectedStudentIdsProvider);
    final searchQuery = ref.watch(studentSearchQueryProvider);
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
                    style: const TextStyle(
                      color: Colors.white,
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
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Search bar
                TextField(
                  onChanged: (val) {
                    ref.read(studentSearchQueryProvider.notifier).state = val;
                  },
                  decoration: InputDecoration(
                    hintText: l10n.searchStudentHint,
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () {
                              ref
                                      .read(studentSearchQueryProvider.notifier)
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

                // Classes Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterChip(
                        label: l10n.allClasses,
                        isSelected: classFilter == null,
                        onSelected: () {
                          ref.read(studentClassFilterProvider.notifier).state =
                              null;
                        },
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: l10n.unassignedClass,
                        isSelected: classFilter == 'unassigned',
                        onSelected: () {
                          ref.read(studentClassFilterProvider.notifier).state =
                              'unassigned';
                        },
                      ),
                      ..._classes.map(
                        (c) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: _FilterChip(
                            label: c.name,
                            isSelected: classFilter == c.id,
                            onSelected: () {
                              ref
                                      .read(studentClassFilterProvider.notifier)
                                      .state =
                                  c.id;
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                // Status Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterChip(
                        label: l10n.allClasses,
                        isSelected: statusFilter == null,
                        onSelected: () {
                          ref.read(studentStatusFilterProvider.notifier).state =
                              null;
                        },
                      ),
                      ...StudentStatus.values.map(
                        (st) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: _FilterChip(
                            label: st.label,
                            isSelected: statusFilter == st,
                            onSelected: () {
                              ref
                                      .read(
                                        studentStatusFilterProvider.notifier,
                                      )
                                      .state =
                                  st;
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Students List
          Expanded(
            child: studentsAsync.when(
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
                            .read(studentsNotifierProvider.notifier)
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
              data: (students) {
                if (students.isEmpty) {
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
                            l10n.emptyStudentsTitle,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryGreenDark,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l10n.emptyStudentsSubtitle,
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
                      ref.read(studentsNotifierProvider.notifier).refresh(),
                  child: ListView.separated(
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
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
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
                          if (changed == true) {
                            ref
                                .read(studentsNotifierProvider.notifier)
                                .clearSelection();
                            ref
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
                          foregroundColor: AppTheme.primaryGreenDark,
                          minimumSize: const Size.fromHeight(48),
                          side: const BorderSide(color: AppTheme.primaryGreen),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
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
                          backgroundColor: AppTheme.primaryGreen,
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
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
              icon: const Icon(Icons.person_add_rounded),
              label: Text(
                l10n.addStudent,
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

class _StudentCard extends ConsumerWidget {
  final StudentModel student;
  final bool isSelected;
  final bool isSelectionMode;
  final VoidCallback onToggleSelect;

  const _StudentCard({
    required this.student,
    required this.isSelected,
    required this.isSelectionMode,
    required this.onToggleSelect,
  });

  Color _getStatusColor(StudentStatus status) {
    switch (status) {
      case StudentStatus.active:
        return AppTheme.primaryGreen;
      case StudentStatus.paused:
        return Colors.orange.shade800;
      case StudentStatus.graduated:
        return Colors.blue.shade700;
      case StudentStatus.left:
        return Colors.grey.shade600;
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
      child: Card(
        elevation: isSelected ? 3 : 1,
        color: isSelected
            ? AppTheme.primaryGreen.withValues(alpha: 0.05)
            : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isSelected ? AppTheme.primaryGreen : Colors.grey.shade200,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Padding(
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
                      activeColor: AppTheme.primaryGreen,
                      onChanged: (_) => onToggleSelect(),
                    ),
                  ] else ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '#${student.studentNo}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Text(
                      student.fullName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryGreenDark,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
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
                      icon: const Icon(Icons.more_vert_rounded),
                      tooltip: 'خيارات الطالب',
                      itemBuilder: (ctx) => [
                        PopupMenuItem(
                          value: 'profile',
                          child: Row(
                            children: [
                              const Icon(Icons.account_box_outlined, size: 20),
                              const SizedBox(width: 8),
                              Text(l10n.studentProfileTitle),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              const Icon(Icons.edit_outlined, size: 20),
                              const SizedBox(width: 8),
                              Text(l10n.editStudent),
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
                              Text(l10n.moveStudent),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'status',
                          child: Row(
                            children: [
                              const Icon(Icons.sync_rounded, size: 20),
                              const SizedBox(width: 8),
                              Text(l10n.studentStatus),
                            ],
                          ),
                        ),
                      ],
                      onSelected: (val) async {
                        if (val == 'profile') {
                          context.push('/students/${student.id}');
                        } else if (val == 'edit') {
                          StudentFormDialog.show(context, student: student);
                        } else if (val == 'move') {
                          MoveStudentDialog.showSingle(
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
                                                ? AppTheme.primaryGreen
                                                : Colors.black87,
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

              const SizedBox(height: 8),

              // Class chip & Guardian Info
              Row(
                children: [
                  Icon(
                    Icons.school_outlined,
                    size: 16,
                    color: Colors.grey.shade600,
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: student.className != null
                          ? AppTheme.primaryGreen.withValues(alpha: 0.1)
                          : Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      student.className ?? l10n.unassignedClass,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: student.className != null
                            ? AppTheme.primaryGreenDark
                            : Colors.orange.shade900,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (student.guardianName != null &&
                      student.guardianName!.isNotEmpty) ...[
                    Icon(
                      Icons.family_restroom_rounded,
                      size: 16,
                      color: Colors.grey.shade500,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      student.guardianName!,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                  if (student.guardianPhone != null &&
                      student.guardianPhone!.isNotEmpty) ...[
                    const SizedBox(width: 10),
                    Icon(
                      Icons.phone_outlined,
                      size: 14,
                      color: Colors.grey.shade500,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      student.guardianPhone!,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
