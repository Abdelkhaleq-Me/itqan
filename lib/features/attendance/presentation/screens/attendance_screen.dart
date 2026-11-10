import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:itqan/core/theme/app_theme.dart';
import 'package:itqan/features/attendance/domain/models/attendance_status.dart';
import 'package:itqan/features/attendance/presentation/providers/attendance_provider.dart';
import 'package:itqan/features/classes/presentation/providers/classes_provider.dart';
import 'package:itqan/l10n/app_localizations.dart';

class AttendanceScreen extends ConsumerStatefulWidget {
  final String? initialClassId;
  final DateTime? initialDate;

  const AttendanceScreen({super.key, this.initialClassId, this.initialDate});

  @override
  ConsumerState<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends ConsumerState<AttendanceScreen> {
  String? _selectedClassId;

  @override
  void initState() {
    super.initState();
    _selectedClassId = widget.initialClassId;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    final classesState = ref.read(classesNotifierProvider);
    final classes = classesState.value ?? [];

    if (_selectedClassId == null && classes.isNotEmpty) {
      _selectedClassId = classes.first.id;
    }

    if (_selectedClassId != null) {
      ref
          .read(attendanceProvider.notifier)
          .initialize(
            classId: _selectedClassId!,
            date: widget.initialDate ?? DateTime.now(),
          );
    }
  }

  Future<void> _pickDate(DateTime currentDate) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: currentDate.isAfter(now) ? now : currentDate,
      firstDate: DateTime(2020),
      lastDate: now,
      locale: const Locale('ar'),
    );

    if (picked != null) {
      ref.read(attendanceProvider.notifier).changeDate(picked);
    }
  }

  Future<void> _confirmDeleteAttendance(
    String studentId,
    String studentName,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.confirmDeleteAttendanceTitle),
        content: Text(l10n.confirmDeleteAttendanceMessage(studentName)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.deleteAttendance),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final success = await ref
          .read(attendanceProvider.notifier)
          .deleteStudentAttendance(studentId);

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.check_circle_rounded, color: Colors.white),
                  const SizedBox(width: 8),
                  Text(l10n.attendanceDeletedSuccess),
                ],
              ),
              backgroundColor: AppTheme.primaryGreen,
            ),
          );
        } else {
          final error = ref.read(attendanceProvider).errorMessage;
          if (error != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(error),
                backgroundColor: Colors.red.shade700,
              ),
            );
          }
        }
      }
    }
  }

  Future<void> _showNoteDialog(
    String studentId,
    String studentName,
    String? currentNote,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController(text: currentNote ?? '');

    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          '${l10n.attendanceNoteDialogTitle}: $studentName',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: controller,
          maxLines: 3,
          autofocus: true,
          decoration: InputDecoration(
            hintText: l10n.attendanceNoteHint,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: Text(l10n.save),
          ),
        ],
      ),
    );

    if (result != null) {
      ref.read(attendanceProvider.notifier).setNote(studentId, result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final attendanceState = ref.watch(attendanceProvider);
    final classesState = ref.watch(classesNotifierProvider);
    final classes = classesState.value ?? [];

    final dateFormat = DateFormat('EEEE d MMMM yyyy', 'ar');

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.attendanceTitle),
        actions: [
          // "All Present" Action Button
          if (attendanceState.isEditable && attendanceState.students.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: FilledButton.tonalIcon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.secondaryGreen.withValues(
                    alpha: 0.15,
                  ),
                  foregroundColor: AppTheme.primaryGreenDark,
                  minimumSize: const Size(48, 40),
                ),
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  ref.read(attendanceProvider.notifier).setAllPresent();
                },
                icon: const Icon(Icons.done_all_rounded, size: 20),
                label: Text(
                  l10n.allPresentButton,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Class Selector & Date Navigation Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Class Selection Dropdown
                  if (classes.isNotEmpty)
                    DropdownButtonFormField<String>(
                      initialValue:
                          _selectedClassId ??
                          (classes.isNotEmpty ? classes.first.id : null),
                      decoration: InputDecoration(
                        labelText: l10n.classesManagement,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                      items: classes
                          .map(
                            (c) => DropdownMenuItem(
                              value: c.id,
                              child: Text(c.name),
                            ),
                          )
                          .toList(),
                      onChanged: (newClassId) {
                        if (newClassId != null &&
                            newClassId != _selectedClassId) {
                          setState(() {
                            _selectedClassId = newClassId;
                          });
                          ref
                              .read(attendanceProvider.notifier)
                              .initialize(
                                classId: newClassId,
                                date: attendanceState.date,
                              );
                        }
                      },
                    ),

                  const SizedBox(height: 10),

                  // Date Navigator
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_right_rounded),
                        tooltip: l10n.previousDay,
                        onPressed: () {
                          final prevDay = attendanceState.date.subtract(
                            const Duration(days: 1),
                          );
                          ref
                              .read(attendanceProvider.notifier)
                              .changeDate(prevDay);
                        },
                      ),
                      Expanded(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () => _pickDate(attendanceState.date),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.surfaceWarm,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.calendar_today_rounded,
                                  size: 18,
                                  color: AppTheme.primaryGreen,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    dateFormat.format(attendanceState.date),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.chevron_left_rounded),
                        tooltip: l10n.nextDay,
                        onPressed: () {
                          final nextDay = attendanceState.date.add(
                            const Duration(days: 1),
                          );
                          ref
                              .read(attendanceProvider.notifier)
                              .changeDate(nextDay);
                        },
                      ),
                      TextButton(
                        onPressed: () {
                          ref
                              .read(attendanceProvider.notifier)
                              .changeDate(DateTime.now());
                        },
                        child: Text(l10n.todayButton),
                      ),
                    ],
                  ),

                  // Edit Window Expired Alert
                  if (!attendanceState.isEditable)
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.amber.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.amber.shade400),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.lock_clock_rounded,
                            size: 18,
                            color: Colors.amber.shade900,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n.editWindowExpiredNotice(
                                attendanceState.editWindowDays,
                              ),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.amber.shade900,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),

            // Attendance Summary Counters Bar
            if (attendanceState.students.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                color: Colors.grey.shade100,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _SummaryChip(
                      label: l10n.attendanceStatusPresent,
                      count: attendanceState.summary.present,
                      color: AttendanceStatus.present.color,
                      backgroundColor: AttendanceStatus.present.backgroundColor,
                    ),
                    _SummaryChip(
                      label: l10n.attendanceStatusAbsent,
                      count: attendanceState.summary.absent,
                      color: AttendanceStatus.absent.color,
                      backgroundColor: AttendanceStatus.absent.backgroundColor,
                    ),
                    _SummaryChip(
                      label: l10n.attendanceStatusLate,
                      count: attendanceState.summary.late,
                      color: AttendanceStatus.late.color,
                      backgroundColor: AttendanceStatus.late.backgroundColor,
                    ),
                    _SummaryChip(
                      label: l10n.attendanceStatusExcused,
                      count: attendanceState.summary.excused,
                      color: AttendanceStatus.excused.color,
                      backgroundColor: AttendanceStatus.excused.backgroundColor,
                    ),
                  ],
                ),
              ),

            // Content Area
            Expanded(child: _buildContent(context, l10n, attendanceState)),

            // Sticky Bottom Save Bar
            if (attendanceState.isEditable &&
                attendanceState.students.isNotEmpty)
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
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.primaryGreen,
                    minimumSize: const Size(double.infinity, 52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: attendanceState.isSaving
                      ? null
                      : () async {
                          HapticFeedback.mediumImpact();
                          final success = await ref
                              .read(attendanceProvider.notifier)
                              .saveAttendance();
                          if (context.mounted) {
                            if (success) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Row(
                                    children: [
                                      const Icon(
                                        Icons.check_circle_rounded,
                                        color: Colors.white,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(l10n.attendanceSavedSuccess),
                                    ],
                                  ),
                                  backgroundColor: AppTheme.primaryGreen,
                                ),
                              );
                            } else if (attendanceState.errorMessage != null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(attendanceState.errorMessage!),
                                  backgroundColor: Colors.red.shade700,
                                ),
                              );
                            }
                          }
                        },
                  icon: attendanceState.isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save_rounded),
                  label: Text(
                    attendanceState.isSaving
                        ? l10n.savingAttendance
                        : l10n.saveAttendance,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    AppLocalizations l10n,
    AttendanceState state,
  ) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: 56,
                color: Colors.red.shade400,
              ),
              const SizedBox(height: 12),
              Text(
                state.errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _loadData,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(l10n.retry),
              ),
            ],
          ),
        ),
      );
    }

    if (state.students.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.people_outline_rounded,
                size: 64,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 12),
              Text(
                l10n.noStudentsInClass,
                style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: state.students.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final student = state.students[index];
        final status = state.statuses[student.id] ?? AttendanceStatus.present;
        final note = state.notes[student.id];

        return Card(
          elevation: 0.5,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: status == AttendanceStatus.absent
                  ? Colors.red.shade200
                  : Colors.grey.shade200,
              width: status == AttendanceStatus.absent ? 1.5 : 1,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                // Student Order / Number
                Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceWarm,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: Colors.grey.shade800,
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Student Name & Optional Note
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        student.fullName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryGreenDark,
                        ),
                      ),
                      if (note != null && note.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.note_rounded,
                              size: 14,
                              color: Colors.grey.shade600,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                note,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade700,
                                  fontStyle: FontStyle.italic,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),

                // Note Action Button (>= 48dp)
                IconButton(
                  iconSize: 22,
                  tooltip: note != null && note.isNotEmpty
                      ? l10n.editNote
                      : l10n.addNote,
                  icon: Icon(
                    note != null && note.isNotEmpty
                        ? Icons.edit_note_rounded
                        : Icons.note_add_outlined,
                    color: note != null && note.isNotEmpty
                        ? AppTheme.primaryGreen
                        : Colors.grey.shade500,
                  ),
                  onPressed: state.isEditable
                      ? () =>
                            _showNoteDialog(student.id, student.fullName, note)
                      : null,
                ),

                // Delete Attendance Entry (inside edit window)
                if (state.existingRecordIds.containsKey(student.id))
                  IconButton(
                    iconSize: 22,
                    tooltip: l10n.deleteAttendance,
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      color: Colors.red.shade400,
                    ),
                    onPressed: state.isEditable
                        ? () => _confirmDeleteAttendance(
                            student.id,
                            student.fullName,
                          )
                        : null,
                  ),
                const SizedBox(width: 6),

                // ONE-TAP STATUS TOGGLE BUTTON (>= 48x48 dp)
                Semantics(
                  button: true,
                  label: '${student.fullName}: ${status.labelAr}',
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: state.isEditable
                        ? () {
                            HapticFeedback.lightImpact();
                            ref
                                .read(attendanceProvider.notifier)
                                .toggleStatus(student.id);
                          }
                        : null,
                    child: Container(
                      constraints: const BoxConstraints(
                        minWidth: 104,
                        minHeight: 48,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: status.backgroundColor,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: status.color.withValues(alpha: 0.5),
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(status.icon, size: 20, color: status.color),
                          const SizedBox(width: 8),
                          Text(
                            status.labelAr,
                            style: TextStyle(
                              color: status.color,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SummaryChip extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  final Color backgroundColor;

  const _SummaryChip({
    required this.label,
    required this.count,
    required this.color,
    required this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$count',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
