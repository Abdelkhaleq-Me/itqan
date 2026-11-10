import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/core/theme/app_theme.dart';
import 'package:itqan/features/teachers/domain/models/teacher_model.dart';
import 'package:itqan/features/teachers/presentation/providers/teachers_provider.dart';
import 'package:itqan/l10n/app_localizations.dart';

class TeacherFormDialog extends ConsumerStatefulWidget {
  final TeacherModel? teacher;

  const TeacherFormDialog({super.key, this.teacher});

  static Future<bool?> show(BuildContext context, {TeacherModel? teacher}) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => TeacherFormDialog(teacher: teacher),
    );
  }

  @override
  ConsumerState<TeacherFormDialog> createState() => _TeacherFormDialogState();
}

class _TeacherFormDialogState extends ConsumerState<TeacherFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _usernameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _passwordController;
  bool _isLoading = false;

  bool get _isEditing => widget.teacher != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.teacher?.fullName ?? '',
    );
    _usernameController = TextEditingController(
      text: widget.teacher?.username ?? '',
    );
    _phoneController = TextEditingController(text: widget.teacher?.phone ?? '');
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    final l10n = AppLocalizations.of(context)!;
    final fullName = _nameController.text.trim();
    final username = _usernameController.text.trim().toLowerCase();
    final phone = _phoneController.text.trim();
    final password = _passwordController.text.trim();

    try {
      if (_isEditing) {
        await ref
            .read(teachersNotifierProvider.notifier)
            .updateTeacherProfile(
              id: widget.teacher!.id,
              fullName: fullName,
              phone: phone.isEmpty ? null : phone,
            );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.teacherSavedSuccess),
              backgroundColor: AppTheme.primaryGreen,
            ),
          );
          Navigator.of(context).pop(true);
        }
      } else {
        final result = await ref
            .read(teachersNotifierProvider.notifier)
            .createTeacher(
              username: username,
              fullName: fullName,
              phone: phone.isEmpty ? null : phone,
              tempPassword: password.isEmpty ? null : password,
            );

        if (mounted) {
          Navigator.of(context).pop(true);
          _showCredentialsDialog(
            context,
            fullName: fullName,
            username: username,
            tempPassword: result['temp_password']?.toString() ?? password,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }

  static void _showCredentialsDialog(
    BuildContext context, {
    required String fullName,
    required String username,
    required String tempPassword,
  }) {
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(
              Icons.check_circle_outline_rounded,
              color: AppTheme.primaryGreen,
              size: 28,
            ),
            const SizedBox(width: 8),
            Text(
              l10n.credentialsDialogTitle,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.credentialsDialogMessage,
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        'اسم المعلم: ',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(fullName),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Text(
                        'اسم المستخدم: ',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      SelectableText(
                        username,
                        style: const TextStyle(
                          color: AppTheme.primaryGreenDark,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Text(
                        'كلمة السر المؤقتة: ',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      SelectableText(
                        tempPassword,
                        style: const TextStyle(
                          color: Colors.redAccent,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        actionsPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        actions: [
          OutlinedButton.icon(
            onPressed: () {
              final text =
                  'بيانات دخول تطبيق إتقان:\nالمعلم: $fullName\nاسم المستخدم: $username\nكلمة السر المؤقتة: $tempPassword';
              Clipboard.setData(ClipboardData(text: text));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(l10n.credentialsCopied),
                  backgroundColor: AppTheme.primaryGreen,
                ),
              );
            },
            icon: const Icon(Icons.copy_rounded, size: 18),
            label: Text(l10n.copyCredentials),
            style: OutlinedButton.styleFrom(minimumSize: const Size(120, 48)),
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(
        _isEditing ? l10n.editTeacher : l10n.addTeacher,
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
                  labelText: l10n.teacherName,
                  hintText: l10n.teacherNameHint,
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.person_outline_rounded),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return l10n.errorRequiredField;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              if (!_isEditing) ...[
                TextFormField(
                  controller: _usernameController,
                  keyboardType: TextInputType.text,
                  decoration: InputDecoration(
                    labelText: l10n.teacherUsername,
                    hintText: l10n.teacherUsernameHint,
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.alternate_email_rounded),
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return l10n.errorRequiredField;
                    }
                    final clean = val.trim().toLowerCase();
                    final regex = RegExp(r'^[a-z0-9_]{3,30}$');
                    if (!regex.hasMatch(clean)) {
                      return 'يجب أن يكون 3-30 حرفاً إنجليزياً أو أرقام';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
              ],
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: l10n.teacherPhone,
                  hintText: l10n.teacherPhoneHint,
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.phone_outlined),
                ),
              ),
              if (!_isEditing) ...[
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: l10n.tempPassword,
                    hintText: l10n.tempPasswordHint,
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                  ),
                  validator: (val) {
                    if (val != null &&
                        val.isNotEmpty &&
                        val.trim().length < 8) {
                      return l10n.errorPasswordTooShort;
                    }
                    return null;
                  },
                ),
              ],
            ],
          ),
        ),
      ),
      actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.of(context).pop(false),
          style: TextButton.styleFrom(minimumSize: const Size(80, 48)),
          child: Text(l10n.cancel),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryGreen,
            foregroundColor: Colors.white,
            minimumSize: const Size(96, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: _isLoading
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
