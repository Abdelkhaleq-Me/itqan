import 'package:flutter/material.dart';
import 'package:itqan/core/design_system/tokens.dart';
import 'package:itqan/core/utils/app_snackbar.dart';
import 'package:itqan/core/utils/whatsapp_helper.dart';
import 'package:itqan/features/students/domain/models/student_model.dart';
import 'package:itqan/l10n/app_localizations.dart';

/// Bottom sheet displaying absent students after attendance is saved,
/// allowing the teacher or admin to message each guardian via WhatsApp.
class AbsentWhatsAppSheet extends StatefulWidget {
  final List<StudentModel> absentStudents;
  final DateTime sessionDate;
  final int session;
  final Map<String, String?> notes;
  final String? schoolName;

  /// Optional override for launching WhatsApp (useful in widget tests).
  final Future<bool> Function(StudentModel student, String message)?
  onSendOverride;

  const AbsentWhatsAppSheet({
    super.key,
    required this.absentStudents,
    required this.sessionDate,
    this.session = 1,
    this.notes = const {},
    this.schoolName,
    this.onSendOverride,
  });

  @override
  State<AbsentWhatsAppSheet> createState() => _AbsentWhatsAppSheetState();
}

class _AbsentWhatsAppSheetState extends State<AbsentWhatsAppSheet> {
  final Set<String> _openedStudentIds = {};

  Future<void> _handleSend(StudentModel student) async {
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
      sessionDate: widget.sessionDate,
      session: widget.session,
      schoolName: widget.schoolName,
      note: widget.notes[student.id],
    );

    final launched = widget.onSendOverride != null
        ? await widget.onSendOverride!(student, message)
        : await WhatsAppHelper.launchWhatsApp(
            rawPhone: student.guardianPhone,
            message: message,
          );

    if (!mounted) return;

    if (launched) {
      setState(() {
        _openedStudentIds.add(student.id);
      });
    } else {
      AppSnackBar.showTopError(context, message: l10n.whatsappLaunchFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                decoration: BoxDecoration(
                  color: colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Row(
              children: [
                const Icon(
                  Icons.chat_rounded,
                  color: Color(0xFF25D366),
                  size: 24,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.absentWhatsAppSheetTitle,
                    style: AppTypography.titleMedium.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  tooltip: l10n.close,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            Text(
              l10n.absentWhatsAppSheetSubtitle(widget.absentStudents.length),
              style: AppTypography.bodySmall.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: widget.absentStudents.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final student = widget.absentStudents[index];
                  final hasValidPhone =
                      WhatsAppHelper.normalizePhoneNumber(
                        student.guardianPhone,
                      ) !=
                      null;
                  final isOpened = _openedStudentIds.contains(student.id);

                  final subtitleParts = <String>[];
                  if (student.guardianName != null &&
                      student.guardianName!.trim().isNotEmpty) {
                    subtitleParts.add(student.guardianName!.trim());
                  }
                  if (hasValidPhone) {
                    subtitleParts.add(student.guardianPhone!.trim());
                  } else {
                    subtitleParts.add(l10n.noGuardianPhone);
                  }

                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.xs,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                student.fullName,
                                style: AppTypography.bodyMedium.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                subtitleParts.join(' • '),
                                style: AppTypography.bodySmall.copyWith(
                                  color: hasValidPhone
                                      ? colorScheme.onSurfaceVariant
                                      : AppColors.danger,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        SizedBox(
                          height: 48,
                          child: hasValidPhone
                              ? FilledButton.tonalIcon(
                                  onPressed: () => _handleSend(student),
                                  icon: Icon(
                                    isOpened
                                        ? Icons.check_circle_rounded
                                        : Icons.chat_rounded,
                                    size: 18,
                                    color: isOpened
                                        ? AppColors.present
                                        : const Color(0xFF25D366),
                                  ),
                                  label: Text(
                                    isOpened
                                        ? l10n.whatsappOpenedLabel
                                        : l10n.sendWhatsAppNotice,
                                  ),
                                )
                              : OutlinedButton(
                                  onPressed: null,
                                  child: Text(l10n.sendWhatsAppNotice),
                                ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
