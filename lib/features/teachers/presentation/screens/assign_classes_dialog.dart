import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/core/errors/network_exceptions.dart';
import 'package:itqan/core/theme/app_theme.dart';
import 'package:itqan/features/classes/data/classes_repository.dart';
import 'package:itqan/features/classes/domain/models/class_model.dart';
import 'package:itqan/features/teachers/domain/models/teacher_model.dart';
import 'package:itqan/features/teachers/presentation/providers/teachers_provider.dart';
import 'package:itqan/l10n/app_localizations.dart';

class AssignClassesDialog extends ConsumerStatefulWidget {
  final TeacherModel teacher;

  const AssignClassesDialog({super.key, required this.teacher});

  static Future<bool?> show(BuildContext context, TeacherModel teacher) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AssignClassesDialog(teacher: teacher),
    );
  }

  @override
  ConsumerState<AssignClassesDialog> createState() =>
      _AssignClassesDialogState();
}

class _AssignClassesDialogState extends ConsumerState<AssignClassesDialog> {
  late Set<String> _selectedClassIds;
  List<ClassModel>? _availableClasses;
  bool _isLoadingClasses = true;
  bool _isSubmitting = false;
  String? _loadError;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    _selectedClassIds = Set<String>.from(widget.teacher.assignedClassIds);
    _loadClasses();
  }

  Future<void> _loadClasses() async {
    try {
      final classes = await ref
          .read(classesRepositoryProvider)
          .fetchClasses(isActive: true);
      if (mounted) {
        setState(() {
          _availableClasses = classes;
          _isLoadingClasses = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loadError = e.toString().replaceAll('Exception: ', '');
          _isLoadingClasses = false;
        });
      }
    }
  }

  void _onToggleClass(String classId, bool? selected) {
    final l10n = AppLocalizations.of(context)!;
    if (selected == true) {
      if (_selectedClassIds.length >= 2) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.errorMaxClassesExceeded),
            backgroundColor: Colors.red.shade700,
            duration: const Duration(seconds: 2),
          ),
        );
        return;
      }
      setState(() {
        _selectedClassIds.add(classId);
      });
    } else {
      setState(() {
        _selectedClassIds.remove(classId);
      });
    }
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    if (_selectedClassIds.length > 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.errorMaxClassesExceeded),
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });
    try {
      await ref
          .read(teachersNotifierProvider.notifier)
          .assignTeacherClasses(
            teacherId: widget.teacher.id,
            classIds: _selectedClassIds.toList(),
          );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.classesAssignedSuccess),
            backgroundColor: AppTheme.primaryGreen,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _submitError = NetworkErrorMapper.toArabicMessage(e, l10n: l10n);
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

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.assignedClassesTitle,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            widget.teacher.fullName,
            style: TextStyle(
              fontSize: 14,
              color: colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: _isLoadingClasses
            ? const Center(heightFactor: 3, child: CircularProgressIndicator())
            : _loadError != null
            ? Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  _loadError!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.red.shade700),
                ),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_submitError != null) ...[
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
                              _submitError!,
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
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: _selectedClassIds.length == 2
                          ? Colors.amber.shade50
                          : AppTheme.primaryGreen.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: _selectedClassIds.length == 2
                            ? Colors.amber.shade400
                            : AppTheme.primaryGreen.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _selectedClassIds.length == 2
                              ? Icons.info_outline_rounded
                              : Icons.check_circle_outline_rounded,
                          size: 18,
                          color: _selectedClassIds.length == 2
                              ? Colors.amber.shade900
                              : AppTheme.primaryGreenDark,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n.assignedClassesSubtitle(
                              _selectedClassIds.length,
                            ),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _selectedClassIds.length == 2
                                  ? Colors.amber.shade900
                                  : AppTheme.primaryGreenDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (_availableClasses == null || _availableClasses!.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: Text(
                          l10n.emptyClassesTitle,
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ),
                    )
                  else
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: _availableClasses!.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final c = _availableClasses![index];
                          final isChecked = _selectedClassIds.contains(c.id);
                          return CheckboxListTile(
                            value: isChecked,
                            activeColor: AppTheme.primaryGreen,
                            title: Text(
                              c.name,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              'المستوى ${c.levelOrder}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            onChanged: (val) => _onToggleClass(c.id, val),
                          );
                        },
                      ),
                    ),
                ],
              ),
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
          onPressed: _isSubmitting || _isLoadingClasses ? null : _submit,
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
                  l10n.save,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
        ),
      ],
    );
  }
}
