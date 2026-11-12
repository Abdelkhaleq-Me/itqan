import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:itqan/core/errors/network_exceptions.dart';
import 'package:itqan/core/theme/app_theme.dart';
import 'package:itqan/features/classes/domain/models/class_model.dart';
import 'package:itqan/features/classes/presentation/providers/classes_provider.dart';
import 'package:itqan/features/students/domain/models/student_model.dart';
import 'package:itqan/features/students/domain/models/student_status.dart';
import 'package:itqan/features/students/presentation/providers/students_provider.dart';
import 'package:itqan/l10n/app_localizations.dart';

class TeacherStudentRegistrationDialog extends ConsumerStatefulWidget {
  final ClassModel assignedClass;

  const TeacherStudentRegistrationDialog({
    super.key,
    required this.assignedClass,
  });

  static Future<bool?> show(
    BuildContext context, {
    required ClassModel assignedClass,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          TeacherStudentRegistrationDialog(assignedClass: assignedClass),
    );
  }

  @override
  ConsumerState<TeacherStudentRegistrationDialog> createState() =>
      _TeacherStudentRegistrationDialogState();
}

class _TeacherStudentRegistrationDialogState
    extends ConsumerState<TeacherStudentRegistrationDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _guardianNameController;
  late final TextEditingController _guardianPhoneController;
  late final TextEditingController _notesController;

  DateTime? _birthDate;
  bool _isSubmitting = false;
  String? _errorMessage;
  late String _selectedClassId;

  @override
  void initState() {
    super.initState();
    _selectedClassId = widget.assignedClass.id;
    _nameController = TextEditingController();
    _guardianNameController = TextEditingController();
    _guardianPhoneController = TextEditingController();
    _notesController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _guardianNameController.dispose();
    _guardianPhoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 10, 1, 1),
      firstDate: DateTime(now.year - 90, 1, 1),
      lastDate: now,
    );
    if (picked != null) {
      setState(() => _birthDate = picked);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    final l10n = AppLocalizations.of(context)!;

    final student = StudentModel(
      id: '',
      fullName: _nameController.text.trim(),
      birthDate: _birthDate,
      guardianName: _guardianNameController.text.trim().isEmpty
          ? null
          : _guardianNameController.text.trim(),
      guardianPhone: _guardianPhoneController.text.trim().isEmpty
          ? null
          : _guardianPhoneController.text.trim(),
      classId: _selectedClassId,
      status: StudentStatus.pendingApproval,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
    );

    try {
      await ref.read(studentsNotifierProvider.notifier).createStudent(student);

      if (mounted) {
        Navigator.of(context).pop(true);
        // Show success informative dialog
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                const Icon(
                  Icons.check_circle_outline_rounded,
                  color: AppTheme.primaryGreen,
                  size: 28,
                ),
                const SizedBox(width: 10),
                Text(l10n.registrationSubmittedTitle),
              ],
            ),
            content: Text(
              l10n.registrationSubmittedMessage,
              style: const TextStyle(fontSize: 15, height: 1.4),
            ),
            actions: [
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryGreen,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(100, 44),
                ),
                child: Text(l10n.confirm),
              ),
            ],
          ),
        );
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
    final dateFormat = DateFormat('yyyy/MM/dd');

    final assignedClassesState = ref.watch(teacherAssignedClassesProvider);
    final assignedClasses = assignedClassesState.value?.isNotEmpty == true
        ? assignedClassesState.value!
        : [widget.assignedClass];
    final selectedClass = assignedClasses.firstWhere(
      (c) => c.id == _selectedClassId,
      orElse: () => assignedClasses.first,
    );

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.person_add_alt_1_rounded,
              color: colorScheme.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              l10n.registerStudentDialogTitle,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Inline error banner if submission failed
              if (_errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(10),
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
                const SizedBox(height: 12),
              ],

              // Target class selection / info card
              if (assignedClasses.length > 1) ...[
                DropdownButtonFormField<String>(
                  initialValue: selectedClass.id,
                  decoration: InputDecoration(
                    labelText: l10n.assignedClassLabel,
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.class_outlined),
                  ),
                  items: assignedClasses.map((c) {
                    return DropdownMenuItem<String>(
                      value: c.id,
                      child: Text(c.name),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() => _selectedClassId = val);
                    }
                  },
                ),
              ] else ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? colorScheme.surfaceContainerHighest
                        : colorScheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: colorScheme.outlineVariant),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.class_outlined,
                        size: 20,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${l10n.assignedClassLabel}: ',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          selectedClass.name,
                          style: TextStyle(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 16),

              // Full Name
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: l10n.studentFullNameLabel,
                  prefixIcon: const Icon(Icons.person_outline),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return l10n.errorRequiredField;
                  }
                  if (val.trim().length < 3) {
                    return l10n.errorNameTooShort;
                  }
                  return null;
                },
              ),

              const SizedBox(height: 12),

              // Birth Date
              InkWell(
                onTap: _pickBirthDate,
                borderRadius: BorderRadius.circular(8),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: l10n.birthDateLabel,
                    prefixIcon: const Icon(Icons.cake_outlined),
                    suffixIcon: _birthDate != null
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 20),
                            onPressed: () => setState(() => _birthDate = null),
                          )
                        : null,
                  ),
                  child: Text(
                    _birthDate != null
                        ? dateFormat.format(_birthDate!)
                        : l10n.selectDateHint,
                    style: TextStyle(
                      color: _birthDate != null ? Colors.black87 : Colors.grey,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Guardian Name
              TextFormField(
                controller: _guardianNameController,
                decoration: InputDecoration(
                  labelText: l10n.guardianNameLabel,
                  prefixIcon: const Icon(Icons.family_restroom_outlined),
                ),
              ),

              const SizedBox(height: 12),

              // Guardian Phone
              TextFormField(
                controller: _guardianPhoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: l10n.guardianPhoneLabel,
                  prefixIcon: const Icon(Icons.phone_outlined),
                ),
              ),

              const SizedBox(height: 12),

              // Notes
              TextFormField(
                controller: _notesController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: l10n.notesLabel,
                  prefixIcon: const Icon(Icons.notes_outlined),
                ),
              ),

              const SizedBox(height: 12),

              // Info notice about pending approval
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF332005)
                      : Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isDark
                        ? const Color(0xFFFFB74D).withValues(alpha: 0.3)
                        : Colors.orange.shade200,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 20,
                      color: isDark
                          ? const Color(0xFFFFB74D)
                          : Colors.orange.shade800,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.pendingApprovalNotice,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? const Color(0xFFFFCC80)
                              : Colors.orange.shade900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        ElevatedButton(
          onPressed: _isSubmitting ? null : _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: colorScheme.primary,
            foregroundColor: colorScheme.onPrimary,
          ),
          child: _isSubmitting
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(l10n.submitRegistrationButton),
        ),
      ],
    );
  }
}
