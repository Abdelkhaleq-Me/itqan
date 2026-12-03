import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:itqan/core/errors/network_exceptions.dart';
import 'package:itqan/core/theme/app_theme.dart';
import 'package:itqan/core/utils/app_snackbar.dart';
import 'package:itqan/core/utils/date_period_helper.dart';
import 'package:itqan/features/classes/data/classes_repository.dart';
import 'package:itqan/features/classes/domain/models/class_model.dart';
import 'package:itqan/features/students/domain/models/student_model.dart';
import 'package:itqan/features/students/domain/models/student_status.dart';
import 'package:itqan/features/students/presentation/providers/students_provider.dart';
import 'package:itqan/l10n/app_localizations.dart';

class StudentFormDialog extends ConsumerStatefulWidget {
  final StudentModel? student;

  const StudentFormDialog({super.key, this.student});

  static Future<bool?> show(BuildContext context, {StudentModel? student}) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => StudentFormDialog(student: student),
    );
  }

  @override
  ConsumerState<StudentFormDialog> createState() => _StudentFormDialogState();
}

class _StudentFormDialogState extends ConsumerState<StudentFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _guardianNameController;
  late final TextEditingController _guardianPhoneController;
  late final TextEditingController _notesController;

  DateTime? _birthDate;
  String? _selectedClassId;
  StudentStatus _status = StudentStatus.active;

  List<ClassModel>? _activeClasses;
  bool _isLoadingClasses = true;
  bool _isSubmitting = false;

  bool get _isEditing => widget.student != null;

  @override
  void initState() {
    super.initState();
    final s = widget.student;
    _nameController = TextEditingController(text: s?.fullName ?? '');
    _guardianNameController = TextEditingController(
      text: s?.guardianName ?? '',
    );
    _guardianPhoneController = TextEditingController(
      text: s?.guardianPhone ?? '',
    );
    _notesController = TextEditingController(text: s?.notes ?? '');
    _birthDate = s?.birthDate;
    _selectedClassId = s?.classId;
    _status = s?.status ?? StudentStatus.active;

    _loadClasses();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _guardianNameController.dispose();
    _guardianPhoneController.dispose();
    _notesController.dispose();
    super.dispose();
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

  Future<void> _pickBirthDate() async {
    final today = DatePeriodHelper.schoolToday();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(today.year - 10),
      firstDate: DateTime(today.year - 90),
      lastDate: today,
    );
    if (picked != null && mounted) {
      setState(() => _birthDate = picked);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    final l10n = AppLocalizations.of(context)!;

    final student = StudentModel(
      id: widget.student?.id ?? '',
      fullName: _nameController.text.trim(),
      birthDate: _birthDate,
      guardianName: _guardianNameController.text.trim().isEmpty
          ? null
          : _guardianNameController.text.trim(),
      guardianPhone: _guardianPhoneController.text.trim().isEmpty
          ? null
          : _guardianPhoneController.text.trim(),
      classId: _selectedClassId,
      status: _status,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
    );

    try {
      if (_isEditing) {
        await ref
            .read(studentsNotifierProvider.notifier)
            .updateStudent(student);
      } else {
        await ref
            .read(studentsNotifierProvider.notifier)
            .createStudent(student);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.studentSavedSuccess),
            backgroundColor: AppTheme.primaryGreen,
          ),
        );
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        AppSnackBar.showTopError(
          context,
          message: NetworkErrorMapper.toArabicMessage(e, l10n: l10n),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dateFormat = DateFormat('yyyy/MM/dd');

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(
        _isEditing ? l10n.editStudent : l10n.addStudent,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: l10n.studentFullName,
                  hintText: l10n.studentFullNameHint,
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.person_rounded),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return l10n.errorRequiredField;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              // Birth date picker tile
              InkWell(
                onTap: _pickBirthDate,
                borderRadius: BorderRadius.circular(8),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: l10n.birthDate,
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.cake_outlined),
                    suffixIcon: _birthDate != null
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded, size: 20),
                            onPressed: () => setState(() => _birthDate = null),
                          )
                        : null,
                  ),
                  child: Text(
                    _birthDate != null
                        ? dateFormat.format(_birthDate!)
                        : l10n.birthDateHint,
                    style: TextStyle(
                      color: _birthDate != null
                          ? Theme.of(context).colorScheme.onSurface
                          : Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              // Class dropdown
              DropdownButtonFormField<String?>(
                initialValue: _selectedClassId,
                decoration: InputDecoration(
                  labelText: l10n.studentClass,
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.school_outlined),
                ),
                items: [
                  DropdownMenuItem<String?>(
                    child: Text(
                      l10n.unassignedClass,
                      style: TextStyle(color: Colors.grey.shade700),
                    ),
                  ),
                  if (_activeClasses != null)
                    ..._activeClasses!.map(
                      (c) => DropdownMenuItem<String?>(
                        value: c.id,
                        child: Text(
                          l10n.classLevelOrderLabel(c.name, c.levelOrder),
                        ),
                      ),
                    ),
                ],
                onChanged: _isLoadingClasses
                    ? null
                    : (val) => setState(() => _selectedClassId = val),
              ),
              const SizedBox(height: 14),
              // Status dropdown (only in edit mode, or default active in create)
              DropdownButtonFormField<StudentStatus>(
                initialValue: _status,
                decoration: InputDecoration(
                  labelText: l10n.studentStatus,
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.info_outline_rounded),
                ),
                items: StudentStatus.values
                    .map(
                      (st) =>
                          DropdownMenuItem(value: st, child: Text(st.label)),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _status = val);
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _guardianNameController,
                decoration: InputDecoration(
                  labelText: l10n.guardianName,
                  hintText: l10n.guardianNameHint,
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.family_restroom_rounded),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _guardianPhoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: l10n.guardianPhone,
                  hintText: l10n.guardianPhoneHint,
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.phone_outlined),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _notesController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: l10n.notes,
                  hintText: l10n.notesHint,
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.note_alt_outlined),
                ),
              ),
            ],
          ),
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
          onPressed: _isSubmitting ? null : _submit,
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
                  _isEditing ? l10n.save : l10n.confirm,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
        ),
      ],
    );
  }
}
