import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/core/errors/network_exceptions.dart';
import 'package:itqan/core/theme/app_theme.dart';
import 'package:itqan/features/classes/data/classes_repository.dart';
import 'package:itqan/features/classes/domain/models/class_model.dart';
import 'package:itqan/features/students/presentation/providers/students_provider.dart';
import 'package:itqan/l10n/app_localizations.dart';

class MoveStudentDialog extends ConsumerStatefulWidget {
  final String? studentId;
  final String? studentName;
  final List<String>? bulkStudentIds;

  const MoveStudentDialog({
    super.key,
    this.studentId,
    this.studentName,
    this.bulkStudentIds,
  }) : assert(studentId != null || bulkStudentIds != null);

  static Future<bool?> showSingle(
    BuildContext context, {
    required String studentId,
    required String studentName,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          MoveStudentDialog(studentId: studentId, studentName: studentName),
    );
  }

  static Future<bool?> showBulk(
    BuildContext context, {
    required List<String> studentIds,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => MoveStudentDialog(bulkStudentIds: studentIds),
    );
  }

  @override
  ConsumerState<MoveStudentDialog> createState() => _MoveStudentDialogState();
}

class _MoveStudentDialogState extends ConsumerState<MoveStudentDialog> {
  String? _selectedClassId;
  List<ClassModel>? _activeClasses;
  bool _isLoadingClasses = true;
  bool _isSubmitting = false;
  String? _errorMessage;

  bool get _isBulk => widget.bulkStudentIds != null;

  @override
  void initState() {
    super.initState();
    _loadClasses();
  }

  Future<void> _loadClasses() async {
    try {
      final classes = await ref
          .read(classesRepositoryProvider)
          .fetchClasses(isActive: true);
      if (mounted) {
        setState(() {
          _activeClasses = classes;
          _isLoadingClasses = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoadingClasses = false);
      }
    }
  }

  Future<void> _submit() async {
    if (_selectedClassId == null) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    final l10n = AppLocalizations.of(context)!;

    try {
      if (_isBulk) {
        final count = await ref
            .read(studentsNotifierProvider.notifier)
            .bulkMoveStudents(
              studentIds: widget.bulkStudentIds!,
              targetClassId: _selectedClassId!,
            );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.studentsBulkMovedSuccess(count)),
              backgroundColor: AppTheme.primaryGreen,
              behavior: SnackBarBehavior.floating,
            ),
          );
          Navigator.of(context).pop(true);
        }
      } else {
        await ref
            .read(studentsNotifierProvider.notifier)
            .moveStudent(
              studentId: widget.studentId!,
              targetClassId: _selectedClassId!,
            );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.studentMovedSuccess),
              backgroundColor: AppTheme.primaryGreen,
              behavior: SnackBarBehavior.floating,
            ),
          );
          Navigator.of(context).pop(true);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _errorMessage = NetworkErrorMapper.toArabicMessage(e, l10n: l10n);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final titleText = _isBulk
        ? l10n.moveStudentsBulk
        : '${l10n.moveStudent}: ${widget.studentName}';

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(
        titleText,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
      ),
      content: _isLoadingClasses
          ? const Center(heightFactor: 3, child: CircularProgressIndicator())
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_errorMessage != null) ...[
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF3E1C1C)
                          : colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isDark
                            ? const Color(0xFFEF5350).withValues(alpha: 0.5)
                            : colorScheme.error.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.error_outline_rounded,
                          color: isDark
                              ? const Color(0xFFEF5350)
                              : colorScheme.onErrorContainer,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: TextStyle(
                              color: isDark
                                  ? const Color(0xFFFFCDD2)
                                  : colorScheme.onErrorContainer,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (_isBulk) ...[
                  Text(
                    'سيتم نقل ${widget.bulkStudentIds!.length} طالباً إلى الطبقة المحددة أدناه:',
                    style: const TextStyle(fontSize: 14),
                  ),
                  const SizedBox(height: 12),
                ],
                DropdownButtonFormField<String>(
                  initialValue: _selectedClassId,
                  decoration: InputDecoration(
                    labelText: l10n.selectTargetClass,
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.school_rounded),
                  ),
                  items: (_activeClasses ?? [])
                      .map(
                        (c) => DropdownMenuItem(
                          value: c.id,
                          child: Text('${c.name} (المستوى ${c.levelOrder})'),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    setState(() => _selectedClassId = val);
                  },
                ),
              ],
            ),
      actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      actions: [
        TextButton(
          onPressed: _isSubmitting
              ? null
              : () => Navigator.of(context).pop(false),
          style: TextButton.styleFrom(minimumSize: const Size(80, 48)),
          child: Text(l10n.cancel),
        ),
        ElevatedButton(
          onPressed: _isSubmitting || _selectedClassId == null ? null : _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryGreen,
            foregroundColor: Colors.white,
            minimumSize: const Size(96, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: _isSubmitting
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : Text(
                  l10n.confirm,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
        ),
      ],
    );
  }
}
