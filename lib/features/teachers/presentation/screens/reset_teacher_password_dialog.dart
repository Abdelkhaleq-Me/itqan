import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/core/design_system/tokens.dart';
import 'package:itqan/core/errors/network_exceptions.dart';
import 'package:itqan/features/teachers/domain/models/teacher_model.dart';
import 'package:itqan/features/teachers/presentation/providers/teachers_provider.dart';
import 'package:itqan/l10n/app_localizations.dart';

class ResetTeacherPasswordDialog extends ConsumerStatefulWidget {
  final TeacherModel teacher;

  const ResetTeacherPasswordDialog({super.key, required this.teacher});

  static Future<void> show(BuildContext context, TeacherModel teacher) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => ResetTeacherPasswordDialog(teacher: teacher),
    );
  }

  @override
  ConsumerState<ResetTeacherPasswordDialog> createState() =>
      _ResetTeacherPasswordDialogState();
}

class _ResetTeacherPasswordDialogState
    extends ConsumerState<ResetTeacherPasswordDialog> {
  bool _isLoading = false;
  String? _tempPassword;
  String? _errorMessage;

  Future<void> _performReset() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final tempPass = await ref
          .read(teachersNotifierProvider.notifier)
          .resetTeacherPassword(id: widget.teacher.id);

      if (mounted) {
        setState(() {
          _isLoading = false;
          _tempPassword = tempPass;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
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

    // 1. Success State View
    if (_tempPassword != null) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(
              Icons.check_circle_outline_rounded,
              color: colorScheme.primary,
              size: 28,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                l10n.passwordResetSuccess,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'تمت إعادة تعيين كلمة السر بنجاح. يرجى تزويد المعلم بالبيانات التالية:',
              style: TextStyle(
                fontSize: 14,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark
                    ? colorScheme.surfaceContainerHighest
                    : colorScheme.surfaceContainer,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colorScheme.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'اسم المعلم: ',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          widget.teacher.fullName,
                          style: TextStyle(color: colorScheme.onSurface),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        'اسم المستخدم: ',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Expanded(
                        child: SelectableText(
                          widget.teacher.username,
                          style: TextStyle(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        'كلمة السر المؤقتة: ',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Expanded(
                        child: SelectableText(
                          _tempPassword!,
                          style: TextStyle(
                            color: isDark
                                ? const Color(0xFFFF8A80)
                                : Colors.red.shade700,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'ملاحظة: سيُطلب من المعلم إدخال كلمة سر جديدة خاصة به عند أول تسجيل دخول.',
              style: TextStyle(
                fontSize: 12,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          OutlinedButton.icon(
            onPressed: () {
              final text =
                  'بيانات حساب إتقان:\nالمعلم: ${widget.teacher.fullName}\nاسم المستخدم: ${widget.teacher.username}\nكلمة السر المؤقتة: $_tempPassword';
              Clipboard.setData(ClipboardData(text: text));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(l10n.credentialsCopied),
                  backgroundColor: colorScheme.primary,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            icon: const Icon(Icons.copy_rounded, size: 18),
            label: Text(l10n.copyCredentials),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(120, AppTouchTargets.minTarget),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
              minimumSize: const Size(80, AppTouchTargets.minTarget),
            ),
            child: Text(l10n.close),
          ),
        ],
      );
    }

    // 2. Loading State View
    if (_isLoading) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: colorScheme.primary),
              const SizedBox(height: 20),
              Text(
                'جاري إعادة تعيين كلمة السر للمعلم...',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'يرجى الانتظار لحين تحديث بيانات الحساب.',
                style: TextStyle(
                  fontSize: 12,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // 3. Initial Confirmation State (or retry after error)
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          Icon(Icons.lock_reset_rounded, color: colorScheme.primary, size: 26),
          const SizedBox(width: 10),
          Text(
            l10n.resetPassword,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Inline error banner if previous attempt failed
          if (_errorMessage != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF3E1C1C)
                    : colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(10),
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
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],

          Text(
            'هل تريد إنشاء كلمة سر مؤقتة جديدة للمعلم "${widget.teacher.fullName}"؟',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'سيتم إلغاء كلمة السر الحالية وتوليد كلمة سر جديدة، وسيُلزم المعلم بتغييرها عند أول تسجيل دخول له.',
            style: TextStyle(
              fontSize: 13,
              color: colorScheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          style: TextButton.styleFrom(
            minimumSize: const Size(80, AppTouchTargets.minTarget),
          ),
          child: Text(l10n.cancel),
        ),
        ElevatedButton(
          onPressed: _performReset,
          style: ElevatedButton.styleFrom(
            backgroundColor: colorScheme.primary,
            foregroundColor: colorScheme.onPrimary,
            minimumSize: const Size(120, AppTouchTargets.minTarget),
          ),
          child: Text(
            _errorMessage != null ? l10n.retry : l10n.confirm,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
