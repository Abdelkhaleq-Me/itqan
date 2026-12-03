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
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _selectedClassIds = Set<String>.from(widget.teacher.assignedClassIds);
    _loadClasses();
  }

  Future<void> _loadClasses() async {
    setState(() {
      _isLoadingClasses = true;
      _loadError = null;
    });

    try {
      final allClasses = await ref
          .read(classesRepositoryProvider)
          .fetchClasses();

      // Show all active classes, plus any archived classes currently assigned to this teacher
      final visibleClasses = allClasses.where((c) {
        return c.isActive || _selectedClassIds.contains(c.id);
      }).toList();

      if (mounted) {
        setState(() {
          _availableClasses = visibleClasses;
          _isLoadingClasses = false;
        });
      }
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        setState(() {
          _loadError = NetworkErrorMapper.toArabicMessage(e, l10n: l10n);
          _isLoadingClasses = false;
        });
      }
    }
  }

  void _onToggleClass(String classId, bool? selected) {
    final l10n = AppLocalizations.of(context)!;
    if (selected == true) {
      if (_selectedClassIds.length >= 2) {
        setState(() {
          _errorMessage = l10n.errorMaxClassesExceeded;
        });
        return;
      }
      setState(() {
        _errorMessage = null;
        _selectedClassIds.add(classId);
      });
    } else {
      setState(() {
        _errorMessage = null;
        _selectedClassIds.remove(classId);
      });
    }
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    if (_selectedClassIds.length > 2) {
      setState(() {
        _errorMessage = l10n.errorMaxClassesExceeded;
      });
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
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
          ),
        );
        Navigator.of(context).pop(true);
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

    final isMaxReached = _selectedClassIds.length == 2;

    // Capacity box styling tailored to theme
    final Color capacityBgColor = isMaxReached
        ? (isDark ? Colors.amber.withValues(alpha: 0.15) : Colors.amber.shade50)
        : (isDark
              ? colorScheme.primary.withValues(alpha: 0.12)
              : AppTheme.primaryGreen.withValues(alpha: 0.08));

    final Color capacityBorderColor = isMaxReached
        ? (isDark ? Colors.amber.withValues(alpha: 0.5) : Colors.amber.shade400)
        : (isDark
              ? colorScheme.primary.withValues(alpha: 0.35)
              : AppTheme.primaryGreen.withValues(alpha: 0.3));

    final Color capacityTextColor = isMaxReached
        ? (isDark ? const Color(0xFFFFD54F) : Colors.amber.shade900)
        : (isDark ? const Color(0xFFB8E6BF) : AppTheme.primaryGreenDark);

    final Color capacityIconColor = isMaxReached
        ? (isDark ? const Color(0xFFFFD54F) : Colors.amber.shade900)
        : (isDark ? colorScheme.primary : AppTheme.primaryGreenDark);

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      backgroundColor: isDark ? colorScheme.surfaceContainer : null,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.assignedClassesTitle,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            widget.teacher.fullName,
            style: TextStyle(
              fontSize: 14,
              color: isDark ? colorScheme.primary : AppTheme.primaryGreenDark,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: _isLoadingClasses
            ? Center(
                heightFactor: 3,
                child: CircularProgressIndicator(color: colorScheme.primary),
              )
            : _loadError != null
            ? Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      size: 36,
                      color: colorScheme.error,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _loadError!,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: colorScheme.error),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: _loadClasses,
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: Text(l10n.retry),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorScheme.primary,
                        foregroundColor: colorScheme.onPrimary,
                      ),
                    ),
                  ],
                ),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Inline Error Banner (Decision 10)
                  if (_errorMessage != null) ...[
                    Container(
                      padding: const EdgeInsets.all(10),
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF3E1C1C)
                            : colorScheme.errorContainer,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isDark
                              ? const Color(0xFFEF5350).withValues(alpha: 0.4)
                              : colorScheme.error.withValues(alpha: 0.4),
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
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // Capacity indicator badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: capacityBgColor,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: capacityBorderColor),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isMaxReached
                              ? Icons.info_outline_rounded
                              : Icons.check_circle_outline_rounded,
                          size: 18,
                          color: capacityIconColor,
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
                              color: capacityTextColor,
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
                          style: TextStyle(color: colorScheme.onSurfaceVariant),
                        ),
                      ),
                    )
                  else
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: _availableClasses!.length,
                        separatorBuilder: (_, _) => Divider(
                          height: 1,
                          color: colorScheme.outlineVariant,
                        ),
                        itemBuilder: (context, index) {
                          final c = _availableClasses![index];
                          final isChecked = _selectedClassIds.contains(c.id);
                          final isArchived = !c.isActive;

                          return CheckboxListTile(
                            value: isChecked,
                            activeColor: colorScheme.primary,
                            checkColor: colorScheme.onPrimary,
                            title: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    c.name,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: isArchived
                                          ? colorScheme.onSurfaceVariant
                                                .withValues(alpha: 0.6)
                                          : colorScheme.onSurface,
                                    ),
                                  ),
                                ),
                                if (isArchived)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.orange.withValues(
                                        alpha: 0.15,
                                      ),
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(
                                        color: Colors.orange.withValues(
                                          alpha: 0.4,
                                        ),
                                      ),
                                    ),
                                    child: Text(
                                      l10n.archivedBadge,
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: isDark
                                            ? const Color(0xFFFFB74D)
                                            : Colors.orange.shade800,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            subtitle: Text(
                              l10n.levelOrderText(c.levelOrder),
                              style: TextStyle(
                                fontSize: 12,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            onChanged: (isArchived && !isChecked)
                                ? null
                                : (val) => _onToggleClass(c.id, val),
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
          style: TextButton.styleFrom(
            foregroundColor: colorScheme.onSurfaceVariant,
            minimumSize: const Size(80, 48),
          ),
          child: Text(l10n.cancel),
        ),
        ElevatedButton(
          onPressed: _isSubmitting || _isLoadingClasses ? null : _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: colorScheme.primary,
            foregroundColor: colorScheme.onPrimary,
            minimumSize: const Size(96, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: _isSubmitting
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      colorScheme.onPrimary,
                    ),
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
