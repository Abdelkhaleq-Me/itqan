import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:itqan/app/router/app_routes.dart';
import 'package:itqan/core/design_system/tokens.dart';
import 'package:itqan/core/design_system/widgets/app_bottom_nav_bar.dart';
import 'package:itqan/core/design_system/widgets/app_card.dart';
import 'package:itqan/core/design_system/widgets/app_top_bar.dart';
import 'package:itqan/core/design_system/widgets/attendance_chip.dart';
import 'package:itqan/core/design_system/widgets/empty_state.dart';
import 'package:itqan/core/design_system/widgets/error_state.dart';
import 'package:itqan/core/utils/app_snackbar.dart';
import 'package:itqan/core/utils/date_period_helper.dart';
import 'package:itqan/core/utils/whatsapp_helper.dart';
import 'package:itqan/features/attendance/domain/models/attendance_status.dart';
import 'package:itqan/features/attendance/presentation/providers/attendance_provider.dart';
import 'package:itqan/features/attendance/presentation/widgets/absent_whatsapp_sheet.dart';
import 'package:itqan/features/classes/domain/models/class_model.dart';
import 'package:itqan/features/classes/presentation/providers/classes_provider.dart';
import 'package:itqan/features/students/domain/models/student_model.dart';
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
    final classesState = ref.read(teacherAssignedClassesProvider);
    final classes = classesState.value ?? [];

    if (classes.isEmpty) return;

    if (_selectedClassId != null &&
        !classes.any((c) => c.id == _selectedClassId)) {
      _selectedClassId = null;
    }

    ref
        .read(attendanceProvider.notifier)
        .initialize(
          classId: _selectedClassId,
          date: widget.initialDate ?? DatePeriodHelper.schoolToday(),
        );
  }

  Future<void> _handleSaveAttendance() async {
    final l10n = AppLocalizations.of(context)!;
    await HapticFeedback.mediumImpact();
    final success = await ref
        .read(attendanceProvider.notifier)
        .saveAttendance();

    if (!mounted) return;

    if (success) {
      AppSnackBar.showSuccess(context, message: l10n.attendanceSavedSuccess);
      final latestState = ref.read(attendanceProvider);
      final absentStudents = latestState.students
          .where((s) => latestState.statuses[s.id] == AttendanceStatus.absent)
          .toList();
      if (absentStudents.isNotEmpty) {
        await _showAbsentWhatsAppSheet(latestState, absentStudents);
      }
    } else {
      final latestState = ref.read(attendanceProvider);
      final errorMsg = latestState.errorMessage ?? l10n.errorUnknown;
      AppSnackBar.showTopErrorWithRetry(
        context,
        message: errorMsg,
        onRetry: _handleSaveAttendance,
      );
    }
  }

  Future<void> _sendWhatsAppToGuardian(
    StudentModel student,
    AttendanceState state,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final normalized = WhatsAppHelper.normalizePhoneNumber(
      student.guardianPhone,
    );
    if (normalized == null) {
      AppSnackBar.showTopError(context, message: l10n.noGuardianPhone);
      return;
    }

    final message = WhatsAppHelper.buildAbsenceMessage(
      studentName: student.fullName,
      guardianName: student.guardianName,
      className: student.className,
      sessionDate: state.date,
      session: state.session,
      schoolName: l10n.welcomeSchoolName,
      note: state.notes[student.id],
    );

    final launched = await WhatsAppHelper.launchWhatsApp(
      rawPhone: student.guardianPhone,
      message: message,
    );

    if (!launched && mounted) {
      AppSnackBar.showTopError(context, message: l10n.whatsappLaunchFailed);
    }
  }

  Future<void> _showAbsentWhatsAppSheet(
    AttendanceState state,
    List<StudentModel> absentStudents,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => AbsentWhatsAppSheet(
        absentStudents: absentStudents,
        sessionDate: state.date,
        session: state.session,
        notes: state.notes,
        schoolName: l10n.welcomeSchoolName,
      ),
    );
  }

  Future<void> _pickDate(DateTime currentDate) async {
    final now = DatePeriodHelper.schoolToday();
    final picked = await showDatePicker(
      context: context,
      initialDate: currentDate.isAfter(now) ? now : currentDate,
      firstDate: DateTime(2020),
      lastDate: now,
      locale: const Locale('ar'),
    );

    if (!mounted) return;

    if (picked != null) {
      await ref.read(attendanceProvider.notifier).changeDate(picked);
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
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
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
          AppSnackBar.showSuccess(
            context,
            message: l10n.attendanceDeletedSuccess,
          );
        } else {
          final error = ref.read(attendanceProvider).errorMessage;
          if (error != null) {
            AppSnackBar.showTopError(context, message: error);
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
    final result = await showDialog<String>(
      context: context,
      builder: (_) => _AttendanceNoteDialog(
        studentName: studentName,
        initialNote: currentNote,
      ),
    );

    if (!mounted) return;

    if (result != null) {
      ref.read(attendanceProvider.notifier).setNote(studentId, result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final attendanceState = ref.watch(attendanceProvider);
    final classesState = ref.watch(teacherAssignedClassesProvider);
    final classes = classesState.value ?? [];

    ref.listen<AsyncValue<List<ClassModel>>>(teacherAssignedClassesProvider, (
      prev,
      next,
    ) {
      final nextClasses = next.value ?? [];
      if (nextClasses.isNotEmpty) {
        if (_selectedClassId != null &&
            !nextClasses.any((c) => c.id == _selectedClassId)) {
          setState(() {
            _selectedClassId = null;
          });
          ref
              .read(attendanceProvider.notifier)
              .initialize(
                date: widget.initialDate ?? DatePeriodHelper.schoolToday(),
              );
        } else if (prev?.value == null || prev!.value!.isEmpty) {
          ref
              .read(attendanceProvider.notifier)
              .initialize(
                classId: _selectedClassId,
                date: widget.initialDate ?? DatePeriodHelper.schoolToday(),
              );
        }
      }
    });

    final safeSelectedClassId =
        (_selectedClassId != null &&
            classes.any((c) => c.id == _selectedClassId))
        ? _selectedClassId
        : null;

    final dateFormat = DateFormat('EEEE d MMMM yyyy', 'ar');
    final schoolToday = DatePeriodHelper.schoolToday();
    final normalizedDate = DateTime(
      attendanceState.date.year,
      attendanceState.date.month,
      attendanceState.date.day,
    );
    final isTodayOrFuture = !normalizedDate.isBefore(schoolToday);
    final isFutureDate = normalizedDate.isAfter(schoolToday);

    return Scaffold(
      appBar: AppTopBar(
        title: l10n.attendanceTitle,
        actions: [
          // "All Present" Action Button
          if (attendanceState.isEditable && attendanceState.students.isNotEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: FilledButton.tonalIcon(
                style: FilledButton.styleFrom(
                  backgroundColor: colorScheme.primary.withValues(
                    alpha: isDark ? 0.25 : 0.12,
                  ),
                  foregroundColor: colorScheme.primary,
                  minimumSize: const Size(48, AppTouchTargets.minTarget),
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
              color: colorScheme.surfaceContainer,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Class Selection Dropdown
                  if (classes.isNotEmpty)
                    DropdownButtonFormField<String?>(
                      key: ValueKey(safeSelectedClassId),
                      initialValue: safeSelectedClassId,
                      decoration: InputDecoration(
                        labelText: l10n.classesManagement,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                      items: [
                        DropdownMenuItem<String?>(
                          child: Text(l10n.allStudentsFilter),
                        ),
                        ...classes.map(
                          (c) => DropdownMenuItem<String?>(
                            value: c.id,
                            child: Text(c.name),
                          ),
                        ),
                      ],
                      onChanged: (newClassId) {
                        if (newClassId != _selectedClassId) {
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
                              color: colorScheme.surface,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: colorScheme.outlineVariant,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.calendar_today_rounded,
                                  size: 18,
                                  color: colorScheme.primary,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    dateFormat.format(attendanceState.date),
                                    style: AppTypography.titleMedium.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: colorScheme.onSurface,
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
                        tooltip: isTodayOrFuture ? null : l10n.nextDay,
                        onPressed: isTodayOrFuture
                            ? null
                            : () {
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
                              .changeDate(DatePeriodHelper.schoolToday());
                        },
                        child: Text(
                          l10n.todayButton,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Future Date Warning Alert
                  if (isFutureDate)
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF331414)
                            : Colors.red.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isDark
                              ? const Color(0xFFEF5350).withValues(alpha: 0.3)
                              : Colors.red.shade300,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.block_rounded,
                            size: 18,
                            color: isDark
                                ? const Color(0xFFEF5350)
                                : Colors.red.shade800,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n.errorFutureDate,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: isDark
                                    ? const Color(0xFFFFCDD2)
                                    : Colors.red.shade900,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  // Edit Window Expired Alert (Past dates older than edit window)
                  else if (!attendanceState.isEditable)
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF332005)
                            : Colors.amber.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isDark
                              ? const Color(0xFFFFB74D).withValues(alpha: 0.3)
                              : Colors.amber.shade400,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.lock_clock_rounded,
                            size: 18,
                            color: isDark
                                ? const Color(0xFFFFB74D)
                                : Colors.amber.shade900,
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
                                color: isDark
                                    ? const Color(0xFFFFCC80)
                                    : Colors.amber.shade900,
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
                color: colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.5,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _SummaryChip(
                      label: l10n.attendanceStatusPresent,
                      count: attendanceState.summary.present,
                      color: isDark
                          ? const Color(0xFF81C784)
                          : AppColors.present,
                      backgroundColor: isDark
                          ? AppColors.presentDarkContainer
                          : AppColors.presentLight,
                    ),
                    _SummaryChip(
                      label: l10n.attendanceStatusAbsent,
                      count: attendanceState.summary.absent,
                      color: isDark
                          ? const Color(0xFFEF5350)
                          : AppColors.absent,
                      backgroundColor: isDark
                          ? AppColors.absentDarkContainer
                          : AppColors.absentLight,
                    ),
                    _SummaryChip(
                      label: l10n.attendanceStatusLate,
                      count: attendanceState.summary.late,
                      color: isDark ? const Color(0xFFFFB74D) : AppColors.late,
                      backgroundColor: isDark
                          ? AppColors.lateDarkContainer
                          : AppColors.lateLight,
                    ),
                    _SummaryChip(
                      label: l10n.attendanceStatusExcused,
                      count: attendanceState.summary.excused,
                      color: isDark
                          ? const Color(0xFF64B5F6)
                          : AppColors.excused,
                      backgroundColor: isDark
                          ? AppColors.excusedDarkContainer
                          : AppColors.excusedLight,
                    ),
                  ],
                ),
              ),

            // Content Area
            Expanded(
              child: _buildContent(
                context,
                l10n,
                attendanceState,
                colorScheme,
                isDark,
                classes,
              ),
            ),

            // Sticky Bottom Save Bar
            if (attendanceState.isEditable &&
                attendanceState.students.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: isDark ? 0.3 : 0.08,
                      ),
                      blurRadius: 8,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: colorScheme.primary,
                    foregroundColor: colorScheme.onPrimary,
                    minimumSize: const Size(
                      double.infinity,
                      AppTouchTargets.primaryTarget,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: attendanceState.isSaving
                      ? null
                      : _handleSaveAttendance,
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
      bottomNavigationBar: const AppBottomNavBar(
        currentRoute: AppRoutes.attendance,
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    AppLocalizations l10n,
    AttendanceState state,
    ColorScheme colorScheme,
    bool isDark,
    List<ClassModel> classes,
  ) {
    if (classes.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.school_outlined, size: 56, color: colorScheme.primary),
              const SizedBox(height: 16),
              Text(
                l10n.noClassesAssigned,
                style: AppTypography.titleMedium.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.noAssignedClassWarning,
                style: AppTypography.bodySmall.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () async {
                  await ref
                      .read(teacherAssignedClassesProvider.notifier)
                      .refresh();
                  _loadData();
                },
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(l10n.refreshDataAction),
              ),
            ],
          ),
        ),
      );
    }

    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.errorMessage != null && state.students.isEmpty) {
      return ErrorState(message: state.errorMessage!, onRetry: _loadData);
    }

    if (state.students.isEmpty) {
      return EmptyState(
        icon: Icons.people_outline_rounded,
        title: _selectedClassId == null
            ? l10n.emptyStudentsTitle
            : l10n.noStudentsInClass,
        subtitle: _selectedClassId == null
            ? l10n.emptyStudentsSubtitle
            : l10n.noStudentsAssignedToClass,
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

        return AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              // Student Order / Number
              CircleAvatar(
                radius: 16,
                backgroundColor: colorScheme.surfaceContainerHighest,
                child: Text(
                  '${index + 1}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Student Name & Optional Note
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            student.fullName,
                            style: AppTypography.titleMedium.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSurface,
                            ),
                          ),
                        ),
                        if (_selectedClassId == null &&
                            student.className != null) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.primary.withValues(
                                alpha: isDark ? 0.2 : 0.1,
                              ),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              student.className!,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: colorScheme.primary,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (note != null && note.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.note_rounded,
                            size: 14,
                            color: colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              note,
                              style: AppTypography.bodySmall.copyWith(
                                color: colorScheme.onSurfaceVariant,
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

              // WhatsApp Guardian Button for Absent Students (>= 48dp)
              if (status == AttendanceStatus.absent)
                IconButton(
                  iconSize: 22,
                  tooltip: l10n.notifyGuardianWhatsAppTooltip,
                  icon: Icon(
                    Icons.chat_rounded,
                    color:
                        WhatsAppHelper.normalizePhoneNumber(
                              student.guardianPhone,
                            ) !=
                            null
                        ? const Color(0xFF25D366)
                        : colorScheme.onSurfaceVariant.withValues(alpha: 0.45),
                  ),
                  onPressed: () => _sendWhatsAppToGuardian(student, state),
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
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant,
                ),
                onPressed: state.isEditable
                    ? () => _showNoteDialog(student.id, student.fullName, note)
                    : null,
              ),

              // Delete Attendance Entry (inside edit window)
              if (state.existingRecordIds.containsKey(student.id))
                IconButton(
                  iconSize: 22,
                  tooltip: l10n.deleteAttendance,
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.danger,
                  ),
                  onPressed: state.isEditable
                      ? () => _confirmDeleteAttendance(
                          student.id,
                          student.fullName,
                        )
                      : null,
                ),
              const SizedBox(width: 6),

              // ONE-TAP STATUS TOGGLE BUTTON (AttendanceChip >= 48dp)
              AttendanceChip(
                status: status,
                isEditable: state.isEditable,
                onStatusChanged: (newStatus) {
                  ref
                      .read(attendanceProvider.notifier)
                      .toggleStatus(student.id);
                },
              ),
            ],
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

class _AttendanceNoteDialog extends StatefulWidget {
  final String studentName;
  final String? initialNote;

  const _AttendanceNoteDialog({required this.studentName, this.initialNote});

  @override
  State<_AttendanceNoteDialog> createState() => _AttendanceNoteDialogState();
}

class _AttendanceNoteDialogState extends State<_AttendanceNoteDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialNote ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(
        '${l10n.attendanceNoteDialogTitle}: ${widget.studentName}',
        style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold),
      ),
      content: TextField(
        controller: _controller,
        maxLines: 3,
        autofocus: true,
        decoration: InputDecoration(
          hintText: l10n.attendanceNoteHint,
          border: const OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
